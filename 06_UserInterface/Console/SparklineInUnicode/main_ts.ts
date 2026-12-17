// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const bar = '▁▂▃▄▅▆▇█';

function sparkline(numbers: number[]): [number, number, string] {
  const mn = Math.min(...numbers), mx = Math.max(...numbers);
  const extent = mx - mn;
  const sp = numbers.map((n) => bar[Math.min(bar.length - 1, Math.trunc((n - mn) / extent * bar.length))]).join('');
  return [mn, mx, sp];
}

for (const line of [
  '0 0 1 1',
  ' 0 1 19 20',
  ' 0 999 4000 4999 7000 7999',
  '1 2 3 4 5 6 7 8 7 6 5 4 3 2 1',
  '1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ',
]) {
  console.log('\nNumbers: ' + line);
  const numbers = line.trim().split(/[\s,]+/).map(Number);
  const [mn, mx, sp] = sparkline(numbers);
  console.log(`  min: ${mn.toFixed(6)}; max: ${mx.toFixed(6)}`);
  console.log('  ' + sp);
}
