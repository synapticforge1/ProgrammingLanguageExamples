// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.algorithm : min;
import std.algorithm.mutation : stripRight;
import std.array : replace;
import std.conv : to;
import std.format : format;
import std.math : abs, floor, log, pow;
import std.stdio : writeln;
import std.string : strip;

immutable string[] suffixes = ["", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol"];

string suffize(string input, int digits = -1, int base = 10) // digits < 0: not given
{
    int exponentDistance = base == 2 ? 10 : 3;
    string num = input.strip().replace(",", "");
    string sign = "";
    if (num[0] == '+' || num[0] == '-')
    {
        sign = num[0 .. 1];
        num = num[1 .. $];
    }
    double value = abs(num.to!double);

    int suffixIndex = 0;
    if (base == 10 && value >= 1e100)
    {
        suffixIndex = 13;
        value /= 1e100;
    }
    else if (value > 1)
    {
        double magnitude = floor(log(value) / log(cast(double) base));
        suffixIndex = min(cast(int) floor(magnitude / exponentDistance), 12);
        value /= pow(cast(double) base, exponentDistance * suffixIndex);
    }

    string numStr;
    if (digits >= 0)
    {
        numStr = format("%.*f", digits, value);
    }
    else
    {
        numStr = format("%.3f", value).stripRight('0').stripRight('.');
    }
    return sign ~ numStr ~ suffixes[suffixIndex] ~ (base == 2 ? "i" : "");
}

struct Test
{
    string num;
    int digits; // -1: not given
    int base;   // 0: not given
}

void main()
{
    Test[] tests = [
        Test("87,654,321", -1, 0),
        Test("-998,877,665,544,332,211,000", 3, 0),
        Test("+112,233", 0, 0),
        Test("16,777,216", 1, 0),
        Test("456,789,100,000,000", 2, 0),
        Test("456,789,100,000,000", 2, 10),
        Test("456,789,100,000,000", 5, 2),
        Test("456,789,100,000.000e+00", 0, 10),
        Test("+16777216", -1, 2),
        Test("1.2e101", -1, 0),
    ];
    foreach (t; tests)
    {
        string label = t.num;
        if (t.digits >= 0 || t.base != 0)
            label ~= " " ~ (t.digits >= 0 ? t.digits.to!string : "None");
        if (t.base != 0)
            label ~= " " ~ t.base.to!string;
        writeln(label, " : ", suffize(t.num, t.digits, t.base == 0 ? 10 : t.base));
    }
}
