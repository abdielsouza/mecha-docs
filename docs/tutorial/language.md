# Tutorial: a tiny declaration language

Goal: parse a program containing one or more declarations of the form `let name = integer;`. This deliberately small grammar produces typed declaration records, not a complete compiler.

```text
program     := whitespace declaration+ EOF
declaration := 'let' whitespace+ identifier whitespace '=' whitespace integer whitespace ';' whitespace
identifier  := [A-Za-z_] [A-Za-z0-9_]*
integer     := [+-]? [0-9]+
```

## 1. Recognize tokens

Use noncollecting repetition for whitespace and identifier tails. Require at least one whitespace byte after let, so `letter` is not a keyword match. Capture identifier text with asStr; it borrows the source. Use intToken followed by toInt to reject out-of-range literals.

## 2. Build a typed declaration

Discard punctuation and whitespace so combine retains exactly two outputs: name and integer. Map the tuple into a Declaration struct in field order. Use a collecting repetition to obtain a slice of declarations. Require eos so malformed trailing statements cannot be silently ignored.

## 3. Test the grammar

The complete source is [tests/docs.zig](/tests/docs.zig). Test empty input, valid declarations, missing semicolons, keyword boundaries and overflow. The test uses an arena to handle abandoned speculative values. Keep the source alive while names are borrowed.

## 4. Extend toward expressions and ASTs

Introduce atom, product and sum rules in separate precedence levels. Use ref for parenthesized recursion and recursiveRef for left-recursive expression rules, or parse operator tails and fold them explicitly. Normalize alternatives to a common tagged union with unionInit. For recursive ASTs use pointers or indices into an arena-backed node store; direct recursive by-value structs are not viable. Add statement variants only after testing expression precedence and associativity. These extensions are design guidance, not a claimed implemented language.
