using Printf; function ack(m, n)
    if m == 0 return n + 1
    elseif n == 0 return ack(m - 1, 1)
    else return ack(m - 1, ack(m, n - 1)); end; end
function main() 
    for m in 0:4
        for n in 0:(4 - m)
            @printf("A(%i, %i) = %i\n", m, n, ack(m, n)); end; end; end; main()