# ascii.range

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Matches one character in an inclusive range.

## Declaration

```zig
pub fn range(comptime start: u8, comptime end: u8) mecha.Parser(u8)
```

Source: `src/ascii.zig:58` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Use ordered bounds. ASCII parsers operate on bytes (u8), not Unicode code points; wrap and not do not independently enforce ASCII range.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn range(comptime start: u8, comptime end: u8) mecha.Parser(u8) {
    return wrap(rangePred(start, end));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
