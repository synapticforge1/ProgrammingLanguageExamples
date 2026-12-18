// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

let path = "rsc/input.txt"
do
{
	let string = try String(contentsOfFile: path, encoding: String.Encoding.utf8)
	print(string) // print contents of file
}
catch
{
	print("error occured: \(error)")
}
