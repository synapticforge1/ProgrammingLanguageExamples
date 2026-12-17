// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_go.go (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One bit per pin in a u16, like the Go version; the class shows nine bool fields (sizes from sizeof and offsetof).
class Rs232Bools {
  cd: bool = false;
  rd: bool = false;
  td: bool = false;
  dtr: bool = false;
  sg: bool = false;
  dsr: bool = false;
  rts: bool = false;
  cts: bool = false;
  ri: bool = false;
}

const CD: u16 = 1 << 0;
const TD: u16 = 1 << 2;
const RI: u16 = 1 << 8;
const names: string[] = ["CD", "RD", "TD", "DTR", "SG", "DSR", "RTS", "CTS", "RI"];

const word: u16 = RI | TD | CD;
console.log("RS-232 9-pin plug as an AssemblyScript u16, one bit per pin");
console.log("size: " + sizeof<u16>().toString() + " bytes");
console.log("size as nine bool fields: " + offsetof<Rs232Bools>().toString() + " bytes");
console.log("word: 0x" + word.toString(16).padStart(4, "0"));
let line = "";
for (let i = 0; i < 9; i++) {
  if (i > 0) line += " ";
  line += names[i] + "=" + ((word >> <u16>i) & 1).toString();
}
console.log(line);
