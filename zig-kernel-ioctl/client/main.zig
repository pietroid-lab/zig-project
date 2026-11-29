const std = @import("std");

const c = @cImport({
    @cInclude("fcntl.h");
    @cInclude("sys/ioctl.h");
    @cInclude("unistd.h");
    @cInclude("errno.h");
    @cInclude("zigcalc_ioctl.h");
});

const CliOperation = enum {
    add,
    subtract,
    multiply,
    divide,
};

fn parseOperation(value: []const u8) ?CliOperation {
    if (std.mem.eql(u8, value, "soma")) return .add;
    if (std.mem.eql(u8, value, "sub")) return .subtract;
    if (std.mem.eql(u8, value, "mult")) return .multiply;
    if (std.mem.eql(u8, value, "div")) return .divide;
    return null;
}

fn ioctlCommand(operation: CliOperation) c_ulong {
    return @intCast(switch (operation) {
        .add => c.ZIGCALC_IOC_ADD,
        .subtract => c.ZIGCALC_IOC_SUB,
        .multiply => c.ZIGCALC_IOC_MUL,
        .divide => c.ZIGCALC_IOC_DIV,
    });
}

fn printUsage() void {
    std.debug.print(
        \\Uso: zigcalc <soma|sub|mult|div> <inteiro> <inteiro>
        \\
        \\Exemplos:
        \\  zigcalc soma 10 20
        \\  zigcalc sub 50 15
        \\  zigcalc mult 7 8
        \\  zigcalc div 100 4
        \\
    , .{});
}

fn printErrno(errno: c_int) void {
    switch (errno) {
        14 => std.debug.print("Erro: endereço de usuário inválido (-EFAULT)\n", .{}),
        33 => std.debug.print("Erro: divisão por zero (-EDOM)\n", .{}),
        34 => std.debug.print("Erro: overflow aritmético (-ERANGE)\n", .{}),
        25 => std.debug.print("Erro: operação ioctl não reconhecida (-ENOTTY)\n", .{}),
        else => std.debug.print("Erro: ioctl falhou (errno={d})\n", .{errno}),
    }
}

/// O cliente só prepara a requisição, chama ioctl e exibe o resultado.
/// Nenhuma operação matemática é calculada no espaço de usuário.
pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const args = try init.minimal.args.toSlice(allocator);

    if (args.len != 4) {
        printUsage();
        return error.InvalidArguments;
    }

    const operation = parseOperation(args[1]) orelse {
        std.debug.print("Operação desconhecida: {s}\n", .{args[1]});
        printUsage();
        return error.InvalidOperation;
    };

    const a = std.fmt.parseInt(i32, args[2], 10) catch {
        std.debug.print("Primeiro operando inválido: {s}\n", .{args[2]});
        return error.InvalidOperand;
    };
    const b = std.fmt.parseInt(i32, args[3], 10) catch {
        std.debug.print("Segundo operando inválido: {s}\n", .{args[3]});
        return error.InvalidOperand;
    };

    const fd = c.open("/dev/zigcalc", c.O_RDWR);
    if (fd < 0) {
        const errno = c.__errno_location().*;
        std.debug.print(
            "Não foi possível abrir /dev/zigcalc (errno={d}). O módulo está carregado e o dispositivo existe?\n",
            .{errno},
        );
        return error.DeviceOpenFailed;
    }
    defer {
        _ = c.close(fd);
    }

    var request = c.struct_zigcalc_request{
        .a = a,
        .b = b,
        .result = 0,
    };

    const status = c.ioctl(
        fd,
        ioctlCommand(operation),
        @as(*anyopaque, @ptrCast(&request)),
    );

    if (status < 0) {
        printErrno(c.__errno_location().*);
        return error.IoctlFailed;
    }

    const output = try std.fmt.allocPrint(allocator, "Resultado: {d}\n", .{request.result});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
