// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to walk rsc and print sorted names. See ATTRIBUTION.md.
import java.io.File;
import java.util.Arrays;

public class Main {
    public static void main(String[] args) {
        File dir = new File("rsc");

        String[] contents = dir.list();
        Arrays.sort(contents);
        for (String file : contents)
            if (file.endsWith(".mp3"))
                System.out.println(file);
    }
}
