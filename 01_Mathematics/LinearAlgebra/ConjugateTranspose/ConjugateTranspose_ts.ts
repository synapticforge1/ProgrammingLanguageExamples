#! deno run
type ComplexNumber = { real: number; imag: number };
type Matrix = ComplexNumber[][];

function conjugate(number: ComplexNumber): ComplexNumber {
  return { real: number.real, imag: -number.imag };
}

function conjugateTranspose(m: Matrix): Matrix {
  return m[0].map((_, i) => m.map(row => conjugate(row[i])));
}

function mmul(ma: Matrix, mb: Matrix): Matrix {
  return ma.map(row =>
    mb[0].map((_, i) =>
      row.reduce((sum, cell, j) => ({
        real: sum.real + cell.real * mb[j][i].real - cell.imag * mb[j][i].imag,
        imag: sum.imag + cell.real * mb[j][i].imag + cell.imag * mb[j][i].real
      }), { real: 0, imag: 0 })
    )
  );
}

function mi(size: number): Matrix {
  return Array.from({ length: size }, (_, i) =>
    Array.from({ length: size }, (_, j) => ({
      real: i === j ? 1 : 0,
      imag: 0
    }))
  );
}

function allSame(vector: ComplexNumber[]): boolean {
  const first = vector[0];
  return vector.every(i => i.real === first.real && i.imag === first.imag);
}

function allNearSame(vector: ComplexNumber[], eps: number = 1e-14): boolean {
  const first = vector[0];
  return vector.every(i =>
    Math.abs(first.real - i.real) < eps && Math.abs(first.imag - i.imag) < eps
  );
}

function isequal(matrices: Matrix[], eps: number = 1e-14): boolean {
  const x = matrices.map(m => m.length);
  if (!allSame(x.map(size => ({ real: size, imag: 0 })))) return false;
  const y = matrices.map(m => m[0].length);
  if (!allSame(y.map(size => ({ real: size, imag: 0 })))) return false;
  for (let s = 0; s < x[0]; s++) {
    for (let t = 0; t < y[0]; t++) {
      if (!allNearSame(matrices.map(m => m[s][t]), eps)) return false;
    }
  }
  return true;
}

function isHermitian(m: Matrix, ct: Matrix): boolean {
  return isequal([m, ct]);
}

function isNormal(m: Matrix, ct: Matrix): boolean {
  return isequal([mmul(m, ct), mmul(ct, m)]);
}

function isUnitary(m: Matrix, ct: Matrix): boolean {
  const mct = mmul(m, ct);
  const ctm = mmul(ct, m);
  const ident = mi(mct.length);
  return isequal([mct, ctm, ident]);
}

function printm(comment: string, m: Matrix): void {
  console.log(comment);
  const fields = m.map(row =>
    row.map(f => `${f.real}${f.imag >= 0 ? "+" : ""}${f.imag}j`)
  );
  const width = Math.max(...fields.map(row => Math.max(...row.map(f => f.length))));
  const lines = fields.map(row =>
    row.map(f => f.padStart(width, ' ')).join(', ')
  );
  console.log(lines.join('\n'));
}

// Example usage:
const matrices: Matrix[] = [
  [{ real: 3, imag: 0 }, { real: 2, imag: 1 }],
  [{ real: 2, imag: -1 }, { real: 1, imag: 0 }]
  // Add more matrices as needed
];

matrices.forEach(matrix => {
  printm('\nMatrix:', matrix);
  const ct = conjugateTranspose(matrix);
  printm('Its conjugate transpose:', ct);
  console.log(`Hermitian? ${isHermitian(matrix, ct)}.`);
  console.log(`Normal?    ${isNormal(matrix, ct)}.`);
  console.log(`Unitary?   ${isUnitary(matrix, ct)}.`);
});