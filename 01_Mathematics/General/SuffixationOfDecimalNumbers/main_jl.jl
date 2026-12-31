# Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format. See ATTRIBUTION.md.
using Printf

const suf = Dict{BigInt, String}(BigInt(1) => "", BigInt(10)^100 => "googol",
    BigInt(10)^3 => "K", BigInt(10)^6 => "M", BigInt(10)^9 => "G", BigInt(10)^12 => "T",
    BigInt(10)^15 => "P", BigInt(10)^18 => "E", BigInt(10)^21 => "Z", BigInt(10)^24 => "Y",
    BigInt(10)^27 => "X", BigInt(10)^30 => "W", BigInt(10)^33 => "V", BigInt(10)^36 => "U")
const binsuf = Dict{BigInt, String}(BigInt(1) => "", BigInt(10)^100 => "googol",
    BigInt(2)^10 => "Ki", BigInt(2)^20 => "Mi", BigInt(2)^30 => "Gi", BigInt(2)^40 => "Ti",
    BigInt(2)^50 => "Pi", BigInt(2)^60 => "Ei", BigInt(2)^70 => "Zi", BigInt(2)^80 => "Yi",
    BigInt(2)^90 => "Xi", BigInt(2)^100 => "Wi", BigInt(2)^110 => "Vi", BigInt(2)^120 => "Ui")
const googol = BigInt(10)^100

function choosedivisor(n, base10=true)
    if n > 10 * googol
        return googol
    end
    s = base10 ? sort(collect(keys(suf))) : sort(collect(keys(binsuf)))
    (i = findfirst(x -> x > 0.001 * n, s)) == nothing ? s[end] : s[i]
end

pretty(x) = (floor(x) == x) ? string(BigInt(x)) : replace(@sprintf("%f", x), r"0+$" => "")

# rounddigits -1 (no digits given) rounds to three decimals, as main_py does
function suffize(val::String, rounddigits=-1, suffixbase=10)
    sign = ""
    if val[1] == '-' || val[1] == '+'     # the sign is kept, as main_py does
        sign = string(val[1])
        val = val[2:end]
    end
    val = replace(val, r"," => "")
    nval = (b = tryparse(BigInt, val)) == nothing ? parse(BigFloat, val) : b
    b = choosedivisor(nval, suffixbase != 2)
    mantissa = nval / b
    mantissa = round(mantissa, digits=rounddigits >= 0 ? rounddigits : 3)
    sign * pretty(mantissa) * (suffixbase == 10 ? suf[b] : binsuf[b])
end

# each test: (number, digits or nothing, base or nothing)
testnumbers = [
   ("87,654,321", nothing, nothing),
   ("-998,877,665,544,332,211,000", 3, nothing),
   ("+112,233", 0, nothing),
   ("16,777,216", 1, nothing),
   ("456,789,100,000,000", 2, nothing),
   ("456,789,100,000,000", 2, 10),
   ("456,789,100,000,000", 5, 2),
   ("456,789,100,000.000e+00", 0, 10),
   ("+16777216", nothing, 2),
   ("1.2e101", nothing, nothing)]

for (num, digits, base) in testnumbers
    label = num
    if digits !== nothing || base !== nothing
        label *= " " * (digits === nothing ? "None" : string(digits))
    end
    base !== nothing && (label *= " " * string(base))
    println(label, " : ", suffize(num, digits === nothing ? -1 : digits, base === nothing ? 10 : base))
end
