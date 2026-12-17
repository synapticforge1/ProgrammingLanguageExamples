# Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using Printf

@enum Trit False Maybe True
const trits = (False, True, Maybe)

Base.:!(a::Trit) = a == False ? True : a == Maybe ? Maybe : False
∧(a::Trit, b::Trit) = a == b == True ? True : (a, b) ∋ False ? False : Maybe
∨(a::Trit, b::Trit) = a == b == False ? False : (a, b) ∋ True ? True : Maybe
⊃(a::Trit, b::Trit) = a == False || b == True ? True : (a, b) ∋ Maybe ? Maybe : False
≡(a::Trit, b::Trit) = (a, b) ∋ Maybe ? Maybe : a == b ? True : False
# exclusive-or: the negation of equivalence
Base.xor(a::Trit, b::Trit) = !(a ≡ b)

# names as the other languages print them: operands padded to five columns
res(t::Trit) = uppercase(string(t))
pad(t::Trit) = t == True ? "TRUE " : res(t)

println("\nTrit logical inverse, '~'")
for t in trits
    println(@sprintf("  ~%s = %s", pad(t), res(!t)))
end
println("\nTrit logical and, '&'")
for a in trits, b in trits
    println(@sprintf("  %s & %s = %s", pad(a), pad(b), res(a ∧ b)))
end
println("\nTrit logical or, '|'")
for a in trits, b in trits
    println(@sprintf("  %s | %s = %s", pad(a), pad(b), res(a ∨ b)))
end
println("\nTrit logical exclusive-or, '^'")
for a in trits, b in trits
    println(@sprintf("  %s ^ %s = %s", pad(a), pad(b), res(xor(a, b))))
end
