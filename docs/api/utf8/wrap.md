# utf8.wrap

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Builds a parser from a compile-time predicate.

## Declaration

```zig
pub fn wrap(comptime predicate: *const fn (u21) bool) mecha.Parser(u21)
```

Source: `src/utf8.zig:12` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Empty input or predicate rejection reports mismatch at zero. UTF-8 decoding rejects malformed or truncated sequences; indexes count bytes, output is u21 for parsers.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn wrap(comptime predicate: *const fn (u21) bool) mecha.Parser(u21) {
    const Res = mecha.Result(u21);
    return .{ .parse = struct {
        fn parse(_: mem.Allocator, str: []const u8) mecha.Error!Res {
            if (str.len == 0)
                return Res.err(0);

            const cp_len = unicode.utf8ByteSequenceLength(str[0]) catch return Res.err(0);
            if (cp_len > str.len)
                return Res.err(0);

            const cp = unicode.utf8Decode(str[0..cp_len]) catch return Res.err(0);
            if (!predicate(cp))
                return Res.err(0);

            return Res.ok(cp_len, cp);
        }
    }.parse };
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
