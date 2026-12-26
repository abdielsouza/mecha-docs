# root.ManyNOptions

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Contains `separator: Parser(void) = noop`.

## Declaration

```zig
pub const ManyNOptions
```

Source: `mecha.zig:155` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Discard punctuation before supplying it as a separator. No trailing separator is consumed.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub const ManyNOptions = struct {
    /// A parser used to parse the content between each element `manyN` parses. The default is
    /// `noop`, so each element will be parsed one after another.
    separator: Parser(void) = noop,
};
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Repetition, separators and progress](../../practical/repetition.md).
