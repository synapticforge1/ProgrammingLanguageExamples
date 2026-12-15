// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String _commentstripper(String txt, List<String> delim) {
  // Strips first nest of block comments
  final deliml = delim[0], delimr = delim[1];
  var out = '';
  if (txt.contains(deliml)) {
    var indx = txt.indexOf(deliml);
    out += txt.substring(0, indx);
    txt = txt.substring(indx + deliml.length);
    txt = _commentstripper(txt, delim);
    if (!txt.contains(delimr)) {
      throw StateError('Cannot find closing comment delimiter in $txt');
    }
    indx = txt.indexOf(delimr);
    out += txt.substring(indx + delimr.length);
  } else {
    out = txt;
  }
  return out;
}

String commentstripper(String txt, [List<String> delim = const ['/*', '*/']]) {
  // Strips nests of block comments
  final deliml = delim[0];
  while (txt.contains(deliml)) {
    txt = _commentstripper(txt, delim);
  }
  return txt;
}

void main() {
  print('\nNON-NESTED BLOCK COMMENT EXAMPLE:');
  var sample = [
    '  /**',
    '   * Some comments',
    '   * longer comments here that we can parse.',
    '   *',
    '   * Rahoo ',
    '   */',
    '   function subroutine() {',
    '    a = /* inline comment */ b + c ;',
    '   }',
    '   /*/ <-- tricky comments */',
    '',
    '   /**',
    '    * Another comment.',
    '    */',
    '    function something() {',
    '    }',
  ].join('\n');
  print(commentstripper(sample));

  print('\nNESTED BLOCK COMMENT EXAMPLE:');
  sample = [
    '  /**',
    '   * Some comments',
    '   * longer comments here that we can parse.',
    '   *',
    '   * Rahoo ',
    '   *//*',
    '   function subroutine() {',
    '    a = /* inline comment */ b + c ;',
    '   }',
    '   /*/ <-- tricky comments */',
    '   */',
    '   /**',
    '    * Another comment.',
    '    */',
    '    function something() {',
    '    }',
  ].join('\n');
  print(commentstripper(sample));
}
