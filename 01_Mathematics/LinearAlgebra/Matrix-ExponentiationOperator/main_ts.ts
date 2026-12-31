// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function range(start: number, end?: number): number[] {
        if (end === undefined) {
          end = start;
          start = 0;
        }
        return Array.from({ length: end - start }, (_, i) => start + i);
      }
      
      function matrixMul(m1: number[][], m2: number[][]): number[][] {
        return m1.map(row =>
          m2[0].map((_, colIndex) =>
            row.reduce((sum, cell, rowIndex) => sum + cell * m2[rowIndex][colIndex], 0)
          )
        );
      }
      
      function identity(size: number): number[][] {
        return range(size).map(i =>
          range(size).map(j => (i === j ? 1 : 0))
        );
      }
      
      function matrixExp(m: number[][], pow: number): number[][] {
        if (pow < 0 || !Number.isInteger(pow)) {
          throw new Error("Only non-negative, integer powers allowed");
        }
        
        let accumulator = identity(m.length);
        for (let i = 0; i < pow; i++) {
          accumulator = matrixMul(accumulator, m);
        }
        return accumulator;
      }
      
      function printtable(data: number[][]): void {
        for (const row of data) {
          console.log(row.map(cell => `${cell}`.padStart(5)).join(' '));
        }
      }
      
      const m = [[3, 2], [2, 1]];
      for (let i = 0; i < 11; i++) {
        console.log(`\n${i}:`);
        printtable(matrixExp(m, i));
      }
      
      