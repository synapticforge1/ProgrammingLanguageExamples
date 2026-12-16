// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function evalWithX(expr, a, b) {
    var x = a;
    var atA = eval(expr);
    x = b;
    var atB = eval(expr);
    return atB - atA;
}

console.log(evalWithX('2 ** x', 3, 5));
