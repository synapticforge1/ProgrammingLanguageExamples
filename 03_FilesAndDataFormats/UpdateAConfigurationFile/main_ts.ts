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
    this.parseLines(text.split(/\r?\n/));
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
  
  // @ts-ignore
  if (Deno.args.length > 0) {
    // @ts-ignore
    await cfg.parseFile(Deno.args[0]);
  }

  cfg.disableOption("needspeeling");
  cfg.enableOption("seedsremoved");
  cfg.enableOption("numberofbananas", "1024");
  cfg.enableOption("numberofstrawberries", "62000");

  console.log(cfg.toString());
}