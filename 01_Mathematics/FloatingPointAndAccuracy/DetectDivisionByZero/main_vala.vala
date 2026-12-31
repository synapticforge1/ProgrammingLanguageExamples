// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Transliterated from main_cs.cs (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// An integer division by zero kills the process in Vala, so the quotient is tested instead (as main_v.v does).
string div_check (double x, double y) {
    double q = x / y;
    if (q != q || q == double.INFINITY || q == -double.INFINITY) {
        return "Attempt to divide by zero";
    }
    string s = q.to_string ();
    return s.contains (".") ? s : s + ".0";
}

void main () {
    print ("%s\n", div_check (0, 40));
    print ("%s\n", div_check (40, 0));
}
