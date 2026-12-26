const std = @import("std");
const m = @import("mecha");
const A = std.mem.Allocator;
pub const Expr = union(enum) {
    integer: i64,
    name: []const u8,
    unary: struct { op: u8, operand: *Expr },
    binary: struct { left: *Expr, op: u8, right: *Expr },
    call: struct { name: []const u8, args: []*Expr },
};
pub const Stmt = union(enum) {
    binding: struct { name: []const u8, value: *Expr },
    returning: *Expr,
    conditional: struct { condition: *Expr, body: []*Stmt },
    function: struct { name: []const u8, params: [][]const u8, body: []*Stmt },
};
const ws = m.ascii.whitespace.many(.{ .collect = false }).discard();
const ws1 = m.ascii.whitespace.many(.{ .collect = false, .min = 1 }).discard();
fn tok(comptime p: anytype) m.Parser(p.T) { return m.combine(.{ p, ws }); }
fn punct(comptime c: u8) m.Parser(void) { return tok(m.ascii.char(c).discard()); }
fn keyword(comptime s: []const u8) m.Parser(void) { return m.combine(.{ m.string(s).discard(), ws1 }); }
const first = m.oneOf(.{ m.ascii.alphabetic, m.ascii.char('_') });
const next = m.oneOf(.{ m.ascii.alphanumeric, m.ascii.char('_') });
fn checkName(_: A, s: []const u8) m.ConvertError![]const u8 {
    for ([_][]const u8{ "let", "return", "if", "fn" }) |k| {
        if (std.mem.eql(u8, s, k)) return error.ConversionFailed;
    }
    return s;
}
const name = tok(m.combine(.{ first, next.many(.{ .collect = false }) }).asStr().convert(checkName));
const number = tok(m.intToken(.{ .parse_sign = false }).convert(m.toInt(i64, 10)));
fn node(a: A, v: Expr) m.Error!*Expr { const p = try a.create(Expr); p.* = v; return p; }
fn stmt(a: A, v: Stmt) m.Error!*Stmt { const p = try a.create(Stmt); p.* = v; return p; }
fn numNode(a: A, n: i64) m.ConvertError!*Expr { return node(a, .{ .integer = n }); }
fn nameNode(a: A, n: []const u8) m.ConvertError!*Expr { return node(a, .{ .name = n }); }
fn callNode(a: A, t: anytype) m.ConvertError!*Expr { return node(a, .{ .call = .{ .name = t[0], .args = t[1] } }); }
fn exprRef() m.Parser(*Expr) { return sum; }
const expression = m.ref(exprRef);
const args = expression.many(.{ .separator = punct(',') });
const call = m.combine(.{ name, punct('('), args, punct(')') }).convert(callNode);
const atom = m.oneOf(.{ call, name.convert(nameNode), number.convert(numNode), m.combine(.{ punct('('), expression, punct(')') }) });
const Unary = struct { op: u8, operand: *Expr };
fn unaryNode(a: A, t: anytype) m.ConvertError!*Expr { return node(a, .{ .unary = .{ .op = t[0], .operand = t[1] } }); }
fn unaryRef() m.Parser(*Expr) { return unary; }
const unary = m.oneOf(.{ m.combine(.{ tok(m.ascii.char('-')), m.ref(unaryRef) }).convert(unaryNode), atom });
const Tail = struct { op: u8, rhs: *Expr };
fn fold(a: A, t: anytype) m.ConvertError!*Expr {
    var left: *Expr = t[0];
    for (t[1]) |part| left = try node(a, .{ .binary = .{ .left = left, .op = part.op, .right = part.rhs } });
    return left;
}
const mulop = tok(m.oneOf(.{ m.ascii.char('*'), m.ascii.char('/') }));
const addop = tok(m.oneOf(.{ m.ascii.char('+'), m.ascii.char('-') }));
const product = m.combine(.{ unary, m.combine(.{ mulop, unary }).map(m.toStruct(Tail)).many(.{}) }).convert(fold);
const sum = m.combine(.{ product, m.combine(.{ addop, product }).map(m.toStruct(Tail)).many(.{}) }).convert(fold);
fn bindingNode(a: A, t: anytype) m.ConvertError!*Stmt { return stmt(a, .{ .binding = .{ .name = t[0], .value = t[1] } }); }
fn returnNode(a: A, e: *Expr) m.ConvertError!*Stmt { return stmt(a, .{ .returning = e }); }
fn ifNode(a: A, t: anytype) m.ConvertError!*Stmt { return stmt(a, .{ .conditional = .{ .condition = t[0], .body = t[1] } }); }
fn fnNode(a: A, t: anytype) m.ConvertError!*Stmt { return stmt(a, .{ .function = .{ .name = t[0], .params = t[1], .body = t[2] } }); }
fn statementRef() m.Parser(*Stmt) { return statement; }
const block = m.combine(.{ punct('{'), m.ref(statementRef).many(.{}), punct('}') });
const binding = m.combine(.{ keyword("let"), name, punct('='), expression, punct(';') }).convert(bindingNode);
const returning = m.combine(.{ keyword("return"), expression, punct(';') }).convert(returnNode);
const conditional = m.combine(.{ keyword("if"), expression, block }).convert(ifNode);
const function = m.combine(.{ keyword("fn"), name, punct('('), name.many(.{ .separator = punct(',') }), punct(')'), block }).convert(fnNode);
const statement = m.oneOf(.{ binding, returning, conditional, function });
pub const program = m.combine(.{ ws, statement.many(.{}), m.eos });
pub const full_expression = m.combine(.{ ws, expression, m.eos });

test "precedence and associativity" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const r = try full_expression.parse(a, "8-3-2*4");
    try std.testing.expect(r.value == .ok);
    const root = r.value.ok.binary;
    try std.testing.expectEqual(@as(u8, '-'), root.op);
    try std.testing.expectEqual(@as(u8, '-'), root.left.binary.op);
    try std.testing.expectEqual(@as(u8, '*'), root.right.binary.op);
}
test "nested statements and calls" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const r = try program.parse(arena.allocator(), "fn f(x) { if x { return g(x, 2); } return -x; } let y = f(3);");
    try std.testing.expect(r.value == .ok);
    try std.testing.expectEqual(@as(usize, 2), r.value.ok.len);
    try std.testing.expectEqualStrings("f", r.value.ok[0].function.name);
    try std.testing.expectEqual(@as(usize, 2), r.value.ok[0].function.body[0].conditional.body[0].returning.call.args.len);
}
test "reject malformed programs" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    for ([_][]const u8{ "let x = 1+;", "let x = f(1,);", "let if = 2;", "fn f(x { return x; }", "if x {", "let x = 9223372036854775808;" }) |s| {
        try std.testing.expect((try program.parse(arena.allocator(), s)).value == .err);
    }
}
