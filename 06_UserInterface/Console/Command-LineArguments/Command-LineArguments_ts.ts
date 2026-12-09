#! bun run --bun
function main(argv: string[]): number {
        console.log(`This program is named ${argv[0]}.`);
        for (let i = 1; i < argv.length; ++i) {
          console.log(`the argument #${i} is ${argv[i]}`);
        }
        return 0; // EXIT_SUCCESS is typically 0 in C
}
      
      // Example usage:
      // main(process.argv);
 
 main([1,2]);