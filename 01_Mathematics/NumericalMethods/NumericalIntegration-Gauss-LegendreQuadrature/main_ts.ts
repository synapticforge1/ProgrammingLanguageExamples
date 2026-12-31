// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: trailing zeros are dropped, as main_py.py's .10g does (19.853692, not 19.85369200).
/**
 * Calculates Legendre polynomial nodes and weights using Newton's method.
 */
function leggauss(n: number): { nodes: number[]; weights: number[] } {
  const nodes = new Array(n), weights = new Array(n);
  const m = Math.floor((n + 1) / 2);
  for (let i = 1; i <= m; i++) {
    let z = Math.cos(Math.PI * (i - 0.25) / (n + 0.5)), z1: number, pp = 0;
    do {
      let p1 = 1.0, p2 = 0.0;
      for (let j = 1; j <= n; j++) {
        let p3 = p2; p2 = p1;
        p1 = ((2.0 * j - 1.0) * z * p2 - (j - 1.0) * p3) / j;
      }
      pp = n * (z * p1 - p2) / (z * z - 1.0);
      z1 = z; z = z1 - p1 / pp;
    } while (Math.abs(z - z1) > 1e-15);
    nodes[i - 1] = -z; nodes[n - i] = z;
    weights[i - 1] = 2.0 / ((1.0 - z * z) * pp * pp);
    weights[n - i] = weights[i - 1];
  }
  return { nodes, weights };
}

const domain: [number, number] = [-3, 3];
for (let d = 3; d < 10; d++) {
  const { nodes, weights } = leggauss(d);
  const s = (domain[1] - domain[0]) / 2, a = (domain[1] + domain[0]) / 2;
  const res = nodes.reduce((sum, x, i) => sum + weights[i] * Math.exp(s * x + a), 0) * s;
  // toPrecision(10) formats to 10 significant digits
  console.log(`${d}   ${Number(res.toPrecision(10))}`);
}