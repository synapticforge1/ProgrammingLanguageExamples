// Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const args = Deno.args;

if (args.length === 0) {
  try {
    await Deno.stdout.write(Deno.readFileSync("notes.txt"));
  } catch (_e) {
    // no notes yet
  }
} else {
  const d = new Date();
  const pad = (n: number) => String(n).padStart(2, "0");
  const stamp = `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`;
  Deno.writeTextFileSync("notes.txt", `${stamp}\n\t${args.join(" ")}\n`, { append: true });
}
