# Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function ack(m,n)
    if m == 0
        return n + 1
    elseif n == 0
        return ack(m-1,1)
    else
        return ack(m-1,ack(m,n-1))
    end
end

for m in 0:4
    for n in 0:4-m
        println("A($m, $n) = ", ack(m, n))
    end
end
