# Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Difference (D73): Mojo 1.2 cannot store or return closures and a nested def cannot call itself, so there are no
# lambdas to pass around. The functionals fac and fib are structs, and the fixed point Y(f) is the struct Fixed[F]
# whose __call__ hands itself to f: no function names itself, recursion comes only from that self-application.
# The task is typed Int -> Int (Mojo has no unconstrained dynamic typing).


trait IntFn:
    def __call__(self, x: Int) -> Int:
        ...


trait Functional(Copyable, Deinitable):
    def apply[R: IntFn](self, rec: R, x: Int) -> Int:
        ...


struct Fixed[F: Functional](Copyable, IntFn):
    var f: Self.F

    def __init__(out self, f: Self.F):
        self.f = f.copy()

    def __call__(self, x: Int) -> Int:
        return self.f.apply(self.copy(), x)


def y[F: Functional](f: F) -> Fixed[F]:
    return Fixed[F](f)


struct Fac(Functional):
    def __init__(out self):
        pass

    def apply[R: IntFn](self, rec: R, x: Int) -> Int:
        if x <= 1:
            return 1
        return x * rec(x - 1)


struct Fib(Functional):
    def __init__(out self):
        pass

    def apply[R: IntFn](self, rec: R, x: Int) -> Int:
        if x <= 2:
            return 1
        return rec(x - 1) + rec(x - 2)


def main():
    var facs: List[Int] = []
    var fibs: List[Int] = []
    var yfac = y(Fac())
    var yfib = y(Fib())
    for i in range(1, 11):
        facs.append(yfac(i))
        fibs.append(yfib(i))
    print("Factorial(1..10)   : ", "  ".join(facs), sep="")
    print("Fibonacci(1..10)   : ", "  ".join(fibs), sep="")
