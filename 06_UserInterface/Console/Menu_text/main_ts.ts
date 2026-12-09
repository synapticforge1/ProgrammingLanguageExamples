/**
 * Deno version of the menu script.
 * No imports required for basic console I/O!
 */

function menu(lst: string[]): string {
  const n = lst.length;
  
  while (true) {
    console.log("\n   M E N U\n");
    lst.forEach((item, i) => {
      console.log(`${i + 1}: ${item}`);
    });

    // Deno's prompt() is synchronous and built-in
    const answer = prompt(`\nEnter your choice 1 - ${n} :`);
    
    if (answer) {
      const index = parseInt(answer);
      if (!isNaN(index) && index >= 1 && index <= n) {
        return lst[index - 1];
      }
    }
  }
}

// Top-level code execution
const items = [
  "fee fie",
  "huff and puff",
  "mirror mirror",
  "tick tock",
  "Exit"
];

while (true) {
  const choice = menu(items);

  if (choice === "Exit") {
    console.log("\nGoodbye!");
    break;
  }

  console.log(`\nYou chose : ${choice}`);
}