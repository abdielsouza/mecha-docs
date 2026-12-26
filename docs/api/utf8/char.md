# utf8.char

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Matches exactly one specified character.

## Declaration

```zig
pub fn char(comptime c: u21) mecha.Parser(u21)
```

Source: `src/utf8.zig:33` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

No implicit whitespace or case folding. UTF-8 decoding rejects malformed or truncated sequences; indexes count bytes, output is u21 for parsers.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn char(comptime c: u21) mecha.Parser(u21) {
    return wrap(struct {
        fn pred(cp: u21) bool {
            return c == cp;
        }
    }.pred);
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "char" {
    const fa = testing.failing_allocator;

    const p1 = char('a');
    try mecha.expectOk(u21, 1, 'a', try p1.parse(fa, "a"));
    try mecha.expectOk(u21, 1, 'a', try p1.parse(fa, "aa"));
    try mecha.expectOk(u21, 1, 'a', try p1.parse(fa, "aa"));
    try mecha.expectErr(u21, 0, try p1.parse(fa, "ba"));
    try mecha.expectErr(u21, 0, try p1.parse(fa, ""));

    const p2 = char(0x100);
    try mecha.expectOk(u21, 2, 'Ā', try p2.parse(fa, "Āā"));
    try mecha.expectErr(u21, 0, try p2.parse(fa, ""));
    try mecha.expectErr(u21, 0, try p2.parse(fa, "\xc0"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
