// Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn String seconds2string(ulong seconds)
{
    ulong[5] coeff = { 604800, 86400, 3600, 60, 1 };
    String[5] units = { "wk", "d", "hr", "min", "sec" };
    DString sb;
    sb.tinit();
    for (int i = 0; i < 5; i++)
    {
        ulong value = seconds / coeff[i];
        seconds = seconds % coeff[i];
        if (value != 0)
        {
            if (sb.len() > 0)
            {
                sb.append(", ");
            }
            sb.appendf("%d %s", value, units[i]);
        }
    }
    return sb.str_view();
}

fn void main()
{
    ulong[3] tests = { 7259, 86400, 6000000 };
    foreach (s : tests)
    {
        io::printfn("%7d sec = %s", s, seconds2string(s));
    }
}
