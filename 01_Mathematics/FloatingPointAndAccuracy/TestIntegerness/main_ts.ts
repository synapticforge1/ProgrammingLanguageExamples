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
        constructor(public real: number, public imag: number) {}
      }
      
      console.log([1.0, 2, new Complex(3.0, 0.0), 4.1, new Complex(3, 4), new Complex(5.6, 0)].map(isint));
      // [true, true, true, false, false, false]
      
      // Test cases
      console.log(isint(25.000000));        // true
      console.log(isint(24.999999));        // false
      console.log(isint(25.000100));        // false
      console.log(isint(-2.1e120));         // true
      console.log(isint(-5e-2));            // false
      console.log(isint(NaN));              // false
      console.log(isint(Infinity));         // false
      console.log(isint(new Complex(5.0, 0.0))); // true
      console.log(isint(new Complex(5, -5))); // false
      
      