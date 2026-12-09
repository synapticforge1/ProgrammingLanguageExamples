import math

def main():
    p = float('inf')  # +∞
    print(math.isinf(p))  # True
    print(math.isfinite(p))  # False
    print(f"{p < 0} {p > 0}")  # False True

    n = float('-inf')  # -∞
    print(math.isinf(n))  # True
    print(math.isfinite(n))  # False
    print(f"{n < 0} {n > 0}")  # True False

if __name__ == "__main__":
    main()

