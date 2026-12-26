# root.expectErr

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Checks ordinary mismatch and expected index via expectResult.

## Declaration

```zig
pub fn expectErr(comptime T: type, expected: usize, actual: Result(T)) !void
```

Source: `mecha.zig:1335` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Outer errors must be handled separately.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn expectErr(comptime T: type, expected: usize, actual: Result(T)) !void {
    return try expectResult(T, Result(T).err(expected), actual);
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
