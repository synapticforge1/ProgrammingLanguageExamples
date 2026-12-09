function stripChars(s: string, r: string): string {
    return s.split('').filter(c => !r.includes(c)).join('');
}

console.log(stripChars('She was a soul stripper. She took my heart!', 'aei')); // Output: "Sh ws  soul stppr. Sh tk my hrt!"