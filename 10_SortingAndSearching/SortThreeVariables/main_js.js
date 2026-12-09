// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const printThree = (note, [a1, b1, c1]) => {
  console.log(`${note} x = ${a1}; y = ${b1}; z = ${c1}`);
};
const sortThree = () => {

  let a = 'lions, tigers, and';
  let b = 'bears, oh my!';
  let c = '(from the "Wizard of OZ")';
  printThree('Before:', [a, b, c]);

  [a, b, c] = [a, b, c].sort();
  printThree('After: ', [a, b, c]);

  let x = 77444;
  let y = -12;
  let z = 0;
  printThree('Before:', [x, y, z]);

  [x, y, z] = [x, y, z].sort();
  printThree('After: ', [x, y, z]);
};
sortThree();
