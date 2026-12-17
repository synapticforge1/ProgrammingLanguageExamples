# Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
# Transliterated from main_rs.rs (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no pragmas; its directives are attributes (@category, @example, @search-terms) that annotate a command, and
# `const`, `source` and `use` that are resolved at parse time. They are shown here.
@category math
@search-terms double twice
@example "double four" { double 4 } --result 8
def double [x: int] { $x * 2 }

const greeting = "const is evaluated at parse time"

print $greeting
print $"double 21 = (double 21)"
let info = (scope commands | where name == "double" | first)
print $"@category: ($info.category)"
print $"@search-terms: ($info.search_terms)"
print $"@example count: ($info.examples | length)"
