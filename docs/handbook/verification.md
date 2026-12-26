# Verification and next steps

The complete example is [language.zig](/examples/language.zig). Copy it into the upstream example directory and add it to the test file list in build.zig, as described in [installation](../guide/install.md). Run `zig build test` with the toolchain matching the pinned source. The new tests are proposals reviewed against source, not executed results.

| Test family | Cases to add |
|---|---|
| Lexical | reserved words, whitespace, overflow, non-ASCII names |
| Expressions | empty input, unmatched parentheses, unary chains, precedence |
| Lists | zero arguments, one argument, trailing comma, missing comma |
| Statements | nested blocks, missing semicolon, malformed function |
| Resources | allocation failures, long inputs, deep nesting |

After compilation, add structural assertions for each AST variant. Use an arena backed by the testing allocator so cleanup is observable. Test allocation failure separately from syntax rejection. Do not publish performance numbers until measured with a stated compiler, target and input corpus.

Next extensions: source spans, semantic name resolution, type checking, richer diagnostics, comments and strings. These are design tasks, not implemented features.

[Handbook index](index.md) · [Complete example](/examples/language.zig)
