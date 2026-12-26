# root.enumeration

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Scans enum field names and selects the longest matching prefix.

## Declaration

```zig
pub fn enumeration(comptime Enum: type) Parser(Enum)
```

Source: `mecha.zig:1134` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Case-sensitive; no boundary check. Unlike oneOf, order does not determine longest match.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn enumeration(comptime Enum: type) Parser(Enum) {
    const Res = Result(Enum);
    return .{ .parse = struct {
        fn parse(_: mem.Allocator, str: []const u8) Error!Res {
            var res: Res = Res.err(0);
            inline for (@typeInfo(Enum).@"enum".field_names) |field_name| next: {
                if (!std.mem.startsWith(u8, str, field_name))
                    break :next;

                if (res.index < field_name.len)
                    res = Res.ok(field_name.len, @field(Enum, field_name));
            }

            return res;
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "enumeration" {
    const fa = testing.failing_allocator;
    const E1 = enum { a, b, aa };
    const p1 = enumeration(E1);
    try expectOk(E1, 1, .a, try p1.parse(fa, "a"));
    try expectOk(E1, 2, .aa, try p1.parse(fa, "aa"));
    try expectOk(E1, 1, .b, try p1.parse(fa, "b"));
    try expectOk(E1, 1, .a, try p1.parse(fa, "ab"));
    try expectOk(E1, 1, .b, try p1.parse(fa, "bb"));
    try expectErr(E1, 0, try p1.parse(fa, "256"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Ordered choice and backtracking](../../practical/choice-and-backtracking.md).
