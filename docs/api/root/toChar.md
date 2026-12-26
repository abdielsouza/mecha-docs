# root.toChar

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Converts a slice containing exactly one valid UTF-8 code point to u21.

## Declaration

```zig
pub fn toChar(_: mem.Allocator, str: []const u8) ConvertError!u21
```

Source: `mecha.zig:721` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Empty, malformed or multi-code-point input fails conversion; despite the comment it does not accept a longer string.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn toChar(_: mem.Allocator, str: []const u8) ConvertError!u21 {
    if (str.len == 0)
        return error.ConversionFailed;

    const cp_len = unicode.utf8ByteSequenceLength(str[0]) catch return error.ConversionFailed;
    if (cp_len != str.len)
        return error.ConversionFailed;

    return unicode.utf8Decode(str[0..cp_len]) catch return error.ConversionFailed;
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
