// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to walk the fixture tree rsc/music and print the matches as sorted relative paths. See ATTRIBUTION.md.
import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class Main {
    static final List<String> found = new ArrayList<>();

    public static void main(String[] args) {
        File root = new File("rsc/music");
        walkin(root, "");
        Collections.sort(found);
        for (String s : found) {
            System.out.println(s);
        }
    }

    /**
     * Recursive function to descend into the directory tree and find all the files
     * that end with ".mp3"
     * @param dir A file object defining the top directory
     **/
    public static void walkin(File dir, String rel) {
        String pattern = ".mp3";

        File listFile[] = dir.listFiles();
        if (listFile != null) {
            for (int i=0; i<listFile.length; i++) {
                String name = rel.isEmpty() ? listFile[i].getName() : rel + "/" + listFile[i].getName();
                if (listFile[i].isDirectory()) {
                    walkin(listFile[i], name);
                } else {
                    if (listFile[i].getName().endsWith(pattern)) {
                        found.add(name);
                    }
                }
            }
        }
    }
}
