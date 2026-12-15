// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Transliterated from main_go.go (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function wrap(text: string, lineWidth: i32): string {
  const words = text.split(" ");
  let wrapped = words[0];
  let spaceLeft = lineWidth - words[0].length;
  for (let i = 1; i < words.length; i++) {
    const word = words[i];
    if (word.length + 1 > spaceLeft) {
      wrapped += "\n" + word;
      spaceLeft = lineWidth - word.length;
    } else {
      wrapped += " " + word;
      spaceLeft -= 1 + word.length;
    }
  }
  return wrapped;
}

const txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour.";

console.log(wrap(txt, 75));
console.log("");
console.log(wrap(txt, 45));
console.log("");
console.log(wrap(txt, 85));
