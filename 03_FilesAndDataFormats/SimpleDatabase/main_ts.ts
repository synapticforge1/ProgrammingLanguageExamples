// @ts-ignore
import { parseArgs } from "jsr:@std/cli/parse-args";
// @ts-ignore
import { parse as parseCsv, stringify as stringifyCsv } from "jsr:@std/csv";
// @ts-ignore
import { join, dirname, fromFileUrl } from "jsr:@std/path";

// Renamed from 'Record' to 'DbEntry' to avoid conflict with built-in Record<K, V>
interface DbEntry {
  description: string;
  tag: string;
  fields: string;
  date: string;
}

// --- PATH LOGIC ---
const scriptDir = dirname(fromFileUrl(import.meta.url));
const dbName = join(scriptDir, "/rsc/simdb.csv");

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
  
  const fieldPairs = args.f || args.field || [];
  // Using the built-in Record type correctly here
  const fieldsObj: Record<string, string> = {};
  
  if (Array.isArray(fieldPairs)) {
    for (let i = 0; i < fieldPairs.length; i += 2) {
      if (fieldPairs[i + 1]) fieldsObj[fieldPairs[i]] = fieldPairs[i + 1];
    }
  }

  const date = new Date().toISOString();
  const newRow = [description, tag, JSON.stringify(fieldsObj).replace(/"/g, "'"), date];
  
  const csvLine = stringifyCsv([newRow], { headers: false });
  // @ts-ignore
  await Deno.writeTextFile(dbName, csvLine, { append: true });
  console.log(`Added record to ${dbName}`);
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

async function doRemove(args: any) {
  const desc = args.d || args.description;
  if (!desc) {
    console.error("Error: -d (description) is required to remove.");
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
  pa        Print all records (default)
  exit      Close the session

Options:
  -d, --description <text>
  -t, --tag <text>
  -f, --field <key> <value>
  -i, --interactive
  -h, --help
  `);
}

async function runLogic(cmd: string, args: any) {
  switch (cmd) {
    case "add": await doAdd(args); break;
    case "remove": await doRemove(args); break;
    case "pa": await doPa(); break;
    // @ts-ignore
    case "exit": Deno.exit(0); break;
    case "help":
    case "-h":
    case "--help": showHelp(args.interactive); break;
    default: await doPa();
  }
}

async function startInteractive() {
  console.log("--- SimDB Interactive Mode (Type 'exit' to quit) ---");
  while (true) {
    const input = prompt("\nsimdb>");
    if (input === null || input.trim() === "exit") break;
    if (!input.trim()) continue;

    const parts = input.match(/(?:[^\s"']+|"[^"]*"|'[^']*')+/g)?.map(p => 
      p.startsWith('"') || p.startsWith("'") ? p.slice(1, -1) : p
    ) || [];

    const cmd = parts[0];
    const subArgs = parseArgs(parts.slice(1), {
      string: ["description", "tag", "field"],
      alias: { d: "description", t: "tag", f: "field" },
    });

    try {
      if (cmd === "-h" || cmd === "--help") {
        showHelp(true);
      } else {
        await runLogic(cmd, { ...subArgs, interactive: true });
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
// @ts-ignore
const args = parseArgs(Deno.args, {
  boolean: ["interactive", "help"],
  string: ["description", "tag", "field"],
  alias: { i: "interactive", h: "help", d: "description", t: "tag", f: "field" },
});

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