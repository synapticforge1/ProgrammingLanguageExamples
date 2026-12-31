# Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import math

class NthRoot:
    @staticmethod
    def nth_root(precision: int):
        """Returns a curried function to calculate the nth root."""
        def get_n(n: float):
            def get_x(x: float) -> float:
                a = x / n
                threshold = 1 / (10 ** precision)
                
                while True:
                    # Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
                    b = (1 / n) * ((n - 1) * a + x / math.pow(a, n - 1))
                    
                    if abs(a - b) < threshold:
                        break
                    a = b
                return b
            return get_x
        return get_n

    @staticmethod
    def print_nth_root_table(header: str, inputs: list):
        print(header)
        print("-" * 50)

        for precision, n, x in inputs:
            root_desc = f"{NthRoot.root_name(n)} of {x} at precision {precision}"
            
            # Execute the curried function: nth_root(p)(n)(x)
            result = NthRoot.nth_root(precision)(n)(x)
            
            # Format output with dynamic precision padding
            print(f"{root_desc:<40} -> {result:.{precision}f}")

    @staticmethod
    def root_name(n: int) -> str:
        names = {1: "identity", 2: "square root", 3: "cube root"}
        return names.get(n, f"{n}th root")

def main():
    inputs = [
        (10, 5, 34),
        (20, 10, 42),
        (30, 2, 5),
    ]
    NthRoot.print_nth_root_table("Nth Root:", inputs)

if __name__ == "__main__":
    main()