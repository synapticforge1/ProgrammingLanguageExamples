// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints True/False like main_py.py (which decides expected_output.txt, D5), not a console.log array.
// Changed (D92): fields are declared in the class body, because Node only strips types.
// Python-style True/False
const py = (b: boolean): string => (b ? "True" : "False");

// Function to check if a number is an integer
function isint(n: number | bigint | Complex): boolean {
        if (typeof n === 'bigint') return true;
        if (typeof n === 'number') {
          return Number.isInteger(n) && Number.isFinite(n);
        }
        if (n instanceof Complex) {
          return n.imag === 0 && Number.isInteger(n.real) && Number.isFinite(n.real);
        }
        return false;
      }
      
      // Complex number class
      class Complex {
        real: number;
        imag: number;

        constructor(real: number, imag: number) {
            this.real = real;
            this.imag = imag;
        }
      }
      
      console.log("[" + [1.0, 2, new Complex(3.0, 0.0), 4.1, new Complex(3, 4), new Complex(5.6, 0)].map(isint).map(py).join(", ") + "]");
      // [true, true, true, false, false, false]
      
      // Test cases
      console.log(py(isint(25.000000)));        // true
      console.log(py(isint(24.999999)));        // false
      console.log(py(isint(25.000100)));        // false
      console.log(py(isint(-2.1e120)));         // true
      console.log(py(isint(-5e-2)));            // false
      console.log(py(isint(NaN)));              // false
      console.log(py(isint(Infinity)));         // false
      console.log(py(isint(new Complex(5.0, 0.0)))); // true
      console.log(py(isint(new Complex(5, -5)))); // false
      
      