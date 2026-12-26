# root.IntOptions

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

parse_sign defaults true, base 10, max_digits maxInt usize.

## Declaration

```zig
pub const IntOptions
```

Source: `mecha.zig:970` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Use bases 2–36 as a conservative supported range; max_digits must be nonzero. No automatic radix prefix handling.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub const IntOptions = struct {
    /// Parse `+/-` prefix of the int as well
    parse_sign: bool = true,
    base: u8 = 10,
    max_digits: usize = math.maxInt(usize),
};
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Numeric tokens and range checking](../../practical/numeric-tokens.md).
