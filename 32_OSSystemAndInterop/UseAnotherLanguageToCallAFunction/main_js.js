// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
function query(data, length) {
  const message = Buffer.from("Here am I", "utf8");
  if (length[0] < message.length) return 0;
  message.copy(data);
  length[0] = message.length;
  return 1;
}

const size = parseInt(require("fs").readFileSync(0, "utf8").trim(), 10);
if (!Number.isNaN(size)) {
  const data = Buffer.alloc(Math.max(size, 16));
  const length = [size];
  if (query(data, length)) console.log(data.toString("utf8", 0, length[0]));
}
