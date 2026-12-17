// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Based on the Rosetta Code Java solution (GFDL 1.3), its Color enum trimmed to the codes used, adapted to the shared output. See ATTRIBUTION.md.
// D65: raw ANSI codes. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
public class Main {

  public static void main(String[] args) {
    System.out.print(Color.RED + "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic" + Color.RESET + "\n");
    System.out.print(Color.BLUE_BACKGROUND + "" + Color.YELLOW + "What a cute console!" + Color.RESET + "\n");
    System.out.print("This is an " + Color.BOLD + "important" + Color.NOT_BOLD + " word" + Color.RESET + "\n");
    System.out.print(Color.YELLOW + "Rosetta Code!" + Color.RESET + "\n");
    System.out.print(Color.CYAN + "Rosetta Code!" + Color.RESET + "\n");
    System.out.print(Color.GREEN + "Rosetta Code!" + Color.RESET + "\n");
    System.out.print(Color.MAGENTA + "Rosetta Code!" + Color.RESET + "\n");
    System.out.print(Color.YELLOW_BACKGROUND + "" + Color.BLUE + Color.BOLD + " ".repeat(40) + " == Good Bye!" + Color.RESET + "\n");
    System.out.flush();
  }

  private enum Color {
      // Restore original background and text colours
      RESET("\033[0m"),

      // Text colours
      RED("\033[31m"),
      GREEN("\033[32m"),
      YELLOW("\033[33m"),
      BLUE("\033[34m"),
      MAGENTA("\033[35m"),
      CYAN("\033[36m"),

      // Weight
      BOLD("\033[1m"),
      NOT_BOLD("\033[22m"),

      // Background colours
      YELLOW_BACKGROUND("\033[43m"),
      BLUE_BACKGROUND("\033[44m");

      private Color(String aCode) {
          code = aCode;
      }

      @Override
      public String toString() {
          return code;
      }

      private final String code;
  }

}
