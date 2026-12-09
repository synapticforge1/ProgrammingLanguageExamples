from decimal import Decimal
import math

def zero_power_zero():
    zeroes = [
        0, 0.0, Decimal('0'), 0,
        -0.0, Decimal('-0.0')
    ]

    for i in zeroes:
        for j in zeroes:
            try:
                if isinstance(i, (int, float)):
                    result = math.pow(float(i), float(j))
                    ans = f"{result:.1f}"
                elif isinstance(i, Decimal):
                    result = i ** int(j)
                    ans = f"{result}"
                else:
                    ans = "<Unsupported type>"
            except Exception:
                ans = "<Exception raised>"
            
            print(f"{i:>5} ** {j:<5} {'=':<3} {ans}")

if __name__ == "__main__":
    zero_power_zero()

