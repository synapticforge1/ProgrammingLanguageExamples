// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py (shared test data and output). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
  final String text;
  final int level;
  final int parent;
  Node(this.text, this.level, this.parent);
}

class Outline {
  final nodes = <Node>[];
  var indent = "    ";

  static (String, String) splitLine(String line) {
    for (var i = 0; i < line.length; i++) {
      if (line[i] != ' ' && line[i] != '\t') return (line.substring(0, i), line.substring(i));
    }
    return (line, " ");
  }

  Outline(String text) {
    final lines = text.split("\n");
    for (final l in lines) {
      final blank = splitLine(l).$1;
      if (blank.isNotEmpty) {
        indent = blank;
        break;
      }
    }
    if (indent.contains(' ') && indent.contains('\t')) {
      throw "Mixed tabs and spaces are not allowed";
    }
    nodes.add(Node("", 0, -1));
    var parent = 0, prev = 0;
    for (var i = 0; i < lines.length; i++) {
      final (blank, content) = splitLine(lines[i]);
      final cur = blank.length ~/ indent.length;
      if (cur * indent.length != blank.length) throw "Invalid indentation on line $i";
      if (cur > prev) {
        parent = i;
      } else if (cur < prev) {
        parent = -1;
        for (var k = nodes.length - 1; k >= 0; k--) {
          if (nodes[k].level == cur) {
            parent = k;
            break;
          }
        }
      }
      prev = cur;
      nodes.add(Node(content, cur + 1, parent));
    }
  }

  // mode: 0 as given, 1 ascending, 2 descending
  void render(int node, int mode, StringBuffer out) {
    out.write(indent * nodes[node].level);
    out.write("${nodes[node].text}\n");
    final kids = [for (var i = 0; i < nodes.length; i++) if (nodes[i].parent == node) i];
    if (mode == 1) kids.sort((a, b) => nodes[a].text.compareTo(nodes[b].text));
    if (mode == 2) kids.sort((a, b) => nodes[b].text.compareTo(nodes[a].text));
    for (final k in kids) {
      render(k, mode, out);
    }
  }

  String str(int mode) {
    final b = StringBuffer();
    render(0, mode, b);
    return b.toString();
  }
}

void main() {
  final spaces = Outline("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
  final tabs = Outline("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon");
  print("Given the text containing spaces: ${spaces.str(0)}");
  print("The ascending sorted text is: ${spaces.str(1)}");
  print("The descending sorted text is: ${spaces.str(2)}");
  print("Given the text containing tabs: ${tabs.str(0)}");
  print("The ascending sorted text is: ${tabs.str(1)}");
  print("The descending sorted text is: ${tabs.str(2)}");

  print("Trying to parse the first bad outline:");
  try {
    Outline("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu");
  } catch (e) {
    print("Error: $e");
  }
  print("Trying to parse the second bad outline:");
  try {
    Outline("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
  } catch (e) {
    print("Error: $e");
  }
}
