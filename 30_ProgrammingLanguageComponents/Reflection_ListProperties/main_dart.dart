// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_kt.kt (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// dart:mirrors lists the properties at run time (it works under `dart run`, not in compiled Dart); sorted by name.
// Changed (D102): the list is sorted by name (a leading underscore does not count), as in the other languages.
import 'dart:mirrors';

class BaseExample {
  final String baseProp;
  final String _protectedProp = 'inherited protected value';
  BaseExample(this.baseProp);
}

class Example extends BaseExample {
  final String prop1;
  final int prop2;
  final String _privateProp = 'private value';
  Example(this.prop1, this.prop2, String baseProp) : super(baseProp);

  String get prop3 => 'property without backing field';
  late final String prop4 = 'delegated value';
}

String nameOf(Symbol s) => MirrorSystem.getName(s);

void main() {
  final example = Example('abc', 1, 'inherited public value');
  final mirror = reflect(example);
  final props = <String, dynamic>{};
  for (ClassMirror? c = mirror.type; c != null && c.reflectedType != Object; c = c.superclass) {
    for (final d in c.declarations.values) {
      if (d is VariableMirror && !d.isStatic) {
        props[nameOf(d.simpleName)] = mirror.getField(d.simpleName).reflectee;
      } else if (d is MethodMirror && d.isGetter && !d.isStatic) {
        props[nameOf(d.simpleName)] = mirror.getField(d.simpleName).reflectee;
      }
    }
  }
  String key(String name) => name.replaceFirst('_', '');
  final names = props.keys.toList()..sort((a, b) => key(a).compareTo(key(b)));
  for (final name in names) {
    print('${name.padRight(13)} -> ${props[name]}');
  }
}
