# root.expectResult

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Checks result tag, payload and index using Zig testing helpers.

## Declaration

```zig
pub fn expectResult(comptime T: type, expected: Result(T), actual: Result(T)) !void
```

Source: `mecha.zig:1318` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Byte slices use string equality; other values use deep equality. Does not release allocations.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn expectResult(comptime T: type, expected: Result(T), actual: Result(T)) !void {
    switch (expected.value) {
        .ok => |expected_value| switch (actual.value) {
            .ok => |actual_value| switch (T) {
                []const u8 => try testing.expectEqualStrings(expected_value, actual_value),
                else => try testing.expectEqualDeep(expected_value, actual_value),
            },
            .err => try std.testing.expect(false),
        },
        .err => switch (actual.value) {
            .ok => try std.testing.expect(false),
            .err => {},
        },
    }
    try testing.expectEqual(expected.index, actual.index);
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
