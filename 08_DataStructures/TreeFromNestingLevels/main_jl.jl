# Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Python's pprint (width 9) is reproduced by pformat().
function makenested(list)
    nesting = 0
    str = isempty(list) ? "[]" : ""
    for n in list
        if n > nesting
            str *=  "["^(n - nesting)
            nesting = n
        elseif n < nesting
            str *= "]"^(nesting - n) * ", "
            nesting = n
        end
        str *= "$n, "
    end
    str *= "]"^nesting
    # Warning (security): eval runs any code in its text. Here it holds only numbers and brackets; never give it text from outside.
    return eval(Meta.parse(str))
end

# The one-line text of a nested list, as Python prints it.
repr_nest(x::Integer) = string(x)
repr_nest(x::AbstractVector) = "[" * join((repr_nest(e) for e in x), ", ") * "]"

# pprint's _format with width 9
function pformat(x, indent, allow)
    r = repr_nest(x)
    if !(x isa AbstractVector) || isempty(x) || length(r) <= 9 - indent - allow
        return r
    end
    n = length(x)
    parts = [pformat(e, indent + 1, i == n ? allow + 1 : 1) for (i, e) in enumerate(x)]
    return "[" * join(parts, ",\n" * " "^(indent + 1)) * "]"
end

for test in [[], [1, 2, 4], [3, 1, 3, 1], [1, 2, 3, 1], [3, 2, 1, 3], [3, 3, 3, 1, 1, 3, 3, 3]]
    nest = makenested(test)
    println(repr_nest(test), " NESTS TO: ", repr_nest(nest))
    println(" OR ", replace(pformat(nest, 0, 0), "\n" => "\n    "), "\n")
end
