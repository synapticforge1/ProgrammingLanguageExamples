# Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (zero-based positions, both loops). See ATTRIBUTION.md.
s = [1, 2, 2, 3, 4, 4, 5]

# 'prev' is local to each iteration, so it is reset (here to -1) every time: no output.
for i in eachindex(s)
    local prev = -1
    curr = s[i]
    i > 1 && curr == prev && println(i - 1)
    prev = curr
end

prev = -1

for i in eachindex(s)
    global prev
    curr = s[i]
    i > 1 && curr == prev && println(i - 1)
    prev = curr
end
