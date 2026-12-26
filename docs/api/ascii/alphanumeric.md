# ascii.alphanumeric

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Predefined parser wrapping std.ascii.isAlphanumeric.

## Declaration

```zig
pub const alphanumeric
```

Source: `src/ascii.zig:130` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Returns one matching byte, not a boolean. ASCII parsers operate on bytes (u8), not Unicode code points; wrap and not do not independently enforce ASCII range.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub const alphanumeric = wrap(std.ascii.isAlphanumeric);
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
