# Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
# uses ^ (as the RC code); a Decimal base throws on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
using Printf

function decimal_pow(base, exponent)
    base == 0 && exponent == 0 && error("InvalidOperation")
    return "0"
end

label = ["0", "0.0", "0", "0", "-0.0", "-0.0"]
decimal = [false, false, true, false, false, true]
value = [0.0, 0.0, 0.0, 0.0, -0.0, -0.0]
for i in 1:6, j in 1:6
    ans = try
        decimal[i] ? decimal_pow(value[i], trunc(Int, value[j])) : @sprintf("%.1f", value[i] ^ value[j])
    catch
        "<Exception raised>"
    end
    @printf("%5s ** %-5s =   %s\n", label[i], label[j], ans)
end
