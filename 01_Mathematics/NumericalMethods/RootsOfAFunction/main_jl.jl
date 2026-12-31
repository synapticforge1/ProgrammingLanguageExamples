# Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
# Transliterated from main_py.py (the Rosetta Code Julia solutions call the Roots package or use Newton's method, neither of which scans in steps). Task text: GFDL 1.3. See ATTRIBUTION.md.
using Printf

f(x) = x * x * x - 3 * x * x + 2 * x

function main()
    step = 0.001 # Smaller step values produce more accurate and precise results
    start = -1.0
    stop = 3.0

    sign = f(start) > 0

    x = start
    while x <= stop
        value = f(x)

        if value == 0
            # We hit a root
            @printf("Root found at %e\n", x)
        elseif (value > 0) != sign
            # We passed a root
            @printf("Root found near %e\n", x)
        end

        # Update our sign
        sign = value > 0

        x += step
    end
end

main()
