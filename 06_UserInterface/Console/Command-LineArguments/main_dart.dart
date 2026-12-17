// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
main(List<String> args) {
    for (var i = 0; i < args.length; i++)
        print('argument #$i is ${args[i]}');
}
