// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

String[14] suffixes = { "", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol" };

// digits < 0: not given
fn String suffize(String input, int digits, int base)
{
    int exponent_distance = base == 2 ? 10 : 3;
    char[128] buf;
    usz n = 0;
    foreach (c : input)
    {
        if (c != ',' && c != ' ')
        {
            buf[n] = c;
            n++;
        }
    }
    String num = (String)buf[:n];
    String sign = "";
    if (num[0] == '+' || num[0] == '-')
    {
        sign = num[:1];
        num = num[1..];
    }
    double value = math::abs(num.to_double()!!);

    int suffix_index = 0;
    if (base == 10 && value >= 1e100)
    {
        suffix_index = 13;
        value /= 1e100;
    }
    else if (value > 1)
    {
        double magnitude = math::floor(math::ln(value) / math::ln((double)base));
        suffix_index = (int)math::floor(magnitude / (double)exponent_distance);
        if (suffix_index > 12)
        {
            suffix_index = 12;
        }
        value /= math::pow((double)base, (double)(exponent_distance * suffix_index));
    }

    String num_str;
    if (digits >= 0)
    {
        num_str = string::tformat("%.*f", digits, value);
    }
    else
    {
        num_str = string::tformat("%.3f", value);
        usz e = num_str.len;
        while (e > 0 && num_str[e - 1] == '0')
        {
            e--;
        }
        while (e > 0 && num_str[e - 1] == '.')
        {
            e--;
        }
        num_str = num_str[:e];
    }
    return string::tformat("%s%s%s%s", sign, num_str, suffixes[suffix_index], base == 2 ? "i" : "");
}

struct Test
{
    String num;
    int digits; // -1: not given
    int base;   // 0: not given
}

fn void main()
{
    Test[10] tests = {
        { "87,654,321", -1, 0 },
        { "-998,877,665,544,332,211,000", 3, 0 },
        { "+112,233", 0, 0 },
        { "16,777,216", 1, 0 },
        { "456,789,100,000,000", 2, 0 },
        { "456,789,100,000,000", 2, 10 },
        { "456,789,100,000,000", 5, 2 },
        { "456,789,100,000.000e+00", 0, 10 },
        { "+16777216", -1, 2 },
        { "1.2e101", -1, 0 },
    };
    foreach (t : tests)
    {
        String label = t.num;
        if (t.digits >= 0 || t.base != 0)
        {
            label = t.digits >= 0 ? string::tformat("%s %d", label, t.digits) : string::tformat("%s None", label);
        }
        if (t.base != 0)
        {
            label = string::tformat("%s %d", label, t.base);
        }
        io::printfn("%s : %s", label, suffize(t.num, t.digits, t.base == 0 ? 10 : t.base));
    }
}
