// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
let name_var: string | number | undefined = undefined;

// 1. Check to see whether a name is defined
if (name_var === undefined) {
    console.log("name is undefined at first check");
}

// 2. Create a name, giving it a string value
name_var = "Chocolate";

// 3. Check to see whether the name is defined now
if (name_var === undefined) {
    console.log("name is undefined at second check");
}

// 4. Remove the definition of the name
name_var = undefined;

// 5. Check to see whether it is defined after removal
if (name_var === undefined) {
    console.log("name is undefined at third check");
}

// 6. Recreate the name, giving it a value of 42
name_var = 42;

// 7. Check to see whether the name is defined now
if (name_var === undefined) {
    console.log("name is undefined at fourth check");
}

console.log("Done");