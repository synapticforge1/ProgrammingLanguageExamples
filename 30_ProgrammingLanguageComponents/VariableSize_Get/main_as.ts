// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has the sizeof<T>() builtin; the program runs under WASI, so a pointer is 4 bytes.
function line(name: string, size: usize): void {
  process.stdout.write(name + " contains " + size.toString() + " bytes.\n");
}

line("An i32", sizeof<i32>());
line("A u8", sizeof<u8>());
line("An i16", sizeof<i16>());
line("An i64", sizeof<i64>());
line("An f32", sizeof<f32>());
line("An f64", sizeof<f64>());
line("A usize", sizeof<usize>());
line("A bool", sizeof<bool>());
