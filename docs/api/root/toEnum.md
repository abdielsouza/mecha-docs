# root.toEnum

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Converts an exact enum field name via std.meta.stringToEnum.

## Declaration

```zig
pub fn toEnum(comptime Enum: type) *const fn (mem.Allocator, []const u8) ConvertError!Enum
```

Source: `mecha.zig:734` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Unlike enumeration, this converts a whole captured string rather than choosing a prefix.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn toEnum(comptime Enum: type) *const fn (mem.Allocator, []const u8) ConvertError!Enum {
    return struct {
        fn func(_: mem.Allocator, str: []const u8) ConvertError!Enum {
            return std.meta.stringToEnum(Enum, str) orelse error.ConversionFailed;
        }
    }.func;
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
