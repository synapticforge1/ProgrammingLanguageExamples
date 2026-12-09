const memory: number[] = [
  15, 17, -1, 17, -1, -1, 16, 1, -1, 16, 3, -1, 15, 15,
  0, 0, -1, 72, 101, 108, 108, 111, 44, 32, 119, 111,
  114, 108, 100, 33, 10, 0
];

function subleq(a: number[]) {
  let i = 0;
  const encoder = new TextEncoder();
  const _decoder = new TextDecoder();

  try {
    while (i >= 0 && i < a.length) {
      const addrA = a[i];
      const addrB = a[i + 1];
      const addrC = a[i + 2];

      if (addrA === -1) {
        // Input: Read one byte from stdin
        const buf = new Uint8Array(1);
        const n = Deno.stdin.readSync(buf);
        a[addrB] = n !== null ? buf[0] : 0;
      } else if (addrB === -1) {
        // Output: Print character at address A
        const char = String.fromCharCode(a[addrA]);
        Deno.stdout.writeSync(encoder.encode(char));
      } else {
        // Standard SUBLEQ: B = B - A; if B <= 0 jump to C
        a[addrB] -= a[addrA];
        if (a[addrB] <= 0) {
          i = addrC;
          continue;
        }
      }
      i += 3;
    }
  } catch (_e) {
    console.log("\nabort");
    console.log(a);
  }
}

subleq(memory);