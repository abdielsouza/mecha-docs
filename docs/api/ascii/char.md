# ascii.char

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Matches exactly one specified character.

## Declaration

```zig
pub fn char(comptime c: u8) mecha.Parser(u8)
```

Source: `src/ascii.zig:33` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

No implicit whitespace or case folding. ASCII parsers operate on bytes (u8), not Unicode code points; wrap and not do not independently enforce ASCII range.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn char(comptime c: u8) mecha.Parser(u8) {
    return wrap(charPred(c));
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "char" {
    @setEvalBranchQuota(5000);
    inline for (0..256) |i| {
        const c: u8 = @intCast(i);
        try testWithPredicate(char(c), rangePred(c, c));
    }
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
