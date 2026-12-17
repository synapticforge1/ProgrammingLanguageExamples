// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the menu layout, the Exit item and the loop follow main_py.py (same output in every language).
using System;
using System.Collections.Generic;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
List<string> menu_items = new List<string>() { "fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit" };
while (true)
{
    string choice = PrintMenu(menu_items);
    if (choice == "Exit")
    {
        Console.Write("\nGoodbye!\n");
        break;
    }
    Console.Write("\nYou chose : " + choice + "\n");
}

static string PrintMenu(List<string> items)
{
    if (items.Count == 0)
        return "";

    string input = "";
    int i = -1;
    do
    {
        Console.Write("\n   M E N U\n\n");
        for (int j = 0; j < items.Count; j++)
            Console.Write("{0}: {1}\n", j + 1, items[j]);

        Console.Write("\nEnter your choice 1 - {0} : ", items.Count);
        input = Console.ReadLine();
        if (input == null)
            return "Exit";

    } while (!int.TryParse(input, out i) || i > items.Count || i < 1);
    return items[i - 1];
}
