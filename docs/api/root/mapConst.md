# root.mapConst

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Replaces successful output with a compile-time constant, preserving index.

## Declaration

```zig
pub fn mapConst(
    comptime parser: anytype,
    comptime value: anytype,
) Parser(@TypeOf(value))
```

Source: `mecha.zig:816` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Useful for operator tags and keywords. Explicitly cast constants to a common type for alternatives. Does not free replaced values.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn mapConst(
    comptime parser: anytype,
    comptime value: anytype,
) Parser(@TypeOf(value)) {
    const Res = Result(@TypeOf(value));
    typecheckParser(@TypeOf(parser));
    return .{ .parse = struct {
        fn parse(allocator: mem.Allocator, str: []const u8) Error!Res {
            const res = try parser.parse(allocator, str);
            return switch (res.value) {
                .ok => Res.ok(res.index, value),
                .err => Res.err(res.index),
            };
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "mapConst" {
    const fa = testing.failing_allocator;
    const p1 = comptime string("123")
        .asStr()
        .mapConst(@as(u8, 3));
    try expectOk(u8, 3, 3, try p1.parse(fa, "123"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Semantic values and source spans](../../practical/values-and-spans.md).

- Practical guide: [Allocation and ownership in composed grammars](../../practical/ownership.md).
