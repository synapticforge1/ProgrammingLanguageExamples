from typing import Callable, TypeVar

T = TypeVar('T')
R = TypeVar('R')

class RecursiveFunc:
    def __init__(self, p: Callable[['RecursiveFunc'], Callable[[T], R]]):
        self.p = p

def y(f: Callable[[Callable[[T], R]], Callable[[T], R]]) -> Callable[[T], R]:
    rec = RecursiveFunc(lambda r: f(lambda x: r.p(r)(x)))
    return rec.p(rec)

def fac(f: Callable[[int], int]) -> Callable[[int], int]:
    return lambda x: 1 if x <= 1 else x * f(x - 1)

def fib(f: Callable[[int], int]) -> Callable[[int], int]:
    return lambda x: 1 if x <= 2 else f(x - 1) + f(x - 2)

if __name__ == "__main__":
    print("Factorial(1..10)   : ", end="")
    print(*[y(fac)(i) for i in range(1, 11)], sep="  ")
    print("Fibonacci(1..10)   : ", end="")
    print(*[y(fib)(i) for i in range(1, 11)], sep="  ")