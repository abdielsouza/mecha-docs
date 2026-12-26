# Review and publication status

Source: supplied archive, commit 0b0d33f6337e33cc8201575f697ae8e3144fe496. The earlier Portuguese documentation was used as a topic inventory; pages were reorganized and rewritten in English against the original source. Public root declarations and ASCII/UTF-8 declarations are indexed separately. Parser and Result nested members are covered on their parent pages.

Validation: source inspection and relative Markdown link checks only. Zig is not installed in this environment; neither upstream tests nor new tests were executed. No benchmark was run. Source excerpts are upstream code, not independent compilable snippets. The new tutorial is a small declaration grammar; full expression AST and control flow are future extensions.

Before publication: run upstream and documentation tests with the matching Zig toolchain, review all examples, verify edge cases, retain MIT attribution, and label the site unofficial. Markdown is generator-neutral; no site generator or deployment was configured.

## V3 review

Eight practical chapters and five additional regression tests were added. Expected results were traced against the supplied source; Zig remains unavailable, so no tests were executed. The earlier API pages and tutorial were retained. No benchmarks or full language implementation are claimed.

## V4 review

Added a separate language example with expression and statement ASTs, calls, functions and conditional blocks. No evaluator, semantic analysis, loops or else syntax. Zig is unavailable; the new example and tests are not compiler-verified. Prior review notes describe their respective versions.

## V5 website review

VitePress configuration, navigation, local search and GitHub Pages workflow added. Node.js is available, but npm registry DNS resolution failed; dependencies could not be installed and the site build was not executed. Zig examples remain uncompiled. Earlier notes refer to earlier versions.

## V5.1 deployment review

Vercel configuration replaces the Pages workflow. Root base and clean URLs are configured on both sides. Technical chapters and examples are unchanged. JSON and archive integrity were checked. No live deployment or Zig compilation is claimed.

The npm install attempt failed with EAI_AGAIN (registry DNS); no lockfile or production build was generated.
