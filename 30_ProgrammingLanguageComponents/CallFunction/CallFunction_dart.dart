void noArgs() {}

void main() {
  noArgs();
  fixedArgs(1, 2);
  fixedArgs(y: 2, x: 1);

  var myargs = [1, 2];
  fixedArgs(myargs[0], myargs[1]);

  optArgs();
  optArgs(3.141);

  varArgs(1, 2, 3);
  varArgs(1, [2, 3]);
  varArgs();

  fixedArgs(y: 2, x: 1);

  if (true) {
    noArgs();
  }

  assert(noArgs() == null);
  var x = returnSomething();

  isBuiltin(pow);
  isBuiltin(isBuiltin);

  takesAnything(1, 2, key1: 'value1', key2: 'value2');
}

void fixedArgs(int x, int y) {
  print('x=$x, y=$y');
}

void optArgs([num x = 1]) {
  print(x);
}

void varArgs([dynamic a, dynamic b, dynamic c]) {
  print([a, b, c]);
}

int returnSomething() {
  return 1;
}

void isBuiltin(Function x) {
  print(x.runtimeType.toString() == 'Function');
}

void takesAnything(
    [List<dynamic> args = const [], Map<String, dynamic> kwargs = const {}]) {
  for (var each in args) {
    print(each);
  }
  kwargs.forEach((key, value) {
    print("$key:$value");
  });

  // wrappedFn is not defined in the provided Python code.
  // Assuming it's a function that needs to be called with the same arguments.
  // wrappedFn(args, kwargs); // Uncomment and define wrappedFn to use it.
}
