// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
#include <iostream>
#include <functional>

template <typename F>
struct RecursiveFunc {
	std::function<F(RecursiveFunc)> o;
};

template <typename A, typename B>
std::function<B(A)> Y (std::function<std::function<B(A)>(std::function<B(A)>)> f) {
	RecursiveFunc<std::function<B(A)>> r = {
		std::function<std::function<B(A)>(RecursiveFunc<std::function<B(A)>>)>([f](RecursiveFunc<std::function<B(A)>> w) {
			return f(std::function<B(A)>([w](A x) {
				return w.o(w)(x);
			}));
		})
	};
	return r.o(r);
}

typedef std::function<int(int)> Func;
typedef std::function<Func(Func)> FuncFunc;
FuncFunc almost_fac = [](Func f) {
	return Func([f](int n) {
		if (n <= 1) return 1;
		return n * f(n - 1);
	});
};

FuncFunc almost_fib = [](Func f) {
	return Func([f](int n) {
	 	if (n <= 2) return 1;
		return  f(n - 1) + f(n - 2);
	});
};

int main() {
	auto fib = Y(almost_fib);
	auto fac = Y(almost_fac);
	std::cout << "Factorial(1..10)   : ";
	for (int i = 1; i <= 10; i++) std::cout << (i > 1 ? "  " : "") << fac(i);
	std::cout << "\nFibonacci(1..10)   : ";
	for (int i = 1; i <= 10; i++) std::cout << (i > 1 ? "  " : "") << fib(i);
	std::cout << std::endl;
	return 0;
}
