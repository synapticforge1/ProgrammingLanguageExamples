// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works on a copy of rsc/simdb.csv in a fresh work_ts/ folder (removed at the end, removal retries because Windows can briefly hold a deleted file) and prints the database name without its path; the old path join with a leading slash found no file.
// Changed: new pl and pt commands and -D/--date (the date may be entered by hand) so the output matches main_py.py; -f takes two values (key value) as in Python; fields print like Python's dict; the exit, missing-argument and empty-database messages are Python's; verify feeds stdin.txt, so stdin is read whole (as D75) and the prompt has no trailing newline.
// @ts-ignore
import { parseArgs } from "jsr:@std/cli/parse-args";
// @ts-ignore
import { parse as parseCsv, stringify as stringifyCsv } from "jsr:@std/csv";

// Renamed from 'Record' to 'DbEntry' to avoid conflict with built-in Record<K, V>
interface DbEntry {
  description: string;
  tag: string;
  fields: string;
  date: string;
}

// --- PATH LOGIC ---
const workDir = "work_ts";
const dbName = "work_ts/simdb.csv";

function printEntry(entry: DbEntry) {
  console.log(`\nDate: ${entry.date}\nTag: ${entry.tag}\nDesc: ${entry.description}\nFields: ${entry.fields}`);
}

async function readDb(): Promise<DbEntry[]> {
  try {
    // @ts-ignore
    const text = await Deno.readTextFile(dbName);
    return parseCsv(text, { columns: ["description", "tag", "fields", "date"] }) as DbEntry[];
  } catch (err) {
    // @ts-ignore
    if (err instanceof Deno.errors.NotFound) return [];
    throw err;
  }
}

async function doAdd(args: any) {
  const description = args.d || args.description || "";
  const tag = args.t || args.tag || "";
  
  // a Python dict: a repeated key keeps its first place and takes the last value (a Map does the same)
  const fieldsMap = new Map<string, string>();
  for (const [k, v] of args.fieldPairs ?? []) fieldsMap.set(k, v);
  const fieldsText = "{" + [...fieldsMap].map(([k, v]) => `'${k}': '${v}'`).join(", ") + "}";

  const date = args.D || args.date || new Date().toISOString();
  const newRow = [description, tag, fieldsText, date];
  
  const csvLine = stringifyCsv([newRow], { headers: false });
  // @ts-ignore
  await Deno.writeTextFile(dbName, csvLine, { append: true });
  console.log("Added record to simdb.csv");
}

async function doPa() {
  const records = await readDb();
  if (records.length === 0) {
    console.log("No records to display.");
    return;
  }
  records.sort((a, b) => a.date.localeCompare(b.date));
  records.forEach(printEntry);
}

async function doPl() {
  const records = await readDb();
  if (records.length === 0) console.log("No records found.");
  else printEntry(records[records.length - 1]);
}

async function doPt(args: any) {
  const tag = args.t || args.tag;
  if (!tag) {
    console.log("Error: -t (tag) is required for this command.");
    return;
  }
  for (const r of await readDb()) if (r.tag === tag) printEntry(r);
}

async function doRemove(args: any) {
  const desc = args.d || args.description;
  if (!desc) {
    console.log("Error: -d (description) is required to identify the record to remove.");
    return;
  }
  const records = await readDb();
  const filtered = records.filter(r => r.description !== desc);
  
  const csvContent = stringifyCsv(filtered.map(r => [r.description, r.tag, r.fields, r.date]), { headers: false });
  // @ts-ignore
  await Deno.writeTextFile(dbName, csvContent);
  console.log(`Removed records matching "${desc}"`);
}

function showHelp(isInteractive: boolean) {
  const usage = isInteractive ? "simdb> [command] [options]" : "deno run -A main.ts [command] [options]";
  console.log(`
Usage: ${usage}

Commands:
  add       Add a new record
  remove    Remove a record by description
  pl        Print the latest record
  pt        Print records with a tag (-t)
  pa        Print all records (default)
  exit      Close the session

Options:
  -d, --description <text>
  -t, --tag <text>
  -f, --field <key> <value>
  -D, --date <date>
  -i, --interactive
  -h, --help
  `);
}

async function runLogic(cmd: string, args: any): Promise<boolean> {
  switch (cmd) {
    case "add": await doAdd(args); break;
    case "remove": await doRemove(args); break;
    case "pa": await doPa(); break;
    case "pl": await doPl(); break;
    case "pt": await doPt(args); break;
    case "exit": console.log("Exiting..."); return false;
    case "help":
    case "-h":
    case "--help": showHelp(args.interactive); break;
    default: await doPa();
  }
  return true;
}

// -f takes two values (key value), repeated: pull the pairs out before parseArgs sees the tokens
function splitFields(tokens: string[]): { rest: string[]; fieldPairs: string[][] } {
  const rest: string[] = [], fieldPairs: string[][] = [];
  for (let i = 0; i < tokens.length; i++) {
    if (tokens[i] === "-f" || tokens[i] === "--field") { fieldPairs.push([tokens[i + 1], tokens[i + 2]]); i += 2; }
    else rest.push(tokens[i]);
  }
  return { rest, fieldPairs };
}

async function startInteractive() {
  console.log("--- SimDB Interactive Mode (Type 'exit' to quit) ---");
  // piped stdin arrives in one chunk, so read it whole and take one line per prompt
  const lines = (await new Response(Deno.stdin.readable).text()).split(/\r?\n/);
  let next = 0;
  while (true) {
    Deno.stdout.writeSync(new TextEncoder().encode("\nsimdb> "));
    const input = lines[next++];
    if (input === undefined) break;
    if (!input.trim()) continue;

    const parts = input.match(/(?:[^\s"']+|"[^"]*"|'[^']*')+/g)?.map(p => 
      p.startsWith('"') || p.startsWith("'") ? p.slice(1, -1) : p
    ) || [];

    const cmd = parts[0];
    const { rest, fieldPairs } = splitFields(parts.slice(1));
    const subArgs = parseArgs(rest, {
      string: ["description", "tag", "date"],
      alias: { d: "description", t: "tag", D: "date" },
    });
    (subArgs as any).fieldPairs = fieldPairs;

    try {
      if (cmd === "-h" || cmd === "--help") {
        showHelp(true);
      } else {
        if (!(await runLogic(cmd, { ...subArgs, interactive: true }))) break;
      }
    } catch (e) {
      // Fixed: Handled 'unknown' type by checking if e is an Error instance
      if (e instanceof Error) {
        console.error(`Error: ${e.message}`);
      } else {
        console.error(`An unknown error occurred: ${e}`);
      }
    }
  }
}

// --- MAIN EXECUTION ---
function removeWork() {
  for (let i = 0; i < 50; i++) {
    try {
      // @ts-ignore
      Deno.removeSync(workDir, { recursive: true });
    } catch (_e) { /* missing, or still held: check below */ }
    let there = true;
    try {
      // @ts-ignore
      Deno.statSync(workDir);
    } catch (e) {
      // @ts-ignore
      there = !(e instanceof Deno.errors.NotFound);
    }
    if (!there) return;
    // @ts-ignore
    const t = Date.now();
    while (Date.now() - t < 20) { /* wait 20 ms */ }
  }
  // @ts-ignore
  Deno.removeSync(workDir, { recursive: true });
}

removeWork();
// @ts-ignore
Deno.mkdirSync(workDir, { recursive: true });
// @ts-ignore
Deno.copyFileSync("rsc/simdb.csv", dbName);
try {
  // @ts-ignore
  const { rest, fieldPairs } = splitFields(Deno.args);
  const args: any = parseArgs(rest, {
    boolean: ["interactive", "help"],
    string: ["description", "tag", "date"],
    alias: { i: "interactive", h: "help", d: "description", t: "tag", D: "date" },
  });
  args.fieldPairs = fieldPairs;
  if (args.interactive) {
    await startInteractive();
  } else {
    const command = args._[0]?.toString() || "pa";
    if (args.help) {
      showHelp(false);
    } else {
      await runLogic(command, args);
    }
  }
} finally {
  removeWork();
}
