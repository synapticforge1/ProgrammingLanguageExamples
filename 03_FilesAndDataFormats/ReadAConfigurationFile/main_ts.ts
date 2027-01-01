// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: SEEDSREMOVED is read like the Python (it printed as an unexpected key); a list prints as ['a', 'b'] like the Python.
// Changed (D92): Node's standard library replaces Deno's.
// Changed (D92): fields are declared in the class body, because Node only strips types.
import process from "node:process";
import * as fs from 'node:fs';
import * as path from 'node:path';

type ConfigValue = string | boolean | string[];

class Configuration {
    map: Map<string, ConfigValue>;

    constructor(map: Map<string, ConfigValue>) {
        this.map = map;
    }

    get fullName(): string {
        return (this.map.get('Full Name') as string) || "";
    }

    get favoriteFruit(): string {
        return (this.map.get('Favorite Fruit') as string) || "";
    }

    get needsPeeling(): boolean {
        const val = this.map.get('Needs Peeling');
        return typeof val === 'boolean' ? val : true;
    }
}

function toKeyValuePair(line: string): [string, string] {
    const firstSpaceIndex = line.indexOf(' ');
    if (firstSpaceIndex === -1) return [line, ""];
    
    const key = line.substring(0, firstSpaceIndex);
    const value = line.substring(firstSpaceIndex + 1).trim();
    return [key, value];
}

function main(args: string[]): void {
    // Modern ESM way to get the directory
    // @ts-ignore: import.meta.dirname is available in modern runtimes
    const cwd = import.meta.dirname || path.resolve();
    
    const defaultPath = path.join(cwd, "/rsc/rosetta.conf");
    const configPath = args.length > 0 ? args[0] : defaultPath;

    if (!fs.existsSync(configPath)) {
        console.error(`Error: Configuration file not found: ${configPath}`);
        return;
    }

    const fileContent = fs.readFileSync(configPath, 'utf-8');
    const lines = fileContent.split(/\r?\n/);

    const configurationMap = new Map<string, ConfigValue>();
    configurationMap.set("Needs Peeling", true);

    for (const line of lines) {
        const trimmedLine = line.trim();
        if (!trimmedLine || trimmedLine.startsWith('#') || trimmedLine.startsWith(';')) {
            continue;
        }

        const [key, value] = toKeyValuePair(trimmedLine);

        switch (key) {
            case "FULLNAME":
                configurationMap.set("Full Name", value);
                break;
            case "FAVOURITEFRUIT":
                configurationMap.set("Favorite Fruit", value);
                break;
            case "NEEDSPEELING":
                configurationMap.set("Needs Peeling", value.toLowerCase() === "true");
                break;
            case "SEEDSREMOVED":
                configurationMap.set("Seeds Removed", value);
                break;
            case "OTHERFAMILY":
                configurationMap.set("Other Family", value.split(",").map(item => item.trim()));
                break;
            default:
                console.log(`Encountered unexpected key ${key}=${value}`);
        }
    }

    const configuration = new Configuration(configurationMap);

    // Print the results using the internal map
    configuration.map.forEach((value, key) => {
        console.log(`${key}:`);
        console.log(Array.isArray(value) ? "[" + value.map(v => `'${v}'`).join(", ") + "]" : value);
        console.log("");
    });
}

// Runtime-agnostic argument handling
const args = process.argv.slice(2);

main(args);