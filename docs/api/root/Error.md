# root.Error

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Outer error set: `OtherError` and allocator errors. This is distinct from ordinary grammar mismatch.

## Declaration

```zig
pub const Error = error{OtherError} || mem.Allocator.Error;
```

Source: `mecha.zig:63` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Use `try` for the outer error union and switch on the inner result. Alternatives do not recover from outer errors.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub const Error = error{OtherError} || mem.Allocator.Error;
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Failure offsets and diagnostic policy](../../practical/diagnostics.md).
