# root.intToken

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Recognizes optional sign and at least one digit using ascii.digit and noncollecting repetition.

## Declaration

```zig
pub fn intToken(comptime options: IntOptions) Parser([]const u8)
```

Source: `mecha.zig:980` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Returns borrowed input; max_digits counts leading zeros too, excludes sign. No range validation or token boundary check.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn intToken(comptime options: IntOptions) Parser([]const u8) {
    debug.assert(options.max_digits != 0);
    const sign_parser = comptime if (options.parse_sign)
        oneOf(.{ ascii.char('-').discard(), ascii.char('+').discard(), noop })
    else
        noop;
    return comptime combine(.{
        sign_parser,
        ascii.digit(options.base).many(.{
            .collect = false,
            .min = 1,
            .max = options.max_digits,
        }),
    }).asStr();
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "intToken" {
    const fa = testing.failing_allocator;
    const p1 = intToken(.{});
    try expectOk([]const u8, 1, "0", try p1.parse(fa, "0"));
    try expectOk([]const u8, 1, "1", try p1.parse(fa, "1"));
    try expectOk([]const u8, 1, "1", try p1.parse(fa, "1a"));
    try expectOk([]const u8, 3, "255", try p1.parse(fa, "255"));
    try expectOk([]const u8, 4, "2555", try p1.parse(fa, "2555"));
    try expectOk([]const u8, 3, "256", try p1.parse(fa, "256"));
    try expectOk([]const u8, 4, "+255", try p1.parse(fa, "+255"));
    try expectOk([]const u8, 4, "-255", try p1.parse(fa, "-255"));

    const p2 = intToken(.{ .base = 16 });
    try expectOk([]const u8, 1, "0", try p2.parse(fa, "0"));
    try expectOk([]const u8, 1, "1", try p2.parse(fa, "1"));
    try expectOk([]const u8, 2, "1a", try p2.parse(fa, "1a"));
    try expectOk([]const u8, 1, "1", try p2.parse(fa, "1g"));
    try expectOk([]const u8, 2, "ff", try p2.parse(fa, "ff"));
    try expectOk([]const u8, 2, "FF", try p2.parse(fa, "FF"));
    try expectOk([]const u8, 4, "00FF", try p2.parse(fa, "00FF"));
    try expectOk([]const u8, 3, "100", try p2.parse(fa, "100"));
    try expectOk([]const u8, 1, "f", try p2.parse(fa, "fg"));
    try expectErr([]const u8, 0, try p2.parse(fa, "gf"));
    try expectOk([]const u8, 3, "+ff", try p2.parse(fa, "+ff"));
    try expectOk([]const u8, 3, "-ff", try p2.parse(fa, "-ff"));

    const p3 = intToken(.{ .base = 16, .max_digits = 2 });
    try expectOk([]const u8, 2, "FF", try p3.parse(fa, "FF"));
    try expectOk([]const u8, 2, "00", try p3.parse(fa, "00FF"));

    const p4 = intToken(.{});
    try expectOk([]const u8, 4, "+255", try p4.parse(fa, "+255"));
    try expectOk([]const u8, 4, "-255", try p4.parse(fa, "-255"));

    const p5 = intToken(.{ .parse_sign = false });
    try expectOk([]const u8, 3, "255", try p5.parse(fa, "255"));
    try expectErr([]const u8, 0, try p5.parse(fa, "+255"));
    try expectErr([]const u8, 0, try p5.parse(fa, "-255"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Numeric tokens and range checking](../../practical/numeric-tokens.md).
