# root.ref

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Defers parser construction through a zero-argument function returning a parser.

## Declaration

```zig
pub fn ref(comptime func: anytype) ReturnType(@TypeOf(func))
```

Source: `mecha.zig:1176` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Supports consuming recursion, not left recursion. Deep nesting can exhaust the stack.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn ref(comptime func: anytype) ReturnType(@TypeOf(func)) {
    const P = ReturnType(@TypeOf(func));
    return .{ .parse = struct {
        fn parse(allocator: mem.Allocator, str: []const u8) Error!Result(ParserResult(P)) {
            return func().parse(allocator, str);
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "ref" {
    const fa = testing.failing_allocator;
    const Scope = struct {
        const digit = ascii.digit(10).discard();
        const digits = oneOf(.{
            combine(.{ digit, ref(digitsRef) }),
            digit,
        });
        fn digitsRef() Parser(void) {
            return digits;
        }
    };

    try expectOk(void, 1, {}, try Scope.digit.parse(fa, "0"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
