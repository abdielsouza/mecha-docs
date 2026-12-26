# Composition recipes

All snippets assume `const m = @import("mecha");` and are compile-time parser declarations.

## Whitespace and identifiers

```zig
const ws = m.ascii.whitespace.many(.{ .collect = false }).discard();
const start = m.oneOf(.{ m.ascii.alphabetic, m.ascii.char('_') });
const tail = m.oneOf(.{ m.ascii.alphanumeric, m.ascii.char('_') });
const ident = m.combine(.{ start, tail.many(.{ .collect = false }) }).asStr();
```

The first character cannot be a digit. The tail may be empty. The outer asStr captures the original input and resets failure index to zero. This is ASCII-only, not a Unicode identifier specification.

## Strict integer token

```zig
const number = m.intToken(.{}).convert(m.toInt(i32, 10));
const complete = m.combine(.{ number, m.eos });
```

Overflow is rejected by conversion rather than silently accepting the longest representable prefix. A delimiter or eos is still necessary to reject trailing junk.

## Comma-separated values

```zig
const list = number.many(.{ .min = 1, .separator = m.ascii.char(',').discard() });
```

`1,2,` succeeds on `1,2` with index 3; the trailing comma is not committed. Append eos to reject it. Free the successful collected slice or use an arena. For a fixed number of fields use manyN.

## Ordered alternatives

```zig
const op = m.oneOf(.{ m.string("=="), m.string("=") });
```

Place longer overlapping prefixes first. This is not a longest-match engine. To match a keyword rather than a prefix, define a boundary parser or tokenize a full identifier then compare it.
