# root.unionInit

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Returns a mapper that initializes a tagged union using the chosen tag and payload.

## Declaration

```zig
pub fn unionInit(comptime T: type, comptime tag: @typeInfo(T).@"union".tag_type.?) ToStructResult(T)
```

Source: `mecha.zig:880` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Payload must fit the selected field; useful to normalize heterogeneous branches before oneOf.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn unionInit(comptime T: type, comptime tag: @typeInfo(T).@"union".tag_type.?) ToStructResult(T) {
    return struct {
        fn func(x: anytype) T {
            return @unionInit(T, @tagName(tag), x);
        }
    }.func;
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Semantic values and source spans](../../practical/values-and-spans.md).
