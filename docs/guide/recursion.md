# Recursion and performance

Use ref for recursion that consumes input before recurring, such as nested parentheses. Use recursiveRef for left-recursive rules such as `expr := expr '+' atom | atom`. The wrapper seeds a memo entry at the input pointer, then grows it while the reported index strictly increases. It uses a thread-local hash map and clears the table when the first entry unwinds. Call the wrapper, not its raw inner grammar. Avoid zero-width recursive base cases and unrelated reentrant calls.

For left associativity use a nonrecursive right operand at the same precedence level. An ambiguous rule `expr := expr '+' expr | atom` is described by upstream as right-associative. Use separate rules for precedence.

## Cost model

A literal compares up to its prefix length. A sequence sums child work; alternatives can repeat work on the same input. Repetition performs one child call per attempt plus separators. Recursion can grow stack depth; memoized growth can re-evaluate a rule repeatedly. These are qualitative source-derived costs, not measured benchmarks or universal complexity guarantees.

Benchmark representative successful and malformed inputs separately, record Zig version and optimization mode, compare collect=true and false, and measure allocations as well as time. Bound input size and nesting for untrusted input. No benchmark results are claimed here.
