# root.ConvertError

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Adds ConversionFailed to the outer parser Error set.

## Declaration

```zig
pub const ConvertError = error{ConversionFailed} || Error;
```

Source: `mecha.zig:670` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

convert translates ConversionFailed into ordinary mismatch at zero; other errors propagate.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub const ConvertError = error{ConversionFailed} || Error;
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
