function main(): void {
    const original: string = "Mary had a %s lamb.";
    const extra: string = "little";
    console.log(original.replace("%s", extra));
    // Output: Mary had a little lamb.
}
main();