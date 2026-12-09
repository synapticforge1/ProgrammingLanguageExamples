function main(): void {
    const bytes: Uint8Array = new TextEncoder().encode("Hello, World!");
    console.log(bytes.length);
    // Output: 13
}

main();