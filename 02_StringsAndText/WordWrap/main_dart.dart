// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String wrap(String text, int lineWidth) {
  final words = text.split(' ');
  final sb = StringBuffer(words[0]);
  var spaceLeft = lineWidth - words[0].length;
  for (final word in words.skip(1)) {
    if (word.length + 1 > spaceLeft) {
      sb.write('\n$word');
      spaceLeft = lineWidth - word.length;
    } else {
      sb.write(' $word');
      spaceLeft -= 1 + word.length;
    }
  }
  return sb.toString();
}

void main() {
  const txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour.";
  print(wrap(txt, 75));
  print('');
  print(wrap(txt, 45));
  print('');
  print(wrap(txt, 85));
}
