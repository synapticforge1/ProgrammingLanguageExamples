# Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
# Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
# Note (Julia): round() sends a half to the even neighbour: 2.5 gives 2.0, not 3.0.
function sciround(value, sigfigs)
    value == 0 && return 0.0
    sign = value < 0 ? -1 : 1
    absvalue = abs(value)
    exponent = floor(Int, log10(absvalue) + 1)
    sigfigp1 = trunc(Int, absvalue * 10.0^(sigfigs - exponent + 1)) -
               trunc(Int, absvalue * 10.0^(sigfigs - exponent)) * 10
    sigfig = trunc(Int, absvalue * 10.0^(sigfigs - exponent)) -
             trunc(Int, absvalue * 10.0^(sigfigs - exponent - 1)) * 10
    wholenumber = sigfigp1 == 5 && sigfig % 2 == 0 ?
        floor(absvalue * 10.0^(sigfigs - exponent)) :
        round(absvalue * 10.0^(sigfigs - exponent))
    return sign * wholenumber / 10.0^(sigfigs - exponent)
end

function main()
    digt = 10
    numerators = [
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
    ]
    for num in numerators
        println(sciround(num / 9.0, digt))
        if num <= 18
            println(sciround(num / 7.0, digt))
        end
    end
end

main()
