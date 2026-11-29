const std = @import("std");
const parser = @import("parser.zig");
const executor = @import("executor.zig");

pub fn main(init: std.process.Init) !void {
    var background_jobs: std.Io.Group = .init;
    var exit_code: u8 = 0;

    try repl(init, &background_jobs, &exit_code);
    try background_jobs.await(init.io);

    if (exit_code != 0) std.process.exit(exit_code);
}

fn repl(
    init: std.process.Init,
    background_jobs: *std.Io.Group,
    exit_code: *u8,
) !void {
    var input_buffer: [64 * 1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().readerStreaming(init.io, &input_buffer);
    const stdout = std.Io.File.stdout();

    while (true) {
        {
            var scratch_arena = std.heap.ArenaAllocator.init(init.arena.allocator());
            defer scratch_arena.deinit();
            const allocator = scratch_arena.allocator();

            const cwd = try std.process.currentPathAlloc(init.io, allocator);
            try stdout.writeStreamingAll(init.io, "zigsh [");
            try stdout.writeStreamingAll(init.io, cwd);
            try stdout.writeStreamingAll(init.io, "]> ");
        }

        const line = stdin_reader.interface.takeDelimiter('\n') catch |err| {
            std.debug.print("zigsh: erro ao ler entrada: {s}\n", .{@errorName(err)});
            return;
        } orelse break;

        var command_arena = std.heap.ArenaAllocator.init(init.arena.allocator());
        defer command_arena.deinit();
        const allocator = command_arena.allocator();

        var pipeline = parser.parse(allocator, line) catch |err| {
            std.debug.print("zigsh: erro de sintaxe: {s}\n", .{@errorName(err)});
            continue;
        } orelse continue;
        defer pipeline.deinit();

        const result = executor.execute(init, &pipeline, background_jobs) catch |err| {
            std.debug.print("zigsh: falha ao executar comando: {s}\n", .{@errorName(err)});
            continue;
        };

        switch (result) {
            .keep_running => {},
            .exit => |code| {
                exit_code.* = code;
                return;
            },
        }
    }
}
