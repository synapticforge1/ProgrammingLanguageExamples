import { parse } from "https://deno.land/std/flags/mod.ts";

function main(args: string[]): void {
    for (let i = 0; i < args.length; i++) {
        console.log(`argument #${i} is ${args[i]}`);
    }
}

const parsedArgs = parse(Deno.args);
main(parsedArgs._);