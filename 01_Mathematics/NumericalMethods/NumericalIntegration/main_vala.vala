// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).

[CCode (has_target = false)]
delegate double MathFunction (double x);
[CCode (has_target = false)]
delegate double IntegrationMethod (MathFunction f, double x, double h);

double left_rect (MathFunction f, double x, double h) {
    return f (x);
}

double mid_rect (MathFunction f, double x, double h) {
    return f (x + h / 2);
}

double right_rect (MathFunction f, double x, double h) {
    return f (x + h);
}

double trapezium (MathFunction f, double x, double h) {
    return (f (x) + f (x + h)) / 2;
}

double simpson (MathFunction f, double x, double h) {
    return (f (x) + 4 * f (x + h / 2) + f (x + h)) / 6;
}

double cube (double x) {
    return x * x * x;
}

double reciprocal (double x) {
    return 1 / x;
}

double identity (double x) {
    return x;
}

double integrate (MathFunction f, double a, double b, int steps, IntegrationMethod meth) {
    double h = (b - a) / steps;
    double sum = 0;
    for (int i = 0; i < steps; i++) sum += meth (f, a + i * h, h);
    return h * sum;
}

struct TestCase {
    double a;
    double b;
    int steps;
    MathFunction func;
    string func_name;
}

struct Rule {
    IntegrationMethod method;
    string name;
}

void main () {
    TestCase[] test_cases = {
        { 0, 1, 100, cube, "cube" },
        { 1, 100, 1000, reciprocal, "reciprocal" },
        { 0, 5000, 5000000, identity, "identity" },
        { 0, 6000, 6000000, identity, "identity" }
    };
    Rule[] rules = {
        { left_rect, "leftRect" },
        { mid_rect, "midRect" },
        { right_rect, "rightRect" },
        { trapezium, "trapezium" },
        { simpson, "simpson" }
    };
    string[] notes = { "steps", "steps and fractions" };
    foreach (var t in test_cases) {
        foreach (var note in notes) {
            foreach (var rule in rules) {
                double result = integrate (t.func, t.a, t.b, t.steps, rule.method);
                print ("%s integrated using %s\n", t.func_name, rule.name);
                print ("  from %.1f to %.1f (%d %s) = %.7f\n", t.a, t.b, t.steps, note, result);
            }
        }
    }
}
