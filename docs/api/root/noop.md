# root.noop

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Always succeeds with void and zero bytes consumed.

## Declaration

```zig
pub const noop
```

Source: `mecha.zig:95` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Useful as the default separator. Do not repeat it without a small finite maximum.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub const noop = Parser(void){ .parse = struct {
    const Res = Result(void);
    fn parse(_: mem.Allocator, _: []const u8) Error!Res {
        return Res.ok(0, {});
    }
}.parse };
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Prefix recognition and complete inputs](../../practical/prefix-and-completion.md).

- Practical guide: [Repetition, separators and progress](../../practical/repetition.md).
