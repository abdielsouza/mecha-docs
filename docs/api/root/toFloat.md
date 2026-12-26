# root.toFloat

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Returns a converter delegating to std.fmt.parseFloat.

## Declaration

```zig
pub fn toFloat(comptime Float: type) *const fn (mem.Allocator, []const u8) ConvertError!Float
```

Source: `mecha.zig:712` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Not a lexical float parser. Supply a parser that captures the desired numeric token first.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn toFloat(comptime Float: type) *const fn (mem.Allocator, []const u8) ConvertError!Float {
    return struct {
        fn func(_: mem.Allocator, str: []const u8) ConvertError!Float {
            return fmt.parseFloat(Float, str) catch return error.ConversionFailed;
        }
    }.func;
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
