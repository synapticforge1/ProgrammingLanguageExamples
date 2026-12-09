import 'dart:io';

void main(List<String> arguments) {
  print("This program is named ${Platform.script.toFilePath()}.");
  for (int i = 1; i < arguments.length; ++i) {
    print("the argument #$i is ${arguments[i]}");
  }
}
