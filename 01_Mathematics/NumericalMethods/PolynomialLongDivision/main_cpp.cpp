// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The input is fixed instead of read from the keyboard, so the degrees are computed; the step-by-step output is left out.
// Two fixes: d is scaled over its whole length (the page stopped at the degree of q), and r has the length of the remainder.
#include <iostream>
#include <vector>

using namespace std;
typedef vector<double> Poly;

// does:  prints all members of vector
// input: A - reference to polynomial (vector)
//        suffix - written after a whole number: "" for the input, ".0" for the results
void Print(const Poly &A, const char *suffix) {
	cout << "[";
	for( size_t i = 0 ; i < A.size() ; i++ )
		cout << (i ? ", " : "") << A[i] << (A[i] == (long long)A[i] ? suffix : "");
	cout << "]";
}

// index of the last non-zero coefficient, -1 when there is none
int Degree(const Poly &A) {
	int i = (int)A.size() - 1;
	while( i >= 0 && A[i] == 0 ) i--;
	return i;
}

int main() {
	Poly N = { -42, 0, -12, 1 }, D = { -3, 1, 0, 0 };
	Poly d, q, r;              // vectors - N / D == q && N % D == r
	int dN, dD, dd, dq;        // degrees of vectors
	int i;                     // loop counter

	cout.precision(14);
	cout << "POLYNOMIAL LONG DIVISION\n  ";
	Print( N, "" );
	cout << " / ";
	Print( D, "" );
	cout << " =\n";

	// setting the degrees of vectors
	dN = Degree(N);
	dD = Degree(D);
	dq = dN-dD;

	if( dD < 1 || dN < 1 ) {
		cerr << "Error: degree of D and N must be positive.\n";
		return 1;
	}

	// allocation and initialization of vectors
	d.resize(dN+1);
	q.resize(dq < 0 ? 1 : dq+1);

	while( dN >= dD ) {
		// d equals D shifted right
		d.assign(d.size(), 0);

		for( i = 0 ; i <= dD ; i++ )
			d[i+dN-dD] = D[i];
		dd = dN;

		// calculating one element of q
		q[dN-dD] = N[dN]/d[dd];

		// d equals d * q[dN-dD]
		for( i = 0 ; i < dN + 1 ; i++ )
			d[i] = d[i] * q[dN-dD];

		// N equals N - d
		for( i = 0 ; i < dN + 1 ; i++ )
			N[i] = N[i] - d[i];
		dN--;
	}

	// r equals N without its zeros at the end
	r.assign(N.begin(), N.begin() + Degree(N) + 1);

	cout << " ";
	Print( q, ".0" );
	cout << " remainder ";
	Print( r, ".0" );
	cout << "\n";
}
