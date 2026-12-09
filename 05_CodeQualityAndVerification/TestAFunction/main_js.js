// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), updated to run as one program with plain asserts instead of mocha (describe/it run the tests directly here) (D14). See ATTRIBUTION.md. The test data is main_py.py's.
const assert = require('assert');

const describe = (name, fn) => fn();
const it = (name, fn) => fn();

const pali = { check: s => s === s.split('').reverse().join('') };

describe('palindrome', () => {
  describe('.check()', () => {
    it('should return true on encountering a palindrome', () => {
      assert.ok(pali.check('a'));
      assert.ok(pali.check('aa'));
      assert.ok(pali.check('baab'));
      assert.ok(pali.check('ba_ab'));
      assert.ok(pali.check('ba _ ab'));
    });

    it('should return true on encountering an empty string', () => {
      assert.ok(pali.check(''));
    });

    it('should return false on encountering a non-palindrome', () => {
      assert.ok(!pali.check('baa'));
      assert.ok(!pali.check('ba_ ab'));
      assert.ok(!pali.check('abab'));
    });

    it('should handle long strings', () => {
      const x = 'ab'.repeat(2 ** 15);
      assert.strictEqual(x.length, 65536);
      const longPalindrome = x + x.split('').reverse().join('');
      assert.ok(pali.check(longPalindrome));
      assert.strictEqual(longPalindrome.length, 131072);
    });
  });
});

console.log('All tests passed!');
