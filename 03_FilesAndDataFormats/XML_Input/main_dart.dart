// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Transliterated from main_py.py (Rosetta Code has no Dart solution); Dart's SDK has no XML parser, so a small hand-written scanner prints the Name of every Student element. Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

const xmlText = '''
<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
''';

bool isSpace(String c) => c == ' ' || c == '\t' || c == '\n' || c == '\r';

bool isNameChar(String c) => RegExp(r'[A-Za-z0-9_:.\-]').hasMatch(c);

// Decode the XML entities and character references of an attribute value.
String decode(String s) {
  final out = StringBuffer();
  var i = 0;
  while (i < s.length) {
    if (s[i] == '&') {
      final semi = s.indexOf(';', i);
      if (semi >= 0) {
        final r = s.substring(i + 1, semi);
        if (r.length > 1 && r[0] == '#') {
          final cp = r[1] == 'x' ? int.parse(r.substring(2), radix: 16) : int.parse(r.substring(1));
          out.writeCharCode(cp);
        } else if (r == 'amp') {
          out.write('&');
        } else if (r == 'lt') {
          out.write('<');
        } else if (r == 'gt') {
          out.write('>');
        } else if (r == 'quot') {
          out.write('"');
        } else if (r == 'apos') {
          out.write("'");
        }
        i = semi + 1;
        continue;
      }
    }
    out.write(s[i++]);
  }
  return out.toString();
}

void printNames(String xml) {
  var p = 0;
  while (p < xml.length) {
    if (xml[p] != '<') {
      p++;
      continue;
    }
    p++;
    if (p >= xml.length || xml[p] == '/' || xml[p] == '!' || xml[p] == '?') continue;
    final ns = p;
    while (p < xml.length && isNameChar(xml[p])) {
      p++;
    }
    final isStudent = xml.substring(ns, p) == 'Student';
    while (p < xml.length && xml[p] != '>') {
      while (p < xml.length && (isSpace(xml[p]) || xml[p] == '/')) {
        p++;
      }
      if (p >= xml.length || xml[p] == '>') break;
      final an = p;
      while (p < xml.length && xml[p] != '=' && !isSpace(xml[p]) && xml[p] != '>') {
        p++;
      }
      final attr = xml.substring(an, p);
      while (p < xml.length && isSpace(xml[p])) {
        p++;
      }
      if (p >= xml.length || xml[p] != '=') continue;
      p++;
      while (p < xml.length && isSpace(xml[p])) {
        p++;
      }
      final quote = xml[p++];
      final vs = p;
      while (p < xml.length && xml[p] != quote) {
        p++;
      }
      final value = xml.substring(vs, p);
      if (p < xml.length) p++;
      if (isStudent && attr == 'Name') stdout.write('${decode(value)}\n');
    }
  }
}

void main() {
  stdout.encoding = utf8;
  printNames(xmlText);
}
