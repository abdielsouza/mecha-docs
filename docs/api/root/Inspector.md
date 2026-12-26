# root.Inspector

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Callback descriptor with optional onEnter and onExit. State is returned by onEnter and passed to onExit.

## Declaration

```zig
pub fn Inspector(comptime T: type, comptime State: type) type
```

Source: `mecha.zig:507` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

If onEnter is null use void State. Callbacks cannot return errors.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn Inspector(comptime T: type, comptime State: type) type {
    return struct {
        onEnter: ?*const fn ([]const u8) State,
        onExit: ?*const fn ([]const u8, Result(T), State) void,
    };
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
