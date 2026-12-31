// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Transliterated from main_cs.cs (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift traps on x / y with y == 0; dividedReportingOverflow(by:) reports it instead.
func divCheck(_ x: Int, _ y: Int) -> String {
    if x.dividedReportingOverflow(by: y).overflow {
        return "Attempt to divide by zero"
    }
    let s = String(Double(x) / Double(y))
    return s
}

print(divCheck(0, 40))
print(divCheck(40, 0))
