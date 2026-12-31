// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): results print 7 decimals instead of 6: the exact cube/midRect value is 0.2499875, a tie at 6 decimals, so its last digit depended on rounding noise.
type MathFunction = (x: number) => number;

interface IntegrationMethod {
    (f: MathFunction, x: number, h: number): number;
}

class IntegrationMethods {
    static leftRect(f: MathFunction, x: number, h: number): number {
        return f(x);
    }

    static midRect(f: MathFunction, x: number, h: number): number {
        return f(x + h / 2);
    }

    static rightRect(f: MathFunction, x: number, h: number): number {
        return f(x + h);
    }

    static trapezium(f: MathFunction, x: number, h: number): number {
        return (f(x) + f(x + h)) / 2.0;
    }

    static simpson(f: MathFunction, x: number, h: number): number {
        return (f(x) + 4 * f(x + h / 2) + f(x + h)) / 6.0;
    }

    static cube(x: number): number {
        return Math.pow(x, 3);
    }

    static reciprocal(x: number): number {
        return 1 / x;
    }

    static identity(x: number): number {
        return x;
    }

    static integrate(f: MathFunction, a: number, b: number, steps: number, meth: IntegrationMethod): number {
        const h = (b - a) / steps;
        return h * Array.from({ length: steps }, (_, i) => i)
            .reduce((sum, i) => sum + meth(f, a + i * h, h), 0);
    }
}

interface TestCase {
    a: number;
    b: number;
    steps: number;
    func: MathFunction;
    funcName: string;
}

interface IntegrationMethodWithName {
    method: IntegrationMethod;
    name: string;
}

(function main() {
    const testCases: TestCase[] = [
        { a: 0.0, b: 1.0, steps: 100, func: IntegrationMethods.cube, funcName: "cube" },
        { a: 1.0, b: 100.0, steps: 1000, func: IntegrationMethods.reciprocal, funcName: "reciprocal" }
    ];

    const rules: IntegrationMethodWithName[] = [
        { method: IntegrationMethods.leftRect, name: "leftRect" },
        { method: IntegrationMethods.midRect, name: "midRect" },
        { method: IntegrationMethods.rightRect, name: "rightRect" },
        { method: IntegrationMethods.trapezium, name: "trapezium" },
        { method: IntegrationMethods.simpson, name: "simpson" }
    ];

    for (const testCase of testCases) {
        for (const rule of rules) {
            console.log(`${testCase.funcName} integrated using ${rule.name}
  from ${testCase.a.toFixed(1)} to ${testCase.b.toFixed(1)} (${testCase.steps} steps) = ${IntegrationMethods.integrate(testCase.func, testCase.a, testCase.b, testCase.steps, rule.method).toFixed(7)}`);
        }

        // Note: Fraction implementation is omitted. You'd need to implement or use a fraction library here.
        for (const rule of rules) {
            console.log(`${testCase.funcName} integrated using ${rule.name}
  from ${testCase.a.toFixed(1)} to ${testCase.b.toFixed(1)} (${testCase.steps} steps and fractions) = ${IntegrationMethods.integrate(testCase.func, testCase.a, testCase.b, testCase.steps, rule.method).toFixed(7)}`);
        }
    }

    // Extra tests (compute intensive)
    const extraTestCases: TestCase[] = [
        { a: 0.0, b: 5000.0, steps: 5000000, func: IntegrationMethods.identity, funcName: "identity" },
        { a: 0.0, b: 6000.0, steps: 6000000, func: IntegrationMethods.identity, funcName: "identity" }
    ];

    for (const testCase of extraTestCases) {
        for (const rule of rules) {
            console.log(`${testCase.funcName} integrated using ${rule.name}
  from ${testCase.a.toFixed(1)} to ${testCase.b.toFixed(1)} (${testCase.steps} steps) = ${IntegrationMethods.integrate(testCase.func, testCase.a, testCase.b, testCase.steps, rule.method).toFixed(7)}`);
        }

        // Note: Fraction implementation is omitted. You'd need to implement or use a fraction library here.
        for (const rule of rules) {
            console.log(`${testCase.funcName} integrated using ${rule.name}
  from ${testCase.a.toFixed(1)} to ${testCase.b.toFixed(1)} (${testCase.steps} steps and fractions) = ${IntegrationMethods.integrate(testCase.func, testCase.a, testCase.b, testCase.steps, rule.method).toFixed(7)}`);
        }
    }
})();