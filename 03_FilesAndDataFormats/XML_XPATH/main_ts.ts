// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints "item :  upc" with two spaces, as the Python and Kotlin programs do, so every language prints the same lines.
// Changed (D92): Node's standard library replaces Deno's.
import { existsSync } from "node:fs";
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

// Define the shape of your XML structure
interface XMLItem {
  "@upc": string;
  "@stock": string;
  name: string;
  price: string;
}

interface XMLSection {
  item: XMLItem | XMLItem[];
}

interface XMLInventory {
  section: XMLSection | XMLSection[];
}

interface XMLRoot {
  inventory: XMLInventory;
}

/**
 * A small XML parser (Node has none): an element with only text becomes a string, any other element an object with its
 * attributes as "@name" and its children by name; children with the same name become an array.
 */
function parse(xml: string): unknown {
  const unescape = (s: string) => s.replace(/&(lt|gt|quot|apos|amp);/g, (_, e) => ({ lt: "<", gt: ">", quot: '"', apos: "'", amp: "&" })[e as string]!);
  const root: any = {};
  const stack: { node: any; text: string }[] = [{ node: root, text: "" }];
  const add = (parent: any, name: string, value: unknown) => {
    if (!(name in parent)) parent[name] = value;
    else if (Array.isArray(parent[name])) parent[name].push(value);
    else parent[name] = [parent[name], value];
  };
  // comments and declarations | end tag | start tag with attributes | text
  for (const m of xml.matchAll(/<!--[\s\S]*?-->|<[?!][^>]*>|<\/([\w:.-]+)\s*>|<([\w:.-]+)((?:\s+[\w:.-]+\s*=\s*(?:"[^"]*"|'[^']*'))*)\s*(\/?)>|([^<]+)/g)) {
    const [, end, start, attributes, empty, text] = m;
    if (text !== undefined) stack[stack.length - 1].text += unescape(text);
    if (start !== undefined) {
      const node: any = {};
      for (const a of attributes.matchAll(/([\w:.-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')/g)) node["@" + a[1]] = unescape(a[2] ?? a[3]);
      if (empty) add(stack[stack.length - 1].node, start, node);
      else stack.push({ node, text: "" });
    }
    if (end !== undefined) {
      const { node, text: content } = stack.pop()!;
      add(stack[stack.length - 1].node, end, Object.keys(node).length > 0 ? node : content.trim());
    }
  }
  return root;
}

async function main() {
  const __dirname = dirname(fileURLToPath(import.meta.url));
  const filePath = join(__dirname, "rsc", "test3.xml");

  try {
    if (!existsSync(filePath)) {
      console.error(`Error: File not found at ${filePath}`);
      return;
    }

    const xmlText = await readFile(filePath, "utf8");
    
    // Cast the parsed result to our Root interface
    const data = parse(xmlText) as unknown as XMLRoot;
    const inventory = data.inventory;
    
    // Helper to handle the "Single Object vs Array" XML quirk with Generics
    const ensureArray = <T,>(obj: T | T[] | undefined): T[] => {
      if (!obj) return [];
      return Array.isArray(obj) ? obj : [obj];
    };

    const sections = ensureArray(inventory.section);
    
    if (sections.length > 0) {
      const items = ensureArray(sections[0].item);
      if (items.length > 0) {
        const firstItem = items[0];
        console.log(`For the first item :  upc = ${firstItem["@upc"]} and stock = ${firstItem["@stock"]}`);
      }
    }

    // Use .flatMap with the specific XMLSection type
    const allItems = sections.flatMap((section: XMLSection) => ensureArray(section.item));

    const prices = allItems.map(item => item.price).filter(Boolean);
    console.log(`\nThe prices of each item are : ${prices.join("  ")}`);

    console.log("\nThe names of each item are as follows :");
    allItems.forEach(item => {
      if (item.name) console.log(`  ${item.name}`);
    });

  } catch (error) {
    console.error("An unexpected error occurred:", error);
  }
}

main();