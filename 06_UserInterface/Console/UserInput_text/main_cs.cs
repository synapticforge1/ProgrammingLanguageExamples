// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

namespace C_Sharp_Console {

    class example {

        static void Main() {
            string word;
            int num;

            Console.Write("Enter a Number: ");
            if (!int.TryParse(Console.ReadLine()?.Trim(), out num)) {
                Console.Write("Error: Please enter a valid integer for the number.\n");
                return;
            }
            Console.Write("Enter a String: ");
            word = Console.ReadLine() ?? "";
            Console.Write("\n--- Results ---\nYour input:\n " + num + " " + word + "\n");
        }
    }
}
