const std = @import("std");

pub const Operation = enum(u32) {
    add = 1,
    subtract = 2,
    multiply = 3,
    divide = 4,
};

pub const Status = enum(i32) {
    ok = 0,
    invalid_operation = -22, // -EINVAL
    division_by_zero = -33, // -EDOM
    arithmetic_overflow = -34, // -ERANGE
};

pub const Calculation = union(enum) {
    success: i32,
    failure: Status,
};

const min_i32: i64 = std.math.minInt(i32);
const max_i32: i64 = std.math.maxInt(i32);

fn checkedI32(value: i64) Calculation {
    if (value < min_i32 or value > max_i32) {
        return .{ .failure = .arithmetic_overflow };
    }
    return .{ .success = @intCast(value) };
}

/// Implementação pura, sem I/O nem dependências de biblioteca de usuário.
pub fn calculate(operation: u32, a: i32, b: i32) Calculation {
    const op: Operation = switch (operation) {
        1 => .add,
        2 => .subtract,
        3 => .multiply,
        4 => .divide,
        else => return .{ .failure = .invalid_operation },
    };

    return switch (op) {
        .add => checkedI32(@as(i64, a) + @as(i64, b)),
        .subtract => checkedI32(@as(i64, a) - @as(i64, b)),
        .multiply => checkedI32(@as(i64, a) * @as(i64, b)),
        .divide => blk: {
            if (b == 0) break :blk .{ .failure = .division_by_zero };
            if (a == std.math.minInt(i32) and b == -1) {
                break :blk .{ .failure = .arithmetic_overflow };
            }
            break :blk .{ .success = @divTrunc(a, b) };
        },
    };
}

/// A glue C só deve passar aqui um ponteiro interno do kernel, nunca o ponteiro
/// original do espaço de usuário. A cópia de/para user space fica na glue C.
pub export fn zigcalc_execute(
    operation: u32,
    a: i32,
    b: i32,
    result: *i32,
) callconv(.c) i32 {
    return switch (calculate(operation, a, b)) {
        .success => |value| blk: {
            result.* = value;
            break :blk @intFromEnum(Status.ok);
        },
        .failure => |status| @intFromEnum(status),
    };
}

test "soma e subtração válidas" {
    try std.testing.expectEqual(
        Calculation{ .success = 30 },
        calculate(@intFromEnum(Operation.add), 10, 20),
    );
    try std.testing.expectEqual(
        Calculation{ .success = 35 },
        calculate(@intFromEnum(Operation.subtract), 50, 15),
    );
}

test "multiplicação e divisão válidas" {
    try std.testing.expectEqual(
        Calculation{ .success = 56 },
        calculate(@intFromEnum(Operation.multiply), 7, 8),
    );
    try std.testing.expectEqual(
        Calculation{ .success = 25 },
        calculate(@intFromEnum(Operation.divide), 100, 4),
    );
    try std.testing.expectEqual(
        Calculation{ .success = -3 },
        calculate(@intFromEnum(Operation.divide), -10, 3),
    );
}

test "detecta overflow em soma, subtração e multiplicação" {
    try std.testing.expectEqual(
        Calculation{ .failure = .arithmetic_overflow },
        calculate(@intFromEnum(Operation.add), std.math.maxInt(i32), 1),
    );
    try std.testing.expectEqual(
        Calculation{ .failure = .arithmetic_overflow },
        calculate(@intFromEnum(Operation.subtract), std.math.minInt(i32), 1),
    );
    try std.testing.expectEqual(
        Calculation{ .failure = .arithmetic_overflow },
        calculate(@intFromEnum(Operation.multiply), std.math.maxInt(i32), 2),
    );
}

test "detecta divisão por zero e overflow da divisão" {
    try std.testing.expectEqual(
        Calculation{ .failure = .division_by_zero },
        calculate(@intFromEnum(Operation.divide), 10, 0),
    );
    try std.testing.expectEqual(
        Calculation{ .failure = .arithmetic_overflow },
        calculate(@intFromEnum(Operation.divide), std.math.minInt(i32), -1),
    );
}

test "rejeita operação desconhecida" {
    try std.testing.expectEqual(
        Calculation{ .failure = .invalid_operation },
        calculate(99, 10, 20),
    );
}
