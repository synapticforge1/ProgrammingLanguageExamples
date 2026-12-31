// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0.
// A float or int base uses math::pow; a Decimal base returns a fault on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
module zero_power;
import std::io;
import std::math;

faultdef INVALID_OPERATION;

fn String? decimal_pow(double base_value, int exponent)
{
	if (base_value == 0.0 && exponent == 0) return INVALID_OPERATION~;
	return "0";
}


fn void main()
{
	String[6] label = { "0", "0.0", "0", "0", "-0.0", "-0.0" };
	bool[6] is_decimal = { false, false, true, false, false, true };
	double neg_zero = -1.0 * 0.0;
	double[6] value = { 0.0, 0.0, 0.0, 0.0, neg_zero, neg_zero };
	for (int i = 0; i < 6; i++)
	{
		for (int j = 0; j < 6; j++)
		{
			String ans;
			if (is_decimal[i])
			{
				String? r = decimal_pow(value[i], (int)value[j]);
				if (catch r) { ans = "<Exception raised>"; }
				else { ans = r; }
			}
			else
			{
				ans = string::tformat("%.1f", math::pow(value[i], value[j]));
			}
			io::printfn("%5s ** %-5s =   %s", label[i], label[j], ans);
		}
	}
}
