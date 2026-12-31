// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
import std::io;

alias MathFunction = fn double(double x);
alias IntegrationMethod = fn double(MathFunction f, double x, double h);

fn double left_rect(MathFunction f, double x, double h) => f(x);
fn double mid_rect(MathFunction f, double x, double h) => f(x + h / 2);
fn double right_rect(MathFunction f, double x, double h) => f(x + h);
fn double trapezium(MathFunction f, double x, double h) => (f(x) + f(x + h)) / 2;
fn double simpson(MathFunction f, double x, double h) => (f(x) + 4 * f(x + h / 2) + f(x + h)) / 6;

fn double cube(double x) => x * x * x;
fn double reciprocal(double x) => 1 / x;
fn double identity(double x) => x;

fn double integrate(MathFunction f, double a, double b, int steps, IntegrationMethod meth)
{
    double h = (b - a) / steps;
    double sum = 0;
    for (int i = 0; i < steps; i++) sum += meth(f, a + i * h, h);
    return h * sum;
}

struct TestCase
{
    double a;
    double b;
    int steps;
    MathFunction func;
    String func_name;
}

struct Rule
{
    IntegrationMethod method;
    String name;
}

fn void main()
{
    TestCase[*] test_cases = {
        { 0, 1, 100, &cube, "cube" },
        { 1, 100, 1000, &reciprocal, "reciprocal" },
        { 0, 5000, 5_000_000, &identity, "identity" },
        { 0, 6000, 6_000_000, &identity, "identity" },
    };
    Rule[*] rules = {
        { &left_rect, "leftRect" },
        { &mid_rect, "midRect" },
        { &right_rect, "rightRect" },
        { &trapezium, "trapezium" },
        { &simpson, "simpson" },
    };
    String[*] notes = { "steps", "steps and fractions" };
    foreach (t : test_cases)
    {
        foreach (note : notes)
        {
            foreach (rule : rules)
            {
                double result = integrate(t.func, t.a, t.b, t.steps, rule.method);
                io::printfn("%s integrated using %s", t.func_name, rule.name);
                io::printfn("  from %.1f to %.1f (%d %s) = %.7f", t.a, t.b, t.steps, note, result);
            }
        }
    }
}
