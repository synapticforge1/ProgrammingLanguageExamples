// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
process.argv.slice(2).forEach((val, index) => {
  console.log(`argument #${index} is ${val}`);
});
