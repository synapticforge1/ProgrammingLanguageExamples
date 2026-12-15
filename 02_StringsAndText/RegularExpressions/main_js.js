// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
var subject = "This is a string";

// Two different ways to create the RegExp object
var reEnd = /string$/;
var reA = new RegExp(" a ");

// Test for a match - returns a bool
if (reEnd.test(subject)) {
  console.log("Ends with string.");
}

// Perform a string replacement
var newSubject = subject.replace(reA, " another ");
console.log(newSubject);
