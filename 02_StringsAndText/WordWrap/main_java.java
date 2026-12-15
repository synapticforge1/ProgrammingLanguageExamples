// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (words are split on single spaces, so the double space after a period is kept, as in Python's textwrap). See ATTRIBUTION.md.
public class Main
{
    static String minNumLinesWrap(String text, int lineWidth)
    {
        StringBuilder out = new StringBuilder();
        String[] words = text.split(" ");
        int spaceLeft = lineWidth;
        int spaceWidth = 1;
        boolean first = true;
        for (String word : words)
        {
            if (first)
            {
                out.append(word);
                spaceLeft = lineWidth - word.length();
                first = false;
            }
            else if ((word.length() + spaceWidth) > spaceLeft)
            {
                out.append("\n").append(word);
                spaceLeft = lineWidth - word.length();
            }
            else
            {
                out.append(" ").append(word);
                spaceLeft -= (word.length() + spaceWidth);
            }
        }
        return out.toString();
    }

    public static void main(String[] args)
    {
        String txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, "
            + "and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are "
            + "expanded and other whitespace characters converted to space.  See TextWrapper class for "
            + "available keyword args to customize wrapping behaviour.";
        System.out.println(minNumLinesWrap(txt, 75));
        System.out.println();
        System.out.println(minNumLinesWrap(txt, 45));
        System.out.println();
        System.out.println(minNumLinesWrap(txt, 85));
    }
}
