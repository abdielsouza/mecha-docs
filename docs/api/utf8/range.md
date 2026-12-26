# utf8.range

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Matches one character in an inclusive range.

## Declaration

```zig
pub fn range(comptime start: u21, comptime end: u21) mecha.Parser(u21)
```

Source: `src/utf8.zig:59` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Use ordered bounds. UTF-8 decoding rejects malformed or truncated sequences; indexes count bytes, output is u21 for parsers.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn range(comptime start: u21, comptime end: u21) mecha.Parser(u21) {
    return wrap(struct {
        fn pred(cp: u21) bool {
            return switch (cp) {
                start...end => true,
                else => false,
            };
        }
    }.pred);
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "range" {
    const fa = testing.failing_allocator;

    const p1 = range('a', 'z');
    try mecha.expectOk(u21, 1, 'a', try p1.parse(fa, "a"));
    try mecha.expectOk(u21, 1, 'c', try p1.parse(fa, "c"));
    try mecha.expectOk(u21, 1, 'a', try p1.parse(fa, "aa"));
    try mecha.expectOk(u21, 1, 'c', try p1.parse(fa, "ca"));
    try mecha.expectOk(u21, 1, 'z', try p1.parse(fa, "za"));
    try mecha.expectErr(u21, 0, try p1.parse(fa, "1"));
    try mecha.expectErr(u21, 0, try p1.parse(fa, ""));

    const p2 = range(0x100, 0x100);
    try mecha.expectOk(u21, 2, 0x100, try p2.parse(fa, "Āā"));
    try mecha.expectErr(u21, 0, try p2.parse(fa, "aa"));
    try mecha.expectErr(u21, 0, try p2.parse(fa, "\xc0"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
