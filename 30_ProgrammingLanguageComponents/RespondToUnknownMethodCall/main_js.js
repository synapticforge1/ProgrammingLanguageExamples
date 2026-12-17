// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (its Proxy version; __noSuchMethod__ is gone from current engines). See ATTRIBUTION.md.
const example = new Proxy(
  {
    foo() { console.log("this is foo"); },
    bar() { console.log("this is bar"); },
  },
  {
    get: function (target, prop) {
      if (target[prop] === undefined)
        return function (...args) {
          console.log("tried to handle unknown method " + String(prop));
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
