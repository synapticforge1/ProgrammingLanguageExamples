// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift (Process.arguments and println are gone). See ATTRIBUTION.md.
let args = CommandLine.arguments
for i in 1..<args.count {
  print("argument #\(i - 1) is \(args[i])")
}
