// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;

var rx = new Regex(@"\s+");
var sb = new StringBuilder();
double grandTotal = 0.0;
int readings = 0;
string date = "";
int run = 0;
int maxRun = -1;
string finishLine = "";


foreach (var raw in File.ReadLines("rsc/readings.txt"))
{
    var line = raw.Trim();
    if (line.Length == 0) continue;
    var fields = rx.Split(line);
    date = fields[0];
    if (fields.Length == 49)
    {
        int accept = 0;
        double total = 0.0;
        for (int i = 1; i < fields.Length; i += 2)
        {
            if (int.Parse(fields[i + 1]) >= 1)
            {
                accept++;
                total += double.Parse(fields[i], CultureInfo.InvariantCulture);
                if (run > maxRun)
                {
                    maxRun = run;
                    finishLine = date;
                }
                run = 0;
            }
            else
            {
                run++;
            }
        }
        grandTotal += total;
        readings += accept;
        double avg = accept > 0 ? total / accept : 0.0;
        sb.Append($"Line:  {date}  Reject: {24 - accept,2}  Accept: {accept,2}  Line_tot: {Fixed3(total),7}  Line_avg: {Fixed3(avg),7}\n");
    }
    else
    {
        sb.Append($"Line:  {date} does not have 49 fields and has been ignored\n");
    }
}

if (run > maxRun)
{
    maxRun = run;
    finishLine = date;
}

double average = readings > 0 ? grandTotal / readings : 0.0;
sb.Append("\nFile     = readings.txt\n");
sb.Append($"Total    = {Fixed3(grandTotal),7}\n");
sb.Append($"Readings = {readings}\n");
sb.Append($"Average  = {Fixed3(average),-7}\n");
sb.Append($"\nMaximum run of {maxRun} consecutive false readings\n");
sb.Append($"ends at line starting with date: {finishLine}\n");
Console.Out.Write(sb.ToString());

// Exact rounding of the double's value to 3 decimals, ties to even.
static string Fixed3(double x)
{
    long bits = BitConverter.DoubleToInt64Bits(x);
    int ex = (int)((bits >> 52) & 0x7FF);
    long mant = bits & 0xFFFFFFFFFFFFFL;
    if (ex != 0) mant |= 1L << 52;
    int e = (ex == 0 ? 1 : ex) - 1075;
    var n = new System.Numerics.BigInteger(mant) * 1000;
    System.Numerics.BigInteger q;
    if (e >= 0) q = n << e;
    else
    {
        q = n >> -e;
        var r = n - (q << -e);
        var half = System.Numerics.BigInteger.One << (-e - 1);
        if (r > half || (r == half && !q.IsEven)) q += 1;
    }
    return $"{q / 1000}.{(int)(q % 1000):D3}";
}
