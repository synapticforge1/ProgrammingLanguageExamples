// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function check() {
  try {
    if (isNaN(answer)) throw '$answer is not a number';
    if (answer != 42)  throw '$answer is not 42';
    console.log('Assertion passed: the value is 42');
  }
  catch(err) {
    console.log(err);
    answer = 42;
  }
}

let answer = 42;
check();
