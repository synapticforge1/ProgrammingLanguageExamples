// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Vector;

public class Main {
  private static final Map<Character, Character> mapping;
  private int total, elements, textonyms, max_found;
  private String filename, mappingResult;
  private Vector<String> max_strings;
  private Map<String, Vector<String>> values;

  static {
    mapping = new HashMap<Character, Character>();
    mapping.put('A', '2'); mapping.put('B', '2'); mapping.put('C', '2');
    mapping.put('D', '3'); mapping.put('E', '3'); mapping.put('F', '3');
    mapping.put('G', '4'); mapping.put('H', '4'); mapping.put('I', '4');
    mapping.put('J', '5'); mapping.put('K', '5'); mapping.put('L', '5');
    mapping.put('M', '6'); mapping.put('N', '6'); mapping.put('O', '6');
    mapping.put('P', '7'); mapping.put('Q', '7'); mapping.put('R', '7'); mapping.put('S', '7');
    mapping.put('T', '8'); mapping.put('U', '8'); mapping.put('V', '8');
    mapping.put('W', '9'); mapping.put('X', '9'); mapping.put('Y', '9'); mapping.put('Z', '9');
  }

  public Main(String filename) {
    this.filename = filename;
    this.total = this.elements = this.textonyms = this.max_found = 0;
    this.values = new HashMap<String, Vector<String>>();
    this.max_strings = new Vector<String>();
    return;
  }

  public void add(String line) {
    String mapping = "";
    total++;
    if (!get_mapping(line)) {
      return;
    }
    mapping = mappingResult;
    if (values.get(mapping) == null) {
      values.put(mapping, new Vector<String>());
    }

    int num_strings;
    num_strings = values.get(mapping).size();
    textonyms += num_strings == 1 ? 1 : 0;
    elements++;
    if (num_strings > max_found) {
      max_strings.clear();
      max_strings.add(mapping);
      max_found = num_strings;
    }
    else if (num_strings == max_found) {
      max_strings.add(mapping);
    }
    values.get(mapping).add(line);
    return;
  }

  public void results() {
    System.out.printf("Read %d words from '%s'%n", total, filename);
    System.out.printf("%nThere are %d words in %s which can be represented by the Textonyms mapping.%n", elements,
        filename);
    System.out.printf("They require %d digit combinations to represent them.%n", values.size());
    System.out.printf("%d digit combinations represent Textonyms.%n", textonyms);
    System.out.printf("%nThe numbers mapping to the most words map to %d words each:%n", max_found + 1);
    List<String> keys = new ArrayList<String>(max_strings);
    java.util.Collections.sort(keys);
    for (String key : keys) {
      System.out.printf("  %s maps to: %s%n", key, String.join(", ", values.get(key)));
    }
    return;
  }

  // one scripted move of the interactive part; false when the user ends the session
  public boolean move(String inp) {
    System.out.printf("%nType a number or a word to get the translation and textonyms: %s%n", inp);
    if (inp.isEmpty()) {
      System.out.println("Thank you");
      return false;
    }
    if (inp.chars().allMatch(c -> c >= '2' && c <= '9')) {
      Vector<String> match = values.get(inp);
      if (match == null) {
        System.out.printf("  Number %s has no textonyms in the dictionary.%n", inp);
      }
      else {
        System.out.printf("  Number %s has the following textonyms in the dictionary: %s%n", inp,
            String.join(", ", match));
      }
    }
    else if (get_mapping(inp) && inp.chars().allMatch(c -> c >= 'a' && c <= 'z')) {
      Vector<String> match = values.get(mappingResult);
      boolean inDict = match != null && match.contains(inp);
      System.out.printf("  Word %s is%s in the dictionary and is number %s with textonyms: %s%n", inp,
          inDict ? "" : "n't", mappingResult, match == null ? "" : String.join(", ", match));
    }
    else {
      System.out.printf("  I don't understand '%s'%n", inp);
    }
    return true;
  }

  private boolean get_mapping(String line) {
    mappingResult = line;
    StringBuilder mappingBuilder = new StringBuilder();
    for (char cc : line.toCharArray()) {
      if (cc >= 'a' && cc <= 'z' || cc >= 'A' && cc <= 'Z') {
        mappingBuilder.append(mapping.get(Character.toUpperCase(cc)));
      }
      else {
        return false;
      }
    }
    mappingResult = mappingBuilder.toString();
    return true;
  }

  public static void main(String[] args) throws IOException {
    String filename = "rsc/unixdict.txt";
    Main tc = new Main(filename);
    Path fp = Paths.get(filename);
    for (String word : Files.readString(fp, StandardCharsets.UTF_8).toLowerCase().split("\\s+")) {
      if (!word.isEmpty()) {
        tc.add(word);
      }
    }
    tc.results();
    for (String inp : Arrays.asList("269", "paw", "home", "12", "9999999999", "")) {
      if (!tc.move(inp)) {
        break;
      }
    }
    return;
  }
}
