// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
// uses Math.Pow; a Decimal base throws on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
using System;
using System.Globalization;
using System.Text;

static string DecimalPow(double b, int e)
{
    if (b == 0.0 && e == 0) throw new InvalidOperationException("InvalidOperation");
    return "0";
}

string[] label = { "0", "0.0", "0", "0", "-0.0", "-0.0" };
bool[] isDecimal = { false, false, true, false, false, true };
double[] value = { 0.0, 0.0, 0.0, 0.0, -0.0, -0.0 };
var sb = new StringBuilder();
for (int i = 0; i < 6; i++)
{
    for (int j = 0; j < 6; j++)
    {
        string ans;
        try
        {
            ans = isDecimal[i] ? DecimalPow(value[i], (int)value[j])
                               : Math.Pow(value[i], value[j]).ToString("F1", CultureInfo.InvariantCulture);
        }
        catch (InvalidOperationException)
        {
            ans = "<Exception raised>";
        }
        sb.Append(label[i].PadLeft(5)).Append(" ** ").Append(label[j].PadRight(5)).Append(" =   ").Append(ans).Append('\n');
    }
}
Console.Out.Write(sb.ToString());
