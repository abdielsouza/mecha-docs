# utf8.not

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Runs the child at the current position and consumes one character only if the child mismatches.

## Declaration

```zig
pub fn not(comptime parser: anytype) mecha.Parser(u21)
```

Source: `src/utf8.zig:90` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Not zero-width lookahead. Outer errors propagate; speculative child allocations are not reclaimed. UTF-8 decoding rejects malformed or truncated sequences; indexes count bytes, output is u21 for parsers.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn not(comptime parser: anytype) mecha.Parser(u21) {
    const Res = mecha.Result(u21);
    return .{ .parse = struct {
        fn parse(allocator: mem.Allocator, str: []const u8) mecha.Error!Res {
            if (str.len == 0)
                return Res.err(0);

            const r = try parser.parse(allocator, str);
            switch (r.value) {
                .ok => return Res.err(0),
                .err => {},
            }
            const cp_len = unicode.utf8ByteSequenceLength(str[0]) catch return Res.err(0);
            if (cp_len > str.len)
                return Res.err(0);

            const cp = unicode.utf8Decode(str[0..cp_len]) catch return Res.err(0);
            return Res.ok(cp_len, cp);
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "not" {
    const fa = testing.failing_allocator;
    const p = not(comptime range('a', 'z'));
    var i: u16 = 0;
    while (i <= math.maxInt(u7)) : (i += 1) {
        const c: u8 = @intCast(i);
        switch (c) {
            'a'...'z' => try mecha.expectErr(u21, 0, try p.parse(fa, &[_]u8{c})),
            else => try mecha.expectOk(u21, 1, c, try p.parse(fa, &[_]u8{c})),
        }
    }
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
