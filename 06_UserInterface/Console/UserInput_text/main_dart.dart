// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import 'dart:io' show stdout, stdin;

main() {
	stdout.write('Enter a Number: ');
	var number_input_string = stdin.readLineSync();
	int number_input;

	try {
		number_input = int.parse(number_input_string!.trim());
	} on FormatException {
		stdout.writeln('Error: Please enter a valid integer for the number.');
		return;
	}

	stdout.write('Enter a String: ');
	final string_input = stdin.readLineSync() ?? '';

	stdout.write('\n--- Results ---\nYour input:\n $number_input $string_input\n');
}
