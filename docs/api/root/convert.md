# root.convert

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Runs child then an allocator-aware fallible conversion callback. Return type is inferred from callback error-union payload.

## Declaration

```zig
pub fn convert(
    comptime parser: anytype,
    comptime conv: anytype,
) Parser(ReturnTypeErrorPayload(@TypeOf(conv)))
```

Source: `mecha.zig:675` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Child mismatch retains index; ConversionFailed resets it to zero. No automatic cleanup of child output.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn convert(
    comptime parser: anytype,
    comptime conv: anytype,
) Parser(ReturnTypeErrorPayload(@TypeOf(conv))) {
    const Res = Result(ReturnTypeErrorPayload(@TypeOf(conv)));
    return .{ .parse = struct {
        fn parse(allocator: mem.Allocator, str: []const u8) Error!Res {
            const res = try parser.parse(allocator, str);
            switch (res.value) {
                .err => return Res.err(res.index),
                .ok => |value| {
                    const v = conv(allocator, value) catch |err| switch (@as(ConvertError, err)) {
                        error.ConversionFailed => return Res.err(0),
                        error.OtherError, error.OutOfMemory => |e| return e,
                    };
                    return Res.ok(res.index, v);
                },
            }
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "convert" {
    const fa = testing.failing_allocator;

    const p1 = comptime string("123")
        .asStr()
        .convert(toInt(u8, 10));
    try expectOk(u8, 3, 123, try p1.parse(fa, "123"));
    try expectOk(u8, 3, 123, try p1.parse(fa, "123a"));
    try expectErr(u8, 0, try p1.parse(fa, "12"));

    const p2 = comptime string("a")
        .asStr()
        .convert(toChar);
    try expectOk(u21, 1, 'a', try p2.parse(fa, "a"));
    try expectOk(u21, 1, 'a', try p2.parse(fa, "aa"));
    try expectErr(u21, 0, try p2.parse(fa, "b"));

    const p3 = comptime rest.convert(toBool);
    try expectOk(bool, 4, true, try p3.parse(fa, "true"));
    try expectOk(bool, 5, false, try p3.parse(fa, "false"));
    try expectErr(bool, 0, try p3.parse(fa, "b"));

    const p4 = comptime string("1.23")
        .asStr()
        .convert(toFloat(f32));
    try expectOk(f32, 4, 1.23, try p4.parse(fa, "1.23"));
    try expectOk(f32, 4, 1.23, try p4.parse(fa, "1.23a"));
    try expectErr(f32, 0, try p4.parse(fa, "1.2"));

    const E = enum(u8) { a, b, _ };
    const p5 = comptime rest.convert(toEnum(E));
    try expectOk(E, 1, .a, try p5.parse(fa, "a"));
    try expectOk(E, 1, .b, try p5.parse(fa, "b"));
    try expectErr(E, 0, try p5.parse(fa, "2"));

    const p6 = comptime string("Ā")
        .asStr()
        .convert(toChar);
    try expectOk(u21, 2, 0x100, try p6.parse(fa, "Āā"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Numeric tokens and range checking](../../practical/numeric-tokens.md).

- Practical guide: [Failure offsets and diagnostic policy](../../practical/diagnostics.md).

- Practical guide: [Allocation and ownership in composed grammars](../../practical/ownership.md).
