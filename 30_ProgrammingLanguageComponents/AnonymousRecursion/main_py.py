# Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def fib(n):
    def actual_fib(n):
        if n < 2:
            return n
        else:
            return actual_fib(n - 1) + actual_fib(n - 2)
    
    if n < 0:
        return None
    else:
        return actual_fib(n)

if __name__ == "__main__":
    print("Fib(-1) =", fib(-1))
    print("Fib(0) =", fib(0))
    print("Fib(1) =", fib(1))
    print("Fib(2) =", fib(2))
    print("Fib(3) =", fib(3))
    print("Fib(4) =", fib(4))
    print("Fib(5) =", fib(5))
    print("Fib(10) =", fib(10))
