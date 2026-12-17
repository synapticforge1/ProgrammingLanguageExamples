// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no Proxy or method-missing hook: the "object" is a map of names to functions, and call answers a name not in it.
function foo(): void {
  console.log("this is foo");
}
function bar(): void {
  console.log("this is bar");
}

const example = new Map<string, () => void>();
example.set("foo", foo);
example.set("bar", bar);

function call(name: string, args: Array<string>): void {
  if (example.has(name)) {
    example.get(name)();
    return;
  }
  console.log("tried to handle unknown method " + name);
  if (args.length != 0) {
    console.log("it had arguments: ('" + args.join("', '") + "'" + (args.length == 1 ? "," : "") + ")");
  }
}

call("foo", []);
call("bar", []);
call("grill", []);
call("ding", ["dong"]);
