# Memory and ownership

| Operation | Result storage | Responsibility |
|---|---|---|
| string | configured literal | no free |
| rest, asStr, intToken | input slice | keep input alive |
| many collect=false | input slice | keep input alive |
| many collect=true | allocated slice | free with same allocator |
| manyN | fixed array | clean up allocating elements |
| map / convert | callback dependent | define ownership explicitly |
| recursiveRef | temporary memo table | internal table freed; payloads not recursively freed |

The parser descriptor does not carry a destructor. A failed sequence can abandon earlier allocated values. Alternatives retry input, not allocator state. `discard`, `asStr` and `mapConst` do not destroy the replaced payload. `many` frees its temporary list but not allocations reachable through elements.

Use an arena per parse when building ASTs or speculative values. Keep it alive as long as the result is used. An arena reduces cleanup complexity but does not prevent high peak memory use. For a simple collecting parser, free the returned slice explicitly after success. For noncollecting token recognition, use `.collect = false` and avoid allocating child parsers.

```zig
var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
defer arena.deinit();
const r = try parser.parse(arena.allocator(), input);
```

This fragment assumes std, parser and input are defined. Never free borrowed input slices as if they were owned results.
