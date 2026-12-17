# Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def main [...argv] {
	$argv | enumerate | each {|a| print $"argument #($a.index) is ($a.item)" } | ignore
}
