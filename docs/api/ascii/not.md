# ascii.not

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Runs the child at the current position and consumes one character only if the child mismatches.

## Declaration

```zig
pub fn not(comptime parser: anytype) mecha.Parser(u8)
```

Source: `src/ascii.zig:64` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Not zero-width lookahead. Outer errors propagate; speculative child allocations are not reclaimed. ASCII parsers operate on bytes (u8), not Unicode code points; wrap and not do not independently enforce ASCII range.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn not(comptime parser: anytype) mecha.Parser(u8) {
    const Res = mecha.Result(u8);
    return .{ .parse = struct {
        fn parse(allocator: mem.Allocator, str: []const u8) mecha.Error!Res {
            if (str.len == 0)
                return Res.err(0);

            const r = try parser.parse(allocator, str);
            switch (r.value) {
                .err => return Res.ok(1, str[0]),
                .ok => {},
            }
            return Res.err(0);
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "not" {
    try testWithPredicate(not(alphabetic), struct {
        fn pred(c: u8) bool {
            return !std.ascii.isAlphabetic(c);
        }
    }.pred);
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
