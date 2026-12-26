# root.toInt

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Returns a converter delegating to std.fmt.parseInt with chosen integer type and base.

## Declaration

```zig
pub fn toInt(
    comptime Int: type,
    comptime base: u8,
) *const fn (mem.Allocator, []const u8) ConvertError!Int
```

Source: `mecha.zig:699` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Use after intToken to reject overflow of the entire matched token; use eos or a delimiter to enforce boundaries.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn toInt(
    comptime Int: type,
    comptime base: u8,
) *const fn (mem.Allocator, []const u8) ConvertError!Int {
    return struct {
        fn func(_: mem.Allocator, str: []const u8) ConvertError!Int {
            return fmt.parseInt(Int, str, base) catch return error.ConversionFailed;
        }
    }.func;
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Numeric tokens and range checking](../../practical/numeric-tokens.md).
