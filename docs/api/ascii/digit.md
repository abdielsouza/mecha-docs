# ascii.digit

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Matches one digit in the chosen base, including upper/lowercase letters for bases above ten.

## Declaration

```zig
pub fn digit(comptime base: u8) mecha.Parser(u8)
```

Source: `src/ascii.zig:91` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Returns the character, not its numeric value. Use bases 2–36; source asserts nonzero only. ASCII parsers operate on bytes (u8), not Unicode code points; wrap and not do not independently enforce ASCII range.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn digit(comptime base: u8) mecha.Parser(u8) {
    debug.assert(base != 0);
    if (base <= 10)
        return range('0', '0' + (base - 1));
    return comptime mecha.oneOf(.{
        range('0', '9'),
        range('a', 'a' + (base - 11)),
        range('A', 'A' + (base - 11)),
    });
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "digit" {
    try testWithPredicate(digit(2), struct {
        fn pred(c: u8) bool {
            return switch (c) {
                '0'...'1' => true,
                else => false,
            };
        }
    }.pred);
    try testWithPredicate(digit(10), struct {
        fn pred(c: u8) bool {
            return switch (c) {
                '0'...'9' => true,
                else => false,
            };
        }
    }.pred);
    try testWithPredicate(digit(16), struct {
        fn pred(c: u8) bool {
            return switch (c) {
                '0'...'9', 'a'...'f', 'A'...'F' => true,
                else => false,
            };
        }
    }.pred);
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
