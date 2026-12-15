// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
void main() {
  var now = new DateTime.now_local();
  string now_string = now.to_string();
  stderr.printf("%s\n", now_string);
  print("System time read: year >= 2025: %s\n", now.get_year() >= 2025 ? "true" : "false");
}
