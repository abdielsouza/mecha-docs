const m = @import("mecha");
const std = @import("std");
const ws = m.ascii.whitespace.many(.{ .collect = false }).discard();
const ws1 = m.ascii.whitespace.many(.{ .collect = false, .min = 1 }).discard();
const start = m.oneOf(.{ m.ascii.alphabetic, m.ascii.char('_') });
const tail = m.oneOf(.{ m.ascii.alphanumeric, m.ascii.char('_') });
const ident = m.combine(.{ start, tail.many(.{ .collect = false }) }).asStr();
const number = m.intToken(.{}).convert(m.toInt(i32, 10));
const Declaration = struct { name: []const u8, value: i32 };
const declaration = m.combine(.{ m.string("let").discard(), ws1, ident, ws, m.ascii.char('=').discard(), ws, number, ws, m.ascii.char(';').discard(), ws }).map(m.toStruct(Declaration));
const program = m.combine(.{ ws, declaration.many(.{ .min = 1 }), m.eos });
test "declarations" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const input = "let x = 42; let y = -7;";
    const r = try program.parse(a, input);
    try std.testing.expect(r.value == .ok);
    try std.testing.expectEqual(input.len, r.index);
    try std.testing.expectEqual(@as(usize, 2), r.value.ok.len);
    try std.testing.expectEqualStrings("x", r.value.ok[0].name);
    try std.testing.expectEqual(@as(i32, -7), r.value.ok[1].value);
    for ([_][]const u8{ "", "letter = 1;", "let x = 1", "let x = 2147483648;" }) |bad| {
        try std.testing.expect((try program.parse(a, bad)).value == .err);
    }
}
test "ordered choice and rollback" {
    const a = std.testing.failing_allocator;
    const p = m.oneOf(.{ m.string("a"), m.string("ab") });
    try m.expectOk([]const u8, 1, "a", try p.parse(a, "ab"));
    const list = m.ascii.digit(10).many(.{ .collect = false, .separator = m.ascii.char(',').discard() });
    try m.expectOk([]const u8, 3, "1,2", try list.parse(a, "1,2,"));
}
test "overflow prefix and strict conversion" {
    const a = std.testing.failing_allocator;
    try m.expectOk(u8, 2, 25, try m.int(u8, .{}).parse(a, "256"));
    try m.expectErr(i32, 0, try number.parse(a, "2147483648"));
}

test "choice is not revisited after success" {
    const a = std.testing.failing_allocator;
    const p = m.combine(.{ m.oneOf(.{ m.string("a"), m.string("ab") }), m.eos });
    try m.expectErr([]const u8, 1, try p.parse(a, "ab"));
}
test "failure offsets through wrappers" {
    const a = std.testing.failing_allocator;
    const p = m.combine(.{ m.string("ab"), m.string("cd") });
    try std.testing.expectEqual(@as(usize, 2), (try p.parse(a, "abX")).index);
    try m.expectErr([]const u8, 0, try p.asStr().parse(a, "abX"));
    const r = try p.opt().parse(a, "abX");
    try std.testing.expect(r.value == .ok);
    try std.testing.expect(r.value.ok == null);
    try std.testing.expectEqual(@as(usize, 0), r.index);
}
test "separator rollback versus exact count" {
    const a = std.testing.failing_allocator;
    const sep = m.ascii.char(',').discard();
    const p = m.ascii.digit(10).many(.{ .collect = false, .min = 1, .separator = sep });
    const q = m.ascii.digit(10).manyN(2, .{ .separator = sep });
    try m.expectOk([]const u8, 1, "1", try p.parse(a, "1,"));
    try m.expectErr([2]u8, 2, try q.parse(a, "1,"));
}
test "UTF-8 byte offsets and truncated input" {
    const a = std.testing.failing_allocator;
    try m.expectOk(u8, 1, 0xc3, try m.ascii.char(0xc3).parse(a, "é!"));
    try m.expectOk(u21, 2, 0xe9, try m.utf8.char(0xe9).parse(a, "é!"));
    try m.expectErr(u21, 0, try m.utf8.char(0xe9).parse(a, "\xc3"));
}
test "bounded nullable repetition" {
    const p = m.noop.many(.{ .collect = false, .min = 2, .max = 2 });
    try m.expectOk([]const u8, 0, "", try p.parse(std.testing.failing_allocator, "abc"));
}
