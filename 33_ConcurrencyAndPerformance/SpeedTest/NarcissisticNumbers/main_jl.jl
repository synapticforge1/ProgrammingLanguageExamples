# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
# The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
# tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
# narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
# The results go to stdout, the times to stderr.
using Printf

# Tests every number; takes the digits off with division and looks their powers up in a table.
function by_division(max_len)
    found = Int[]
    for len in 1:max_len
        power = [d^len for d in 0:9]
        for n in (len == 1 ? 0 : 10^(len - 1)):(10^len - 1)
            rest, total = n, 0
            while rest > 0
                rest, digit = divrem(rest, 10)
                total += power[digit + 1]
            end
            total == n && push!(found, n)
        end
    end
    return found
end

# Tests every number; reads the digits from its text and computes each power again.
function by_text(max_len)
    found = Int[]
    for n in 0:(10^max_len - 1)
        text = string(n)
        total = 0
        for c in text
            total += (c - '0')^length(text)
        end
        total == n && push!(found, n)
    end
    return found
end

const MAX_LENGTH = 15 # the largest count that fits in 4 bits

# The digit `d`, counted once.
one_digit(d) = 1 << (4d)

# The counts of the digits in 000 to 999.
const COUNTS_OF = [one_digit(i ÷ 100) + one_digit(i ÷ 10 % 10) + one_digit(i % 10) for i in 0:999]

function check!(found, total, counts, sums)
    total in sums || return
    seen, rest = 0, total
    for _ in 1:(MAX_LENGTH ÷ 3)
        rest, three = divrem(rest, 1000)
        seen += COUNTS_OF[three + 1]
    end
    seen == counts && push!(found, total)
    return
end

# Fills `places` more places with the digits from `digit` down to 0. `sums` are the sums with the right number of digits.
function extend!(found, digit, places, total, counts, power, sums)
    if digit == 0
        check!(found, total, counts + places, sums) # zeros add nothing to the sum
        return
    end
    for left in places:-1:0
        extend!(found, digit - 1, left, total, counts, power, sums)
        total += power[digit + 1]
        counts += one_digit(digit)
    end
end

# Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
# Unlike Python, this picks how often each digit occurs, and keeps the ten counts in one Int, 4 bits per digit. A table
# gives the counts of three digits at a time, so the check is five additions and one comparison, without a branch per digit.
function by_combinations(max_len)
    found = Int[]
    for len in 1:max_len
        sums = (len == 1 ? 0 : 10^(len - 1)):(10^len - 1)
        # The check always reads 15 digits, so count the leading zeros too.
        extend!(found, 9, len, 0, MAX_LENGTH - len, [d^len for d in 0:9], sums)
    end
    return sort!(found)
end

# Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
# next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
# too, and those digits must fit the combination. That drops nearly all of the combinations early.
# A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
const PARTS = 4
const PART_DIGITS = 15
const MAX_DIGITS = PARTS * PART_DIGITS
const PART_LIMIT = 10^PART_DIGITS
const Sum = NTuple{PARTS,Int}

# What one of each digit in a part is worth: 10^14 to 1.
const UNIT = Tuple(10^(PART_DIGITS - i) for i in 1:PART_DIGITS)

# Returns sum + times * power. A tuple cannot change, so this makes a new one, without using the heap.
function add((a, b, c, d)::Sum, power::Sum, times)
    carry, d = divrem(d + times * power[4], PART_LIMIT)
    carry, c = divrem(c + times * power[3] + carry, PART_LIMIT)
    carry, b = divrem(b + times * power[2] + carry, PART_LIMIT)
    return (a + times * power[1] + carry, b, c, d)
end

function digit_at(sum::Sum, place)
    part, i = divrem(place, PART_DIGITS)
    return @inbounds sum[part + 1] ÷ UNIT[i + 1] % 10
end

struct Fitting
    power::Vector{Sum}
    count::Vector{Int}
    seen::Matrix{Int} # a column for each digit, made once, so that the search needs no new memory
    found::Vector{String} # with zeros in front, so that sorting texts sorts numbers
end

# Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `f.seen`
# says how often each digit is among them, and `small` how many of them are `digit` or less.
function fill_places!(f::Fitting, digit, places, total, fixed, small, len)
    top = add(total, f.power[digit + 1], places)
    seen = @view f.seen[:, digit + 1]
    for d in 1:10
        seen[d] = f.seen[d, digit + 2]
    end
    first = MAX_DIGITS - len # the place of the first digit; those before it must stay 0
    while fixed < MAX_DIGITS
        d = digit_at(total, fixed)
        d == digit_at(top, fixed) || break
        if fixed < first
            d == 0 || return
        else
            d == 0 && fixed == first && len > 1 && return
            seen[d + 1] += 1
            if d > digit
                seen[d + 1] > f.count[d + 1] && return
            else
                small += 1
                small > places && return
            end
        end
        fixed += 1
    end
    if fixed == MAX_DIGITS # the limits are equal, and every digit fits
        push!(f.found, join(lpad(part, PART_DIGITS, '0') for part in total))
        return
    end
    least = seen[digit + 1]
    small -= least
    for times in least:(places - small)
        f.count[digit + 1] = times
        fill_places!(f, digit - 1, places - times, add(total, f.power[digit + 1], times), fixed, small, len)
    end
end

function by_fitting(max_len)
    zero = (0, 0, 0, 0)
    f = Fitting(fill((0, 0, 0, 1), 10), zeros(Int, 10), zeros(Int, 10, 11), String[])
    for len in 1:max_len
        for d in 0:9
            f.power[d + 1] = add(zero, f.power[d + 1], d)
        end
        fill_places!(f, 9, len, zero, 0, 0, len)
    end
    return [replace(text, r"^0+(?=.)" => "") for text in sort!(f.found)]
end

# Julia compiles `report` together with the search it is given, before the clock starts.
function report(name, search, max_len)
    start = time_ns()
    found = search(max_len)
    ms = (time_ns() - start) / 1e6
    println("$name, up to $max_len digits: $(length(found)) found")
    println(join(found, " "))
    @printf(stderr, "%s, up to %d digits: %.3f ms\n", name, max_len, ms)
end

report("Every number, by division", by_division, 6)
report("Every number, by text", by_text, 6)
report("Each combination of digits", by_combinations, 6)
report("Each combination of digits", by_combinations, 15)
report("Combinations that still fit", by_fitting, 15)
report("Combinations that still fit", by_fitting, 60)
