# root.oneOf

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Tries alternatives in order on the same input; returns first success. All alternatives must return compatible Result types.

## Declaration

```zig
pub fn oneOf(comptime parsers: anytype) Parser(ParserResult(@TypeOf(parsers[0])))
```

Source: `mecha.zig:468` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Nonempty tuple required. If all mismatch, returns maximum reported error index. Outer errors abort immediately. Put longer overlapping literals first; no global longest match or retry after a later sequence fails.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn oneOf(comptime parsers: anytype) Parser(ParserResult(@TypeOf(parsers[0]))) {
    inline for (parsers) |parser|
        typecheckParser(@TypeOf(parser));
    return .{ .parse = struct {
        const Res = Result(ParserResult(@TypeOf(parsers[0])));
        fn parse(allocator: mem.Allocator, str: []const u8) Error!Res {
            var err_index: usize = 0;
            inline for (parsers) |p| {
                const res = try p.parse(allocator, str);
                switch (res.value) {
                    .ok => return res,
                    .err => err_index = @max(err_index, res.index),
                }
            }
            return Res.err(err_index);
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "oneOf" {
    const fa = testing.failing_allocator;
    const p1 = comptime oneOf(.{
        ascii.range('a', 'b'),
        ascii.range('d', 'e'),
    });
    try expectOk(u8, 1, 'a', try p1.parse(fa, "a"));
    try expectOk(u8, 1, 'b', try p1.parse(fa, "b"));
    try expectOk(u8, 1, 'd', try p1.parse(fa, "d"));
    try expectOk(u8, 1, 'e', try p1.parse(fa, "e"));
    try expectOk(u8, 1, 'a', try p1.parse(fa, "aa"));
    try expectOk(u8, 1, 'b', try p1.parse(fa, "ba"));
    try expectOk(u8, 1, 'd', try p1.parse(fa, "da"));
    try expectOk(u8, 1, 'e', try p1.parse(fa, "ea"));
    try expectErr(u8, 0, try p1.parse(fa, "q"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Ordered choice and backtracking](../../practical/choice-and-backtracking.md).

- Practical guide: [Failure offsets and diagnostic policy](../../practical/diagnostics.md).

- Practical guide: [Allocation and ownership in composed grammars](../../practical/ownership.md).
