// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public static void main(){
	var file = FileStream.open("rsc/input.txt", "r");

	string line = file.read_line();
	while (line != null){
		stdout.printf("%s\n", line.strip());
		line = file.read_line();
	}
}
