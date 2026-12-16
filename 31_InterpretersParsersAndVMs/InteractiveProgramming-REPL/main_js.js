// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Interactive session (D54):
//    $ java -cp js.jar org.mozilla.javascript.tools.shell.Main
//    Rhino 1.7 release 2 2009 03 22
//    js> function f(a,b,s) {return a + s + s + b;}
//    js> f('Rosetta', 'Code', ':')
//    Rosetta::Code
//    js> quit()
//    $
// This program runs the same definition and call as a file.

function f(a, b, s) {
  return a + s + s + b;
}

console.log(f('Rosetta', 'Code', ':'));
