# root.toBool

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Converts exactly true or false using an enum converter.

## Declaration

```zig
pub fn toBool(allocator: mem.Allocator, str: []const u8) ConvertError!bool
```

Source: `mecha.zig:744` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Case-sensitive; other spellings fail conversion.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn toBool(allocator: mem.Allocator, str: []const u8) ConvertError!bool {
    const r = try toEnum(enum { false, true })(allocator, str);
    return r == .true;
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
