# Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
# Transliterated from main_py.py (Rosetta Code's Julia solution is a macro that takes Julia syntax and collects variables from a Set in no fixed order, so it cannot print the shared table). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Like Python's eval, Julia parses and evaluates the text with Meta.parse and eval; Julia's xor is the operator ⊻, so ^ is replaced by ⊻ (the examples use parentheses, since ⊻ and | share one precedence level in Julia).
while true
    print("\nBoolean expression: ")
    bexp = eof(stdin) ? "" : strip(readline())
    isempty(bexp) && break
    names = String[]
    for m in eachmatch(r"[A-Za-z_]\w*", bexp)
        m.match in names || push!(names, m.match)
    end
    println("\n", join(names, " "), " : ", bexp)
    f = eval(Meta.parse("(" * join(names, ", ") * ") -> " * replace(bexp, "^" => "⊻")))
    for mask in 0:(2^length(names) - 1)
        values = [(mask >> (length(names) - i)) & 1 for i in 1:length(names)]
        println(join(values, " "), " : ", Base.invokelatest(f, values...))
    end
end
println("\nThank you")
