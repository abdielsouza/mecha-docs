# root.ManyOptions

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Controls minimum (0), maximum (maxInt usize), collection (true), and separator (noop).

## Declaration

```zig
pub const ManyOptions
```

Source: `mecha.zig:210` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Set min <= max. With collect=false the result is a borrowed byte slice, not a slice of element values.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub const ManyOptions = struct {
    /// The min number of elements `many` should parse for parsing to be considered successful.
    min: usize = 0,

    /// The maximum number of elements `many` will parse. `many` will stop parsing after reaching
    /// this number of elements even if more elements could be parsed.
    max: usize = math.maxInt(usize),

    /// Have `many` collect the results of all elements in an allocated slice. Setting this to
    /// false, and `many` will instead just return the parsed string as the result without any
    /// allocation.
    collect: bool = true,

    /// A parser used to parse the content between each element `many` parses. The default is
    /// `noop`, so each element will be parsed one after another.
    separator: Parser(void) = noop,
};
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Repetition, separators and progress](../../practical/repetition.md).
