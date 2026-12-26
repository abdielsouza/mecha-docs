# root.Result

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

A tagged success/failure value plus a byte index relative to the input slice. `ok(index, value)` and `err(index)` construct the two variants.

## Declaration

```zig
pub fn Result(comptime T: type) type
```

Source: `mecha.zig:40` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Switch on `value` before accessing its payload. An error index is not necessarily the furthest examined byte; wrappers may reset it.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn Result(comptime T: type) type {
    return struct {
        /// An index into the input string pointing to the end of what was parsed.
        index: usize,

        /// The value parsed. Can either be `ok`, meaning parsing was successful, or `err` meaning
        /// the string could not be parsed.
        value: union(enum) {
            ok: T,
            err,
        },

        pub fn ok(index: usize, value: T) @This() {
            return .{ .index = index, .value = .{ .ok = value } };
        }

        pub fn err(index: usize) @This() {
            return .{ .index = index, .value = .err };
        }
    };
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Failure offsets and diagnostic policy](../../practical/diagnostics.md).
