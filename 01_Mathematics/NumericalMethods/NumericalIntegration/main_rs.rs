---
[dependencies]
---
// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): results print 7 decimals instead of 6: the exact cube/midRect value is 0.2499875, a tie at 6 decimals, so its last digit depended on rounding noise.
// Changed: the output follows main_py.py (D5): two lines per result, and all five rules before their "and fractions" lines.
struct IntegrationMethods;

type MathFunction = fn(f64) -> f64;
type IntegrationMethod = fn(MathFunction, f64, f64) -> f64;

impl IntegrationMethods {
    fn left_rect(f: MathFunction, x: f64, _h: f64) -> f64 {
        f(x)
    }

    fn mid_rect(f: MathFunction, x: f64, h: f64) -> f64 {
        f(x + h / 2.0)
    }

    fn right_rect(f: MathFunction, x: f64, h: f64) -> f64 {
        f(x + h)
    }

    fn trapezium(f: MathFunction, x: f64, h: f64) -> f64 {
        (f(x) + f(x + h)) / 2.0
    }

    fn simpson(f: MathFunction, x: f64, h: f64) -> f64 {
        (f(x) + 4.0 * f(x + h / 2.0) + f(x + h)) / 6.0
    }

    fn cube(x: f64) -> f64 {
        x.powi(3)
    }

    fn reciprocal(x: f64) -> f64 {
        1.0 / x
    }

    fn identity(x: f64) -> f64 {
        x
    }

    fn integrate(f: MathFunction, a: f64, b: f64, steps: usize, meth: IntegrationMethod) -> f64 {
        let h = (b - a) / steps as f64;
        let sum: f64 = (0..steps).map(|i| meth(f, a + i as f64 * h, h)).sum();
        h * sum
    }
}

struct TestCase {
    a: f64,
    b: f64,
    steps: usize,
    func: MathFunction,
    func_name: &'static str,
}

struct MethodWithName {
    method: IntegrationMethod,
    name: &'static str,
}

fn main() {
    let test_cases = vec![
        // Change "." to "::" here
        TestCase {
            a: 0.0,
            b: 1.0,
            steps: 100,
            func: IntegrationMethods::cube,
            func_name: "cube",
        },
        TestCase {
            a: 1.0,
            b: 100.0,
            steps: 1000,
            func: IntegrationMethods::reciprocal,
            func_name: "reciprocal",
        },
    ];

    let extra_test_cases = vec![
        // And here
        TestCase {
            a: 0.0,
            b: 5000.0,
            steps: 5_000_000,
            func: IntegrationMethods::identity,
            func_name: "identity",
        },
        TestCase {
            a: 0.0,
            b: 6000.0,
            steps: 6_000_000,
            func: IntegrationMethods::identity,
            func_name: "identity",
        },
    ];

    let rules = vec![
        MethodWithName {
            method: IntegrationMethods::left_rect,
            name: "leftRect",
        },
        MethodWithName {
            method: IntegrationMethods::mid_rect,
            name: "midRect",
        },
        MethodWithName {
            method: IntegrationMethods::right_rect,
            name: "rightRect",
        },
        MethodWithName {
            method: IntegrationMethods::trapezium,
            name: "trapezium",
        },
        MethodWithName {
            method: IntegrationMethods::simpson,
            name: "simpson",
        },
    ];

    // Combine both sets of test cases
    for test_case in test_cases.iter().chain(extra_test_cases.iter()) {
        // Note: Rust doesn't have a built-in Fraction type in the standard library.
        // You would typically use the 'num-rational' crate for this.
        for note in ["steps", "steps and fractions"] {
            for rule in &rules {
                let result = IntegrationMethods::integrate(
                    test_case.func,
                    test_case.a,
                    test_case.b,
                    test_case.steps,
                    rule.method,
                );

                println!(
                    "{} integrated using {}\n  from {:.1} to {:.1} ({} {}) = {:.7}",
                    test_case.func_name, rule.name, test_case.a, test_case.b, test_case.steps, note, result
                );
            }
        }
    }
}
