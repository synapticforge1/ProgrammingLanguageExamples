// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
// The core function: checks if a string is a palindrome.
function isPalindrome(s: string): boolean {
    // In JavaScript/TypeScript, the standard way to reverse a string 
    // is to split it into an array of characters, reverse the array, and join it back.
    const reversedS = s.split('').reverse().join('');
    return s === reversedS;
}

// A simple test function
function _test(): void {
    // Define test cases as an array of tuples (input, expected)
    const testCases: [string, boolean][] = [
        ['', true],
        ['a', true],
        ['aa', true],
        ['baa', false],
        ['baab', true],
        ['ba_ab', true],
        ['ba_ ab', false],
        ['ba _ ab', true],
        ['abab', false],
    ];

    for (const [inputStr, expected] of testCases) {
        const result = isPalindrome(inputStr);
        // Using console.assert for simple in-script testing
        console.assert(result === expected, 
            `isPalindrome('${inputStr}') returned ${result}, expected ${expected}`);

        if (result !== expected) {
            // For environments where console.assert doesn't stop execution
            throw new Error(`Test failed for input: ${inputStr}`);
        }
    }

    // Additional tests for long strings
    const repeatCount = 1 << 15; // 2^15 = 32768
    // JavaScript doesn't have a built-in string multiplication operator.
    // We can use the 'repeat' method.
    const x = 'ab'.repeat(repeatCount); 
    
    console.assert(x.length === 65536, 
        `Length of x is ${x.length}, expected 65536`);
    if (x.length !== 65536) throw new Error("Length test failed");

    const xReversed = x.split('').reverse().join('');
    const longPalindrome = x + xReversed;

    console.assert(isPalindrome(longPalindrome), 
        `isPalindrome failed for long palindrome of length ${longPalindrome.length}`);
    if (!isPalindrome(longPalindrome)) throw new Error("Long palindrome test failed");

    console.assert(longPalindrome.length === 131072, 
        `Length of long palindrome is ${longPalindrome.length}, expected 131072`);
    if (longPalindrome.length !== 131072) throw new Error("Long palindrome length test failed");

    console.log('All tests passed!');
}

// Main execution block
_test();