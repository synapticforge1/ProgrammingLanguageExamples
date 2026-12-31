# Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): e and math.e are rounded to 14 significant digits (fmt), because the last digits depend on the algorithm and the language. The "Error" and "Number of iterations" lines are dropped: they belong to this formula only, while the other languages keep their own Rosetta Code algorithms (R1), so only the value can be shared.
import math

def fmt(x):
	return repr(float(f"{x:.14g}"))

#Implementation of Brother's formula
if __name__ == "__main__":
	e0 = 0
	e = 2
	n = 0
	fact = 1
	while(e-e0 > 1e-15):
		e0 = e
		n += 1
		fact *= 2*n*(2*n+1)
		e += (2.*n+2)/fact

	print("Computed e = "+fmt(e))
	print("Real e = "+fmt(math.e))
