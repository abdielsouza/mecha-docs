# ascii.charPred

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Returns a predicate testing byte equality.

## Declaration

```zig
pub fn charPred(comptime a: u8) *const fn (u8) bool
```

Source: `src/ascii.zig:24` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

This is a predicate, not a parser; pass to wrap. ASCII parsers operate on bytes (u8), not Unicode code points; wrap and not do not independently enforce ASCII range.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn charPred(comptime a: u8) *const fn (u8) bool {
    return struct {
        fn pred(b: u8) bool {
            return a == b;
        }
    }.pred;
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
