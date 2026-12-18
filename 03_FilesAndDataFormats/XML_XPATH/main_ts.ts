// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints "item :  upc" with two spaces, as the Python and Kotlin programs do, so every language prints the same lines.
import { parse } from "jsr:@libs/xml@7.0.3";
import { join, fromFileUrl, dirname } from "jsr:@std/path@1.1.3";
import { exists } from "jsr:@std/fs@1.0.20";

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

async function main() {
  const __dirname = dirname(fromFileUrl(import.meta.url));
  const filePath = join(__dirname, "rsc", "test3.xml");

  try {
    if (!(await exists(filePath))) {
      console.error(`Error: File not found at ${filePath}`);
      return;
    }

    const xmlText = await Deno.readTextFile(filePath);
    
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