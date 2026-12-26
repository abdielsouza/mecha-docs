# ascii.rangePred

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Returns a predicate testing an inclusive byte range.

## Declaration

```zig
pub fn rangePred(comptime start: u8, comptime end: u8) *const fn (u8) bool
```

Source: `src/ascii.zig:45` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Use ordered bounds; this is not a parser. ASCII parsers operate on bytes (u8), not Unicode code points; wrap and not do not independently enforce ASCII range.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn rangePred(comptime start: u8, comptime end: u8) *const fn (u8) bool {
    return struct {
        fn pred(c: u8) bool {
            return switch (c) {
                start...end => true,
                else => false,
            };
        }
    }.pred;
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
