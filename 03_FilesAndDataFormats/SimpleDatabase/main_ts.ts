// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works on a copy of rsc/simdb.csv in a fresh work_ts/ folder (removed at the end, removal retries because Windows can briefly hold a deleted file) and prints the database name without its path; the old path join with a leading slash found no file.
// Changed: new pl and pt commands and -D/--date (the date may be entered by hand) so the output matches main_py.py; -f takes two values (key value) as in Python; fields print like Python's dict; the exit, missing-argument and empty-database messages are Python's; verify feeds stdin.txt, so stdin is read whole (as D75) and the prompt has no trailing newline.
// Changed (D92): Node's standard library replaces Deno's.
import { copyFileSync, mkdirSync, rmSync, statSync } from "node:fs";
import { readFile, writeFile } from "node:fs/promises";
import process from "node:process";
import { text } from "node:stream/consumers";
import { parseArgs } from "node:util";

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

// --- CSV ---
/** Split CSV text into rows; a quoted field may hold commas, line breaks and doubled quotes. */
function parseCsv(csv: string): string[][] {
  const rows: string[][] = [];
  let row: string[] = [], field = "", quoted = false;
  const endRow = () => { if (row.length > 0 || field !== "") rows.push([...row, field]); row = []; field = ""; };
  for (let i = 0; i < csv.length; i++) {
    const c = csv[i];
    if (quoted) {
      if (c !== '"') field += c;
      else if (csv[i + 1] === '"') { field += c; i++; }
      else quoted = false;
    } else if (c === '"') quoted = true;
    else if (c === ",") { row.push(field); field = ""; }
    else if (c === "\n") endRow();
    else if (c !== "\r") field += c;
  }
  endRow();
  return rows;
}

function stringifyCsv(rows: string[][]): string {
  const quote = (f: string) => /[",\r\n]/.test(f) ? `"${f.replaceAll('"', '""')}"` : f;
  return rows.map((row) => row.map(quote).join(",") + "\r\n").join("");
}

// --- OPTIONS ---
function parseOptions(args: string[]): any {
  const { values, positionals } = parseArgs({
    args,
    strict: false, // an unknown option is not an error
    options: {
      description: { type: "string", short: "d" },
      tag: { type: "string", short: "t" },
      date: { type: "string", short: "D" },
      interactive: { type: "boolean", short: "i" },
      help: { type: "boolean", short: "h" },
    },
  });
  for (const key of ["description", "tag", "date"]) if (values[key] === true) values[key] = ""; // option without a value
  return { ...values, _: positionals };
}

function printEntry(entry: DbEntry) {
  console.log(`\nDate: ${entry.date}\nTag: ${entry.tag}\nDesc: ${entry.description}\nFields: ${entry.fields}`);
}

async function readDb(): Promise<DbEntry[]> {
  try {
    const rows = parseCsv(await readFile(dbName, "utf8"));
    return rows.map(([description, tag, fields, date]) => ({ description, tag, fields, date }));
  } catch (err) {
    if ((err as NodeJS.ErrnoException).code === "ENOENT") return [];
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
  
  const csvLine = stringifyCsv([newRow]);
  await writeFile(dbName, csvLine, { flag: "a" });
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
  
  const csvContent = stringifyCsv(filtered.map(r => [r.description, r.tag, r.fields, r.date]));
  await writeFile(dbName, csvContent);
  console.log(`Removed records matching "${desc}"`);
}

function showHelp(isInteractive: boolean) {
  const usage = isInteractive ? "simdb> [command] [options]" : "main_ts.ts [command] [options]";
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

// -f takes two values (key value), repeated: pull the pairs out before parseOptions sees the tokens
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
  const lines = (await text(process.stdin)).split(/\r?\n/);
  let next = 0;
  while (true) {
    process.stdout.write("\nsimdb> ");
    const input = lines[next++];
    if (input === undefined) break;
    if (!input.trim()) continue;

    const parts = input.match(/(?:[^\s"']+|"[^"]*"|'[^']*')+/g)?.map(p => 
      p.startsWith('"') || p.startsWith("'") ? p.slice(1, -1) : p
    ) || [];

    const cmd = parts[0];
    const { rest, fieldPairs } = splitFields(parts.slice(1));
    const subArgs = parseOptions(rest);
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
      rmSync(workDir, { recursive: true });
    } catch (_e) { /* missing, or still held: check below */ }
    let there = true;
    try {
      statSync(workDir);
    } catch (e) {
      there = !((e as NodeJS.ErrnoException).code === "ENOENT");
    }
    if (!there) return;
    // @ts-ignore
    const t = Date.now();
    while (Date.now() - t < 20) { /* wait 20 ms */ }
  }
  rmSync(workDir, { recursive: true });
}

removeWork();
mkdirSync(workDir, { recursive: true });
copyFileSync("rsc/simdb.csv", dbName);
try {
  const { rest, fieldPairs } = splitFields(process.argv.slice(2));
  const args: any = parseOptions(rest);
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
