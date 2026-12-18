// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: with no argument it reads rsc/config.txt (the task's file), so verify needs no arguments.
// Changed (D82): copies the file into a fresh work_ts/ folder, updates it there in place, prints it back and removes work_ts/ (retries removal: Windows can briefly hold a deleted file).
// Changed: a final newline in the file no longer adds an empty line to the output (the Python and Rust versions read line by line).
// config_manager.ts

const DISABLED_PREFIX = ';';

class Option {
  name: string;
  value: string | null;
  disabled: boolean;
  disabledPrefix: string;

  constructor(name: string, value: string | null = null, disabled = false, disabledPrefix = DISABLED_PREFIX) {
    this.name = String(name);
    this.value = value;
    this.disabled = disabled;
    this.disabledPrefix = disabledPrefix;
  }

  toString(): string {
    const disabledStr = this.disabled ? `${this.disabledPrefix} ` : "";
    const valueStr = this.value !== null ? ` ${this.value}` : "";
    return `${disabledStr}${this.name}${valueStr}`;
  }

  getValue(): string | boolean | null {
    const enabled = !this.disabled;
    if (this.value === null) {
      return enabled; // Boolean logic
    }
    return enabled ? this.value : false;
  }
}

class Config {
  private disabledPrefix: string;
  private contents: (Option | string)[] = [];
  private options: Map<string, Option> = new Map();
  private reOption: RegExp;

  constructor(disabledPrefix = DISABLED_PREFIX) {
    this.disabledPrefix = disabledPrefix;
    // Regex matches: optional prefix, name, and optional value
    this.reOption = new RegExp(`^\\s*(?<disabled>${this.disabledPrefix}*)\\s*(?<name>\\w+)(?:\\s+(?<value>.+?))?\\s*$`);
  }

  async parseFile(fname: string) {
    // @ts-ignore
    const text = await Deno.readTextFile(fname);
    const lines = text.split(/\r?\n/);
    if (lines[lines.length - 1] === "") lines.pop(); // a final newline ends the last line, it does not start another
    this.parseLines(lines);
  }

  parseLines(lines: string[]) {
    for (const line of lines) {
      this.parseLine(line);
    }
  }

  parseLine(line: string) {
    const cleanLine = line.trim().replace(/[^\x20-\x7E]/g, ""); // printable chars only
    const match = cleanLine.match(this.reOption);

    if (match && match.groups) {
      const name = match.groups.name.toUpperCase();
      if (!this.options.has(name)) {
        this.addOption(name, match.groups.value || null, !!match.groups.disabled);
      }
    } else {
      if (!cleanLine.startsWith(this.disabledPrefix)) {
        this.contents.push(line.trimEnd());
      }
    }
  }
  // @ts-ignore
  addOption(name: string, value: string | null = null, disabled = false): Option {
    const upperName = name.toUpperCase();
    const opt = new Option(upperName, value, disabled, this.disabledPrefix);
    this.options.set(upperName, opt);
    this.contents.push(opt);
    return opt;
  }

  setOption(name: string, value: string | null = null, disabled = false): Option {
    const upperName = name.toUpperCase();
    const opt = this.options.get(upperName);
    if (opt) {
      opt.value = value;
      opt.disabled = disabled;
      return opt;
    } else {
      return this.addOption(upperName, value, disabled);
    }
  }

  enableOption(name: string, value: string | null = null) {
    return this.setOption(name, value, false);
  }

  disableOption(name: string, value: string | null = null) {
    return this.setOption(name, value, true);
  }

  toString(): string {
    return this.contents.map(item => item.toString()).join("\n");
  }
}

// --- Main Execution ---
// @ts-ignore
if (import.meta.main) {
  const cfg = new Config();
  const work = "work_ts";

  // Remove the work folder, retrying (Windows can briefly hold a deleted file).
  const removeWork = async () => {
    for (let i = 0; i < 50; i++) {
      // @ts-ignore
      try { await Deno.remove(work, { recursive: true }); } catch { /* retry */ }
      let there = true;
      // @ts-ignore
      try { await Deno.stat(work); } catch (e) { there = !(e instanceof Deno.errors.NotFound); }
      if (!there) return;
      await new Promise((r) => setTimeout(r, 20));
    }
    // @ts-ignore
    await Deno.remove(work, { recursive: true });
  };
  await removeWork();
  // @ts-ignore
  await Deno.mkdir(work, { recursive: true });
  // @ts-ignore
  await Deno.copyFile(Deno.args.length > 0 ? Deno.args[0] : "rsc/config.txt", work + "/config.txt");
  await cfg.parseFile(work + "/config.txt");

  cfg.disableOption("needspeeling");
  cfg.enableOption("seedsremoved");
  cfg.enableOption("numberofbananas", "1024");
  cfg.enableOption("numberofstrawberries", "62000");

  // @ts-ignore
  await Deno.writeTextFile(work + "/config.txt", cfg.toString() + "\n");
  // @ts-ignore
  console.log((await Deno.readTextFile(work + "/config.txt")).replace(/\n$/, ""));
  await removeWork();
}