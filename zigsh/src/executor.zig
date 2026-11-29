const std = @import("std");
const parser = @import("parser.zig");

pub const Result = union(enum) {
    keep_running,
    exit: u8,
};

pub fn execute(
    init: std.process.Init,
    pipeline: *const parser.Pipeline,
    background_jobs: *std.Io.Group,
) !Result {
    if (pipeline.commands.items.len == 0) return .keep_running;

    if (pipeline.commands.items.len == 1 and !pipeline.is_background) {
        if (try runBuiltin(init, &pipeline.commands.items[0])) |result| {
            return result;
        }
    }

    try spawnPipeline(init, pipeline, background_jobs);
    return .keep_running;
}

fn runBuiltin(init: std.process.Init, command: *const parser.Command) !?Result {
    const args = command.args.items;
    if (args.len == 0) return null;

    const name = args[0];

    if (std.mem.eql(u8, name, "cd")) {
        if (args.len > 2) {
            std.debug.print("Uso: cd [diretório]\n", .{});
            return .keep_running;
        }
        const path = if (args.len == 2)
            args[1]
        else
            init.environ_map.get("HOME") orelse "/";

        const target_dir = std.Io.Dir.cwd().openDir(init.io, path, .{}) catch |err| {
            std.debug.print("cd: não foi possível acessar '{s}': {s}\n", .{ path, @errorName(err) });
            return .keep_running;
        };
        defer target_dir.close(init.io);

        std.process.setCurrentDir(init.io, target_dir) catch |err| {
            std.debug.print("cd: não foi possível mudar para '{s}': {s}\n", .{ path, @errorName(err) });
        };
        return .keep_running;
    }

    if (std.mem.eql(u8, name, "pwd")) {
        if (args.len != 1) {
            std.debug.print("Uso: pwd\n", .{});
            return .keep_running;
        }
        var cwd_buffer: [std.Io.Dir.max_path_bytes]u8 = undefined;
        const cwd_len = try std.process.currentPath(init.io, &cwd_buffer);
        try std.Io.File.stdout().writeStreamingAll(init.io, cwd_buffer[0..cwd_len]);
        try std.Io.File.stdout().writeStreamingAll(init.io, "\n");
        return .keep_running;
    }

    if (std.mem.eql(u8, name, "help")) {
        try std.Io.File.stdout().writeStreamingAll(
            init.io,
            \\Comandos internos:
            \\  cd [diretório]  altera o diretório atual
            \\  pwd             mostra o diretório atual
            \\  help            mostra esta ajuda
            \\  exit [código]   encerra o shell
            \\
            \\Comandos externos:
            \\  comando [args]  executa um programa
            \\  < arquivo      redireciona stdin
            \\  > arquivo      redireciona stdout
            \\  2> arquivo     redireciona stderr
            \\  comando | cmd  conecta comandos por pipeline
            \\  comando &      executa em segundo plano
            \\
        );
        return .keep_running;
    }

    if (std.mem.eql(u8, name, "exit")) {
        if (args.len > 2) {
            std.debug.print("Uso: exit [código]\n", .{});
            return .keep_running;
        }
        var code: u8 = 0;
        if (args.len == 2) {
            code = std.fmt.parseInt(u8, args[1], 10) catch {
                std.debug.print("exit: código inválido '{s}' (use um número entre 0 e 255)\n", .{args[1]});
                return .keep_running;
            };
        }
        return .{ .exit = code };
    }

    return null;
}

fn spawnPipeline(
    init: std.process.Init,
    pipeline: *const parser.Pipeline,
    background_jobs: *std.Io.Group,
) !void {
    const allocator = init.arena.allocator();
    const commands = pipeline.commands.items;

    if (commands.len > 1) {
        for (commands, 0..) |command, index| {
            if (index > 0 and command.stdin_file != null) {
                std.debug.print("zigsh: redirecionamento '<' só é permitido no primeiro comando de um pipeline\n", .{});
                return;
            }
            if (index + 1 < commands.len and command.stdout_file != null) {
                std.debug.print("zigsh: redirecionamento '>' só é permitido no último comando de um pipeline\n", .{});
                return;
            }
        }
    }

    var children: std.ArrayList(std.process.Child) = .empty;
    try children.ensureTotalCapacity(allocator, commands.len);
    errdefer {
        for (children.items) |*child| {
            _ = child.kill(init.io) catch {};
        }
        children.deinit(allocator);
    }

    var previous_pipe: ?std.Io.File = null;
    errdefer if (previous_pipe) |file| file.close(init.io);

    for (commands, 0..) |command, index| {
        const is_last = index + 1 == commands.len;
        var child = try spawnOne(init.io, command, previous_pipe, !is_last);
        previous_pipe = null;

        if (!is_last) {
            previous_pipe = child.stdout orelse return error.MissingPipelinePipe;
            child.stdout = null;
        }

        children.appendAssumeCapacity(child);
    }

    if (pipeline.is_background) {
        for (children.items) |child| {
            background_jobs.async(init.io, reapChild, .{ init.io, child });
        }
        try std.Io.File.stdout().writeStreamingAll(
            init.io,
            "[Processo(s) disparado(s) em segundo plano]\n",
        );
        children.clearRetainingCapacity();
        return;
    }

    for (children.items) |*child| {
        _ = try child.wait(init.io);
    }
    children.clearRetainingCapacity();
}

fn spawnOne(
    io: std.Io,
    command: *const parser.Command,
    previous_pipe: ?std.Io.File,
    pipe_stdout: bool,
) !std.process.Child {
    const cwd = std.Io.Dir.cwd();

    var input_file: ?std.Io.File = null;
    defer if (input_file) |file| file.close(io);

    var output_file: ?std.Io.File = null;
    defer if (output_file) |file| file.close(io);

    var error_file: ?std.Io.File = null;
    defer if (error_file) |file| file.close(io);

    if (command.stdin_file) |path| {
        input_file = try cwd.openFile(io, path, .{ .mode = .read_only });
    }
    if (command.stdout_file) |path| {
        output_file = try cwd.createFile(io, path, .{});
    }
    if (command.stderr_file) |path| {
        error_file = try cwd.createFile(io, path, .{});
    }

    const child_stdin: std.process.SpawnOptions.StdIo =
        if (previous_pipe) |pipe| .{ .file = pipe }
        else if (input_file) |file| .{ .file = file }
        else .inherit;

    const child_stdout: std.process.SpawnOptions.StdIo =
        if (pipe_stdout) .pipe
        else if (output_file) |file| .{ .file = file }
        else .inherit;

    const child_stderr: std.process.SpawnOptions.StdIo =
        if (error_file) |file| .{ .file = file }
        else .inherit;

    const child = try std.process.spawn(io, .{
        .argv = command.args.items,
        .stdin = child_stdin,
        .stdout = child_stdout,
        .stderr = child_stderr,
    });

    if (previous_pipe) |pipe| pipe.close(io);
    return child;
}

fn reapChild(io: std.Io, child: std.process.Child) void {
    var owned_child = child;
    _ = owned_child.wait(io) catch {};
}
