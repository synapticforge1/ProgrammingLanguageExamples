# Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
# whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
# The results go to stdout, the times to stderr.
# Julia's own BigInt is a number of GMP, a library for large whole numbers. Its `+` and `*` make a new number each time; the functions
# of Base.GMP.MPZ whose names end in ! change one in place.
using Base.GMP: MPZ
using Printf

const BILLION = UInt64(1_000_000_000)

# The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
# all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit of
# pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
function one_digit_at_a_time(n)
    passes = n + 10
    places = passes * 10 ÷ 3 + 10
    first = Int32(2)
    rest = fill(Int32(2), places - 1)  # the places after the first
    digits = zeros(Int32, passes)
    for done in 1:passes
        carry = Int32(0)
        @inbounds for i in Int32(places - 1):Int32(-1):Int32(1)
            number = rest[i] * Int32(10) + carry
            whole, rest[i] = divrem(number, Int32(2) * i + Int32(1))
            carry = whole * i
        end
        digit, first = divrem(first * Int32(10) + carry, Int32(10))
        # A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if digit == 10
            digit = 0
            last = done - 1
            while digits[last] == 9
                digits[last] = 0
                last -= 1
            end
            digits[last] += 1
        end
        digits[done] = digit
    end
    return join(@view digits[1:n])
end

# The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
# leave out the last 30 places of the one before. The last group is a spare one.
function nine_digits_at_a_time(n)
    passes = (n + 7) ÷ 9 + 1
    rest = fill(UInt32(2), passes * 30 + 9)
    groups = zeros(UInt64, passes)
    for done in 1:passes
        carry = UInt64(0)
        @inbounds for i in UInt64((passes - done + 1) * 30 + 9):-1:UInt64(1)
            number = rest[i] * BILLION + carry
            whole = number ÷ (2i + 1)
            rest[i] = (number - whole * (2i + 1)) % UInt32
            carry = whole * i
        end
        if done == 1
            carry += 2BILLION  # the first group is 3141592653
        elseif carry >= BILLION
            carry -= BILLION
            last = done - 1
            while groups[last] == BILLION - 1
                groups[last] = 0
                last -= 1
            end
            groups[last] += 1
        end
        groups[done] = carry
    end
    return join(lpad(group, 9, '0') for group in groups)[1:n]
end

const Number = Ref{BigInt}
add_product!(x, a, b) = @ccall "libgmp".__gmpz_addmul(x::Number, a::Number, b::Number)::Cvoid
subtract_product!(x, a, b) = @ccall "libgmp".__gmpz_submul(x::Number, a::Number, b::Number)::Cvoid

# mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
set!(x, value::Int64) = @ccall "libgmp".__gmpz_import(x::Number, 1::Csize_t, (-1)::Cint, 8::Csize_t, 0::Cint, 0::Csize_t,
    value::Ref{Int64})::Cvoid

# Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
# have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
function add_terms(a, b)
    if b - a <= 32
        p, q, t, factor = BigInt(1), BigInt(1), BigInt(0), BigInt(0)
        for k in a:b - 1
            if k > 0
                set!(factor, (6k - 5) * (2k - 1) * (6k - 1))
                MPZ.mul!(p, factor)
                for value in (k * k * k, 10939058860032000)
                    set!(factor, value)
                    MPZ.mul!(q, factor)
                    MPZ.mul!(t, factor)
                end
            end
            set!(factor, 545140134k + 13591409)
            isodd(k) ? subtract_product!(t, p, factor) : add_product!(t, p, factor)
        end
        return p, q, t
    end
    middle = (a + b) ÷ 2
    p, q, t = add_terms(a, middle)
    p2, q2, t2 = add_terms(middle, b)
    MPZ.mul!(t, q2)
    add_product!(t, p, t2)
    MPZ.mul!(p, p2)
    MPZ.mul!(q, q2)
    return p, q, t
end

# Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
function all_at_once(n)
    _, q, t = add_terms(0, n ÷ 14 + 2)
    root = isqrt(10005 * big(10)^(2n + 10))  # has 6 digits more than needed
    return string(426880 * root * q ÷ (1_000_000 * t))
end

function report(name, n, pi_digits)
    start = time_ns()
    digits = pi_digits(n)
    ms = (time_ns() - start) / 1e6
    total = sum(digit - '0' for digit in digits)
    println("$name, $n digits: ends in $(digits[end - 9:end]), sum of the digits = $total")
    @printf(stderr, "%s, %d digits: %.3f ms\n", name, n, ms)
end

report("One digit at a time", 1000, one_digit_at_a_time)
report("Nine digits at a time", 1000, nine_digits_at_a_time)
report("All at once", 1000, all_at_once)
report("All at once", 10000, all_at_once)
