# root.combine

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Runs children in order on successive suffixes. Void outputs are omitted; zero retained values gives void, one gives that value, multiple gives a tuple.

## Declaration

```zig
pub fn combine(comptime parsers: anytype) Parser(Combine(parsers))
```

Source: `mecha.zig:392` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Failure adds child index to bytes consumed earlier. Does not clean up previously produced values. Use discard for punctuation and eos for complete parsing.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn combine(comptime parsers: anytype) Parser(Combine(parsers)) {
    const types = parsersTypes(parsers);
    const Value = Combine(parsers);
    const Res = Result(Value);
    return .{ .parse = struct {
        fn parse(allocator: mem.Allocator, str: []const u8) Error!Res {
            var value: Value = undefined;
            var index: usize = 0;
            comptime var j = 0;
            inline for (parsers) |parser| {
                const res = try parser.parse(allocator, str[index..]);
                index += res.index;

                const v = switch (res.value) {
                    .ok => |v| v,
                    .err => return Res.err(index),
                };

                if (@TypeOf(v) != void) {
                    if (types.len == 1) {
                        value = v;
                    } else {
                        value[j] = v;
                    }
                    j += 1;
                }
            }
            return Res.ok(index, value);
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "combine" {
    const fa = testing.failing_allocator;

    const p1 = comptime combine(.{
        ascii.range('a', 'b').opt(),
        ascii.range('d', 'e').opt(),
    });
    const P1 = @TypeOf(p1).T;
    try expectOk(P1, 2, .{ .@"0" = 'a', .@"1" = 'd' }, try p1.parse(fa, "ad"));
    try expectOk(P1, 1, .{ .@"0" = 'a', .@"1" = null }, try p1.parse(fa, "aa"));
    try expectOk(P1, 1, .{ .@"0" = null, .@"1" = 'd' }, try p1.parse(fa, "da"));
    try expectOk(P1, 0, .{ .@"0" = null, .@"1" = null }, try p1.parse(fa, "qa"));

    const p2 = comptime combine(.{
        ascii.range('a', 'b').opt(),
        ascii.char('d'),
    });
    const P2 = @TypeOf(p2).T;
    try expectOk(P2, 2, .{ .@"0" = 'a', .@"1" = 'd' }, try p2.parse(fa, "ad"));
    try expectOk(P2, 2, .{ .@"0" = 'a', .@"1" = 'd' }, try p2.parse(fa, "ada"));
    try expectOk(P2, 1, .{ .@"0" = null, .@"1" = 'd' }, try p2.parse(fa, "da"));
    try expectErr(P2, 0, try p2.parse(fa, "qa"));

    const p3 = comptime combine(.{ascii.char(' ').discard()});
    const P3 = @TypeOf(p3).T;
    try expectOk(P3, 1, {}, try p3.parse(fa, " "));

    const p4 = comptime combine(.{
        int(usize, .{}),
        ascii.char(' ').discard(),
    }).asStr();
    try expectOk([]const u8, 3, "10 ", try p4.parse(fa, "10 "));

    const p5 = comptime combine(.{
        int(usize, .{}),
        ascii.char(' ').discard(),
    }).manyN(2, .{}).asStr();
    try expectOk([]const u8, 6, "10 10 ", try p5.parse(fa, "10 10 "));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Ordered choice and backtracking](../../practical/choice-and-backtracking.md).

- Practical guide: [Semantic values and source spans](../../practical/values-and-spans.md).

- Practical guide: [Failure offsets and diagnostic policy](../../practical/diagnostics.md).
