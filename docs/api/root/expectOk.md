# root.expectOk

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Checks successful value and expected byte index via expectResult.

## Declaration

```zig
pub fn expectOk(
    comptime T: type,
    expected_index: usize,
    expected_value: T,
    actual: Result(T),
) !void
```

Source: `mecha.zig:1339` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Pass the result of try parser.parse; caller retains cleanup responsibility.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn expectOk(
    comptime T: type,
    expected_index: usize,
    expected_value: T,
    actual: Result(T),
) !void {
    return try expectResult(T, Result(T).ok(expected_index, expected_value), actual);
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
