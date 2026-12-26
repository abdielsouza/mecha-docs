# ascii.wrap

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Builds a parser from a compile-time predicate.

## Declaration

```zig
pub fn wrap(comptime predicate: *const fn (u8) bool) mecha.Parser(u8)
```

Source: `src/ascii.zig:12` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Empty input or predicate rejection reports mismatch at zero. ASCII parsers operate on bytes (u8), not Unicode code points; wrap and not do not independently enforce ASCII range.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn wrap(comptime predicate: *const fn (u8) bool) mecha.Parser(u8) {
    const Res = mecha.Result(u8);
    return .{ .parse = struct {
        fn parse(_: mem.Allocator, str: []const u8) mecha.Error!Res {
            if (str.len == 0 or !predicate(str[0]))
                return Res.err(0);

            return Res.ok(1, str[0]);
        }
    }.parse };
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
