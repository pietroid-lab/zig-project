const std = @import("std");

pub const ParseError = std.mem.Allocator.Error || error{
    UnclosedQuote,
    DanglingEscape,
    EmptyPipelineCommand,
    MissingRedirectionTarget,
    DuplicateRedirection,
    BackgroundNotAtEnd,
};

pub const TokenKind = enum {
    word,
    pipe,
    redirect_in,
    redirect_out,
    redirect_err,
    background,
};

pub const Token = struct {
    kind: TokenKind,
    value: []const u8 = "",
};

pub const TokenList = struct {
    allocator: std.mem.Allocator,
    items: []Token,

    pub fn deinit(self: *TokenList) void {
        for (self.items) |token| {
            if (token.kind == .word) self.allocator.free(token.value);
        }
        self.allocator.free(self.items);
        self.* = undefined;
    }
};

pub const Command = struct {
    args: std.ArrayList([]const u8) = .empty,
    stdin_file: ?[]const u8 = null,
    stdout_file: ?[]const u8 = null,
    stderr_file: ?[]const u8 = null,

    pub fn deinit(self: *Command, allocator: std.mem.Allocator) void {
        for (self.args.items) |arg| allocator.free(arg);
        self.args.deinit(allocator);
        if (self.stdin_file) |path| allocator.free(path);
        if (self.stdout_file) |path| allocator.free(path);
        if (self.stderr_file) |path| allocator.free(path);
        self.* = undefined;
    }
};

pub const Pipeline = struct {
    allocator: std.mem.Allocator,
    commands: std.ArrayList(Command) = .empty,
    is_background: bool = false,

    pub fn deinit(self: *Pipeline) void {
        for (self.commands.items) |*command| command.deinit(self.allocator);
        self.commands.deinit(self.allocator);
        self.* = undefined;
    }
};

const Quote = enum {
    none,
    single,
    double,
};

/// Divide uma linha em palavras e operadores. Aspas agrupam espaços;
/// barra invertida escapa o próximo caractere.
pub fn tokenize(allocator: std.mem.Allocator, line: []const u8) ParseError!TokenList {
    var tokens: std.ArrayList(Token) = .empty;
    errdefer {
        for (tokens.items) |token| {
            if (token.kind == .word) allocator.free(token.value);
        }
        tokens.deinit(allocator);
    }

    var word: std.ArrayList(u8) = .empty;
    defer word.deinit(allocator);
    var word_started = false;
    var quote: Quote = .none;
    var index: usize = 0;

    while (index < line.len) {
        const ch = line[index];

        switch (quote) {
            .single => {
                if (ch == '\'') {
                    quote = .none;
                } else {
                    try word.append(allocator, ch);
                }
                index += 1;
                continue;
            },
            .double => {
                if (ch == '"') {
                    quote = .none;
                    index += 1;
                    continue;
                }
                if (ch == '\\') {
                    if (index + 1 >= line.len) return error.DanglingEscape;
                    index += 1;
                    try word.append(allocator, line[index]);
                    index += 1;
                    continue;
                }
                try word.append(allocator, ch);
                index += 1;
                continue;
            },
            .none => {},
        }

        if (std.ascii.isWhitespace(ch)) {
            try flushWord(allocator, &tokens, &word, &word_started);
            index += 1;
            continue;
        }

        if (ch == '\'' or ch == '"') {
            quote = if (ch == '\'') .single else .double;
            word_started = true;
            index += 1;
            continue;
        }

        if (ch == '\\') {
            if (index + 1 >= line.len) return error.DanglingEscape;
            word_started = true;
            index += 1;
            try word.append(allocator, line[index]);
            index += 1;
            continue;
        }

        // Reconhece 2> mesmo sem espaços, por exemplo: comando2>erros.log.
        if (ch == '2' and index + 1 < line.len and line[index + 1] == '>') {
            try flushWord(allocator, &tokens, &word, &word_started);
            try appendOperator(allocator, &tokens, .redirect_err);
            index += 2;
            continue;
        }

        const operator: ?TokenKind = switch (ch) {
            '|' => .pipe,
            '>' => .redirect_out,
            '<' => .redirect_in,
            '&' => .background,
            else => null,
        };

        if (operator) |kind| {
            try flushWord(allocator, &tokens, &word, &word_started);
            try appendOperator(allocator, &tokens, kind);
            index += 1;
            continue;
        }

        word_started = true;
        try word.append(allocator, ch);
        index += 1;
    }

    if (quote != .none) return error.UnclosedQuote;
    try flushWord(allocator, &tokens, &word, &word_started);

    return .{
        .allocator = allocator,
        .items = try tokens.toOwnedSlice(allocator),
    };
}

fn flushWord(
    allocator: std.mem.Allocator,
    tokens: *std.ArrayList(Token),
    word: *std.ArrayList(u8),
    word_started: *bool,
) ParseError!void {
    if (!word_started.*) return;

    const value = try allocator.dupe(u8, word.items);
    errdefer allocator.free(value);
    try tokens.append(allocator, .{ .kind = .word, .value = value });
    word.clearRetainingCapacity();
    word_started.* = false;
}

fn appendOwnedArg(
    allocator: std.mem.Allocator,
    args: *std.ArrayList([]const u8),
    value: []const u8,
) ParseError!void {
    const owned = try allocator.dupe(u8, value);
    errdefer allocator.free(owned);
    try args.append(allocator, owned);
}

fn appendOperator(
    allocator: std.mem.Allocator,
    tokens: *std.ArrayList(Token),
    kind: TokenKind,
) ParseError!void {
    try tokens.append(allocator, .{ .kind = kind });
}

/// Interpreta os tokens em comandos conectados por pipes.
/// Retorna null para uma linha vazia ou composta apenas por espaços.
pub fn parse(allocator: std.mem.Allocator, line: []const u8) ParseError!?Pipeline {
    var tokens = try tokenize(allocator, line);
    defer tokens.deinit();

    if (tokens.items.len == 0) return null;

    var pipeline = Pipeline{ .allocator = allocator };
    errdefer pipeline.deinit();

    var current = Command{};
    errdefer current.deinit(allocator);

    var index: usize = 0;
    while (index < tokens.items.len) {
        const token = tokens.items[index];
        switch (token.kind) {
            .word => {
                try appendOwnedArg(allocator, &current.args, token.value);
                index += 1;
            },
            .redirect_in, .redirect_out, .redirect_err => {
                if (index + 1 >= tokens.items.len or tokens.items[index + 1].kind != .word) {
                    return error.MissingRedirectionTarget;
                }
                const path = try allocator.dupe(u8, tokens.items[index + 1].value);
                switch (token.kind) {
                    .redirect_in => {
                        if (current.stdin_file != null) {
                            allocator.free(path);
                            return error.DuplicateRedirection;
                        }
                        current.stdin_file = path;
                    },
                    .redirect_out => {
                        if (current.stdout_file != null) {
                            allocator.free(path);
                            return error.DuplicateRedirection;
                        }
                        current.stdout_file = path;
                    },
                    .redirect_err => {
                        if (current.stderr_file != null) {
                            allocator.free(path);
                            return error.DuplicateRedirection;
                        }
                        current.stderr_file = path;
                    },
                    else => unreachable,
                }
                index += 2;
            },
            .pipe => {
                if (current.args.items.len == 0) return error.EmptyPipelineCommand;
                try pipeline.commands.append(allocator, current);
                current = .{};
                index += 1;
            },
            .background => {
                if (index != tokens.items.len - 1) return error.BackgroundNotAtEnd;
                pipeline.is_background = true;
                index += 1;
            },
        }
    }

    if (current.args.items.len == 0) return error.EmptyPipelineCommand;
    try pipeline.commands.append(allocator, current);
    current = .{};

    return pipeline;
}

test "tokeniza palavras e aspas mantendo espaços internos" {
    var tokens = try tokenize(std.testing.allocator, "/bin/echo \"hello world\" 'two words'");
    defer tokens.deinit();

    try std.testing.expectEqual(@as(usize, 3), tokens.items.len);
    try std.testing.expectEqualStrings("/bin/echo", tokens.items[0].value);
    try std.testing.expectEqualStrings("hello world", tokens.items[1].value);
    try std.testing.expectEqualStrings("two words", tokens.items[2].value);
}

test "reconhece stderr redirecionado mesmo sem espaços" {
    var parsed = (try parse(std.testing.allocator, "/bin/ls2>erros.log")).?;
    defer parsed.deinit();

    try std.testing.expectEqualStrings("/bin/ls", parsed.commands.items[0].args.items[0]);
    try std.testing.expectEqualStrings("erros.log", parsed.commands.items[0].stderr_file.?);
}

test "reconhece redirecionamentos, pipeline e background" {
    var parsed = (try parse(
        std.testing.allocator,
        "/bin/cat < input.txt | /bin/grep \"hello world\" > output.txt 2> errors.txt &",
    )).?;
    defer parsed.deinit();

    try std.testing.expectEqual(@as(usize, 2), parsed.commands.items.len);
    try std.testing.expect(parsed.is_background);
    try std.testing.expectEqualStrings("/bin/cat", parsed.commands.items[0].args.items[0]);
    try std.testing.expectEqualStrings("input.txt", parsed.commands.items[0].stdin_file.?);
    try std.testing.expectEqualStrings("hello world", parsed.commands.items[1].args.items[1]);
    try std.testing.expectEqualStrings("output.txt", parsed.commands.items[1].stdout_file.?);
    try std.testing.expectEqualStrings("errors.txt", parsed.commands.items[1].stderr_file.?);
}

test "linha vazia retorna null" {
    const parsed = try parse(std.testing.allocator, " \t  ");
    try std.testing.expect(parsed == null);
}

test "rejeita pipeline com estágio vazio" {
    try std.testing.expectError(error.EmptyPipelineCommand, parse(std.testing.allocator, "echo hi |"));
    try std.testing.expectError(error.EmptyPipelineCommand, parse(std.testing.allocator, "| grep hi"));
}

test "rejeita redirecionamento sem destino" {
    try std.testing.expectError(error.MissingRedirectionTarget, parse(std.testing.allocator, "echo hi >"));
    try std.testing.expectError(error.MissingRedirectionTarget, parse(std.testing.allocator, "cat < | grep x"));
}

test "rejeita background antes do fim" {
    try std.testing.expectError(error.BackgroundNotAtEnd, parse(std.testing.allocator, "sleep 1 & echo done"));
}

test "rejeita aspas não fechadas e escape incompleto" {
    try std.testing.expectError(error.UnclosedQuote, tokenize(std.testing.allocator, "echo \"unterminated"));
    try std.testing.expectError(error.DanglingEscape, tokenize(std.testing.allocator, "echo trailing\\"));
}

test "rejeita redirecionamento duplicado do mesmo canal" {
    try std.testing.expectError(error.DuplicateRedirection, parse(std.testing.allocator, "echo hi > one.txt > two.txt"));
}
