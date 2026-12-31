// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module matrix_exponentiation;

import std::io;

const int SIZE = 2;
alias Matrix = long[SIZE][SIZE];

fn Matrix matrix_mul(Matrix m1, Matrix m2)
{
	Matrix result;
	for (int r = 0; r < SIZE; r++)
	{
		for (int c = 0; c < SIZE; c++)
		{
			long sum = 0;
			for (int k = 0; k < SIZE; k++)
			{
				sum += m1[r][k] * m2[k][c];
			}
			result[r][c] = sum;
		}
	}
	return result;
}

fn Matrix identity()
{
	Matrix m;
	for (int i = 0; i < SIZE; i++)
	{
		m[i][i] = 1;
	}
	return m;
}

fn Matrix matrix_exp(Matrix m, int pow_val)
{
	assert(pow_val >= 0, "Only non-negative, integer powers allowed");
	Matrix accumulator = identity();
	for (int i = 0; i < pow_val; i++)
	{
		accumulator = matrix_mul(accumulator, m);
	}
	return accumulator;
}

fn void print_table(Matrix data)
{
	for (int r = 0; r < SIZE; r++)
	{
		io::printfn("%5d %5d", data[r][0], data[r][1]);
	}
}

fn int main(String[] args)
{
	Matrix m = { { 3, 2 }, { 2, 1 } };
	for (int i = 0; i < 11; i++)
	{
		io::printfn("\n%d:", i);
		print_table(matrix_exp(m, i));
	}
	return 0;
}
