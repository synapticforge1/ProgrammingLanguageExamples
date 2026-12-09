// prompt() is built into the Deno global scope
const numberInput = prompt("Enter a Number:");
const number = parseInt(numberInput || "0");

const string = prompt("Enter a String:");

if (isNaN(number)) {
    console.error("Error: Please enter a valid integer.");
} else {
    console.log("\n--- Results ---");
    console.log(`Your input:\n ${number} ${string}`);
}