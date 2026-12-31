# Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): results print 7 decimals instead of 6: the exact cube/midRect value is 0.2499875, a tie at 6 decimals, so its last digit depended on rounding noise.
from typing import Callable, List

# Define type aliases
MathFunction = Callable[[float], float]
IntegrationMethod = Callable[[MathFunction, float, float], float]

def left_rect(f: MathFunction, x: float, h: float) -> float:
    return f(x)

def mid_rect(f: MathFunction, x: float, h: float) -> float:
    return f(x + h / 2)

def right_rect(f: MathFunction, x: float, h: float) -> float:
    return f(x + h)

def trapezium(f: MathFunction, x: float, h: float) -> float:
    return (f(x) + f(x + h)) / 2.0

def simpson(f: MathFunction, x: float, h: float) -> float:
    return (f(x) + 4 * f(x + h / 2) + f(x + h)) / 6.0

def cube(x: float) -> float:
    return x ** 3

def reciprocal(x: float) -> float:
    return 1 / x

def identity(x: float) -> float:
    return x

def integrate(f: MathFunction, a: float, b: float, steps: int, meth: IntegrationMethod) -> float:
    h = (b - a) / steps
    # Note (Python 3.12+): sum() adds floats with a compensated loop, so its last digits differ from a plain loop; the 7 printed decimals do not.
    return h * sum(meth(f, a + i * h, h) for i in range(steps))

class TestCase:
    def __init__(self, a: float, b: float, steps: int, func: MathFunction, func_name: str):
        self.a = a
        self.b = b
        self.steps = steps
        self.func = func
        self.func_name = func_name

class IntegrationMethodWithName:
    def __init__(self, method: IntegrationMethod, name: str):
        self.method = method
        self.name = name

if __name__=="__main__":
    test_cases = [
        TestCase(0.0, 1.0, 100, cube, "cube"),
        TestCase(1.0, 100.0, 1000, reciprocal, "reciprocal")
    ]

    rules = [
        IntegrationMethodWithName(left_rect, "leftRect"),
        IntegrationMethodWithName(mid_rect, "midRect"),
        IntegrationMethodWithName(right_rect, "rightRect"),
        IntegrationMethodWithName(trapezium, "trapezium"),
        IntegrationMethodWithName(simpson, "simpson")
    ]

    for test_case in test_cases:
        for rule in rules:
            result = integrate(test_case.func, test_case.a, test_case.b, test_case.steps, rule.method)
            print(f"{test_case.func_name} integrated using {rule.name}")
            print(f"  from {test_case.a:.1f} to {test_case.b:.1f} ({test_case.steps} steps) = {result:.7f}")

        # Note: Fraction implementation is omitted. You'd need to implement or use a fraction library here.
        for rule in rules:
            result = integrate(test_case.func, test_case.a, test_case.b, test_case.steps, rule.method)
            print(f"{test_case.func_name} integrated using {rule.name}")
            print(f"  from {test_case.a:.1f} to {test_case.b:.1f} ({test_case.steps} steps and fractions) = {result:.7f}")

    # Extra tests (compute intensive)
    extra_test_cases = [
        TestCase(0.0, 5000.0, 5000000, identity, "identity"),
        TestCase(0.0, 6000.0, 6000000, identity, "identity")
    ]

    for test_case in extra_test_cases:
        for rule in rules:
            result = integrate(test_case.func, test_case.a, test_case.b, test_case.steps, rule.method)
            print(f"{test_case.func_name} integrated using {rule.name}")
            print(f"  from {test_case.a:.1f} to {test_case.b:.1f} ({test_case.steps} steps) = {result:.7f}")

        # Note: Fraction implementation is omitted. You'd need to implement or use a fraction library here.
        for rule in rules:
            result = integrate(test_case.func, test_case.a, test_case.b, test_case.steps, rule.method)
            print(f"{test_case.func_name} integrated using {rule.name}")
            print(f"  from {test_case.a:.1f} to {test_case.b:.1f} ({test_case.steps} steps and fractions) = {result:.7f}")