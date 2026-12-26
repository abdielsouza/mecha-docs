# root.discard

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Maps output to void while retaining consumption and mismatch index.

## Declaration

```zig
pub fn discard(comptime parser: anytype) Parser(void)
```

Source: `mecha.zig:948` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Does not undo allocations. Use collect=false before discarding repetition results.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn discard(comptime parser: anytype) Parser(void) {
    return parser.map(struct {
        fn d(_: anytype) void {}
    }.d);
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "discard" {
    const fa = testing.failing_allocator;
    const p1 = comptime ascii.char(' ').many(.{ .collect = false }).discard();
    try expectOk(void, 0, {}, try p1.parse(fa, "abc"));
    try expectOk(void, 1, {}, try p1.parse(fa, " abc"));
    try expectOk(void, 2, {}, try p1.parse(fa, "  abc"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Semantic values and source spans](../../practical/values-and-spans.md).

- Practical guide: [Allocation and ownership in composed grammars](../../practical/ownership.md).
