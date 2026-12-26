# root.int

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Accumulates digits with checked multiply and add/subtract. Returns a typed integer.

## Declaration

```zig
pub fn int(comptime Int: type, comptime options: IntOptions) Parser(Int)
```

Source: `mecha.zig:1038` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

After a valid first digit, overflow or invalid digit stops parsing successfully at the preceding prefix. Unsigned negative values generally fail (negative zero can succeed). Prefer intToken + toInt for strict range checks.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn int(comptime Int: type, comptime options: IntOptions) Parser(Int) {
    debug.assert(options.max_digits != 0);
    const Res = Result(Int);
    return .{ .parse = struct {
        fn parse(_: mem.Allocator, str: []const u8) Error!Res {
            if (options.parse_sign and str.len != 0) {
                var res = switch (str[0]) {
                    '+' => try parseAfterSign(str[1..], add),
                    '-' => try parseAfterSign(str[1..], sub),
                    else => return parseAfterSign(str, add),
                };
                if (res.value == .ok)
                    res.index += 1;
                return res;
            }
            return parseAfterSign(str, add);
        }

        fn parseAfterSign(
            str: []const u8,
            add_sub: *const fn (Int, Int) Overflow!Int,
        ) Error!Res {
            if (str.len == 0)
                return Res.err(0);

            const max_digits = @min(str.len, options.max_digits);
            const first = fmt.charToDigit(str[0], options.base) catch return Res.err(0);
            const first_casted = math.cast(Int, first) orelse return Res.err(0);

            var res = add_sub(0, first_casted) catch return Res.err(0);
            const end = for (str[1..max_digits], 0..) |c, i| {
                const d = fmt.charToDigit(c, options.base) catch break i;
                const casted_b = math.cast(Int, options.base) orelse break i;
                const casted_d = math.cast(Int, d) orelse break i;

                const next = math.mul(Int, res, casted_b) catch break i;
                res = add_sub(next, casted_d) catch break i;
            } else max_digits - 1;

            return Res.ok(end + 1, res);
        }

        const Overflow = error{Overflow};

        fn add(a: Int, b: Int) Overflow!Int {
            return math.add(Int, a, b);
        }

        fn sub(a: Int, b: Int) Overflow!Int {
            return math.sub(Int, a, b);
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "int" {
    const fa = testing.failing_allocator;
    const p1 = int(u8, .{});
    try expectOk(u8, 1, 0, try p1.parse(fa, "0"));
    try expectOk(u8, 1, 1, try p1.parse(fa, "1"));
    try expectOk(u8, 1, 1, try p1.parse(fa, "1a"));
    try expectOk(u8, 3, 255, try p1.parse(fa, "255"));
    try expectOk(u8, 3, 255, try p1.parse(fa, "2555"));
    try expectOk(u8, 2, 25, try p1.parse(fa, "256"));
    try expectOk(u8, 4, 255, try p1.parse(fa, "+255"));
    try expectErr(u8, 0, try p1.parse(fa, "-255"));

    const p2 = int(u8, .{ .base = 16 });
    try expectOk(u8, 1, 0x00, try p2.parse(fa, "0"));
    try expectOk(u8, 1, 0x01, try p2.parse(fa, "1"));
    try expectOk(u8, 2, 0x1a, try p2.parse(fa, "1a"));
    try expectOk(u8, 1, 0x01, try p2.parse(fa, "1g"));
    try expectOk(u8, 2, 0xff, try p2.parse(fa, "ff"));
    try expectOk(u8, 2, 0xff, try p2.parse(fa, "FF"));
    try expectOk(u8, 4, 0xff, try p2.parse(fa, "00FF"));
    try expectOk(u8, 2, 0x10, try p2.parse(fa, "100"));
    try expectOk(u8, 1, 0x0f, try p2.parse(fa, "fg"));
    try expectOk(u8, 3, 0xff, try p2.parse(fa, "+ff"));
    try expectErr(u8, 0, try p2.parse(fa, "-ff"));

    const p3 = int(u8, .{ .base = 16, .max_digits = 2 });
    try expectOk(u8, 2, 0xff, try p3.parse(fa, "FF"));
    try expectOk(u8, 2, 0x00, try p3.parse(fa, "00FF"));

    const p4 = int(isize, .{});
    try expectOk(isize, 4, 255, try p4.parse(fa, "+255"));
    try expectOk(isize, 4, -255, try p4.parse(fa, "-255"));

    const p5 = int(isize, .{ .parse_sign = false });
    try expectOk(isize, 3, 255, try p5.parse(fa, "255"));
    try expectErr(isize, 0, try p5.parse(fa, "+255"));
    try expectErr(isize, 0, try p5.parse(fa, "-255"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Numeric tokens and range checking](../../practical/numeric-tokens.md).
