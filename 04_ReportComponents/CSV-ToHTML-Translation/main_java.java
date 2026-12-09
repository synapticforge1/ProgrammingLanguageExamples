// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated for the shared test data (fixed input instead of stdin, header row in THEAD, indented output, no quote escapes). See ATTRIBUTION.md.
public class Main {

   public static String escapeChars(String lineIn) {
      StringBuilder sb = new StringBuilder();
      int lineLength = lineIn.length();
      for (int i = 0; i < lineLength; i++) {
         char c = lineIn.charAt(i);
         switch (c) {
            case '&':
               sb.append("&amp;");
               break;
            case '<':
               sb.append("&lt;");
               break;
            case '>':
               sb.append("&gt;");
               break;
            default: sb.append(c);
         }
      }
      return sb.toString();
   }

   public static void tableRow(StringBuilder out, String tag, String[] columns) {
      out.append("    <TR>\n");
      for (int i = 0; i < columns.length; i++) {
         out.append("      <").append(tag).append(">");
         out.append(columns[i]);
         out.append("</").append(tag).append(">\n");
      }
      out.append("    </TR>\n");
   }

   public static void main(String[] args) {
      String csv = "Character,Speech\n"
         + "The multitude,The messiah! Show us the messiah!\n"
         + "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n"
         + "The multitude,Who are you?\n"
         + "Brians mother,I'm his mother; that's who!\n"
         + "The multitude,Behold his mother! Behold his mother!";

      StringBuilder out = new StringBuilder();
      out.append("<TABLE border=\"1\" summary=\"csv2html extra program output\">\n");
      out.append("  <THEAD bgcolor=\"yellow\">\n");
      String[] lines = csv.split("\n");
      for (int n = 0; n < lines.length; n++) {
         String[] columns = escapeChars(lines[n]).split(",");
         if (n == 0) {
            tableRow(out, "TH", columns);
         } else {
            if (n == 1) out.append("  </THEAD>\n  <TBODY bgcolor=\"orange\">\n");
            tableRow(out, "TD", columns);
         }
      }
      out.append("  </TBODY>\n</TABLE>\n");
      System.out.print(out);
   }
}
