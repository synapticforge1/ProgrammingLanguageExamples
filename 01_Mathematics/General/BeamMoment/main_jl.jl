# Original example from this collection (not a Rosetta Code task): Beam moment
# Existing Julia version from this collection (written before the 18-language conversion).
# Changed (D93): prints four beams with 6 decimals; it printed the first one in the language's default format.
# The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
using Printf

function mom(w, l)
    return w * l * l / 8.0
end

function main()
    for (w, l) in [(100.0, 10.0), (20.0, 6.0), (12.5, 4.0), (1.5, 0.5)]
        @printf("w = %f, l = %f: moment = %f\n", w, l, mom(w, l))
    end
end

main()
