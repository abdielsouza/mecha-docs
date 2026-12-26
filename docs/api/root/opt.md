# root.opt

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Returns optional child output; ordinary failure becomes success with null and index zero.

## Declaration

```zig
pub fn opt(comptime parser: anytype) Parser(?ParserResult(@TypeOf(parser)))
```

Source: `mecha.zig:341` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Outer errors propagate. A successful zero-width child is distinct from null. Optional parsing can hide a malformed prefix.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn opt(comptime parser: anytype) Parser(?ParserResult(@TypeOf(parser))) {
    const Res = Result(?ParserResult(@TypeOf(parser)));
    return .{ .parse = struct {
        fn parse(allocator: mem.Allocator, str: []const u8) Error!Res {
            const res = try parser.parse(allocator, str);
            return switch (res.value) {
                .ok => |value| Res.ok(res.index, value),
                .err => Res.ok(0, null),
            };
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "opt" {
    const fa = testing.failing_allocator;
    const p1 = comptime ascii.range('a', 'z').opt();
    try expectOk(?u8, 1, 'a', try p1.parse(fa, "a"));
    try expectOk(?u8, 1, 'a', try p1.parse(fa, "aa"));
    try expectOk(?u8, 0, null, try p1.parse(fa, "1"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Ordered choice and backtracking](../../practical/choice-and-backtracking.md).

- Practical guide: [Failure offsets and diagnostic policy](../../practical/diagnostics.md).
