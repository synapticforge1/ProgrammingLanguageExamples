// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A 2-D array kept in one flat array; `fortran` selects column-major (order='F') storage.
class Matrix {
  data: Array<i32>;
  rows: i32;
  cols: i32;
  fortran: bool;

  constructor(data: Array<i32>, rows: i32, cols: i32, fortran: bool) {
    this.data = data;
    this.rows = rows;
    this.cols = cols;
    this.fortran = fortran;
  }

  get(i: i32, j: i32): i32 {
    return this.data[this.fortran ? j * this.rows + i : i * this.cols + j];
  }
}

function formatVec(v: Array<i32>): string {
  return "[" + v.join(" ") + "]";
}

function printMatrix(name: string, m: Matrix): void {
  console.log(name + ":");
  for (let i = 0; i < m.rows; i++) {
    const row = new Array<i32>();
    for (let j = 0; j < m.cols; j++) row.push(m.get(i, j));
    console.log((i == 0 ? "[" : " ") + formatVec(row) + (i == m.rows - 1 ? "]" : ""));
  }
  console.log("");
}

// a.reshape(-1): row by row (C order)
function reshape(m: Matrix): Array<i32> {
  const out = new Array<i32>();
  for (let i = 0; i < m.rows; i++) {
    for (let j = 0; j < m.cols; j++) out.push(m.get(i, j));
  }
  return out;
}

// a.reshape(-1, order='F'): column by column
function reshapeOrderF(m: Matrix): Array<i32> {
  const out = new Array<i32>();
  for (let j = 0; j < m.cols; j++) {
    for (let i = 0; i < m.rows; i++) out.push(m.get(i, j));
  }
  return out;
}

const a = new Matrix([1, 2, 3, 4], 2, 2, false); // stored 1 2 3 4, row-major
const b = new Matrix([1, 3, 2, 4], 2, 2, true); // same values, stored column-major

printMatrix("a", a);
printMatrix("b", b);
console.log("reshaped a:\n" + formatVec(reshape(a)) + "\n");
console.log("reshaped b:\n" + formatVec(reshape(b)) + "\n");
console.log("reshaped b order a:\n" + formatVec(reshapeOrderF(b)));
