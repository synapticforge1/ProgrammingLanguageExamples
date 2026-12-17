// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Scanner;

public class Main {
    public static void main(String[] args) throws Exception {
        Scanner s = new Scanner(System.in);
        System.out.print("Enter a Number: ");
        int i;
        try {
            i = Integer.parseInt(s.nextLine().trim());
        } catch (NumberFormatException e) {
            System.out.print("Error: Please enter a valid integer for the number.\n");
            return;
        }
        System.out.print("Enter a String: ");
        String str = s.nextLine();
        System.out.print("\n--- Results ---\nYour input:\n " + i + " " + str + "\n");
    }
}
