// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Method = (...args: string[]) => void;

const example: Record<string, Method> = new Proxy(
  {
    foo: () => { console.log("this is foo"); },
    bar: () => { console.log("this is bar"); },
  } as Record<string, Method>,
  {
    get: function (target, prop: string): Method {
      if (target[prop] === undefined)
        return function (...args: string[]) {
          console.log("tried to handle unknown method " + prop);
          if (args.length != 0)
            console.log("it had arguments: ('" + args.join("', '") + "'" + (args.length == 1 ? "," : "") + ")");
        };
      else
        return target[prop];
    },
  });

example.foo();        // prints "this is foo"
example.bar();        // prints "this is bar"
example.grill();      // prints "tried to handle unknown method grill"
example.ding("dong"); // prints "tried to handle unknown method ding" and "it had arguments: ('dong',)"
