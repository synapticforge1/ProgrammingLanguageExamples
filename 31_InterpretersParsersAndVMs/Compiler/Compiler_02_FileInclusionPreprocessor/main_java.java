// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no Java solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads args[0] or rsc/input.txt.
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Main {
  public static void main(String[] args) throws Exception {
    String input = Files.readString(Path.of(args.length > 0 ? args[0] : "rsc/input.txt"));
    Matcher m = Pattern.compile("(\\s)include\\(\"([^\"]+)\"\\)(\\s)").matcher(input);
    StringBuilder output = new StringBuilder();
    int last = 0;
    while (m.find()) {
      output.append(input, last, m.start());
      try {
        output.append(m.group(1)).append(Files.readString(Path.of(m.group(2)))).append(m.group(3));
      } catch (Exception y) {
        System.err.println("Warning: " + y);
        output.append(m.group());
      }
      last = m.end();
    }
    output.append(input.substring(last));
    System.out.print(output);
    System.out.flush();
  }
}
