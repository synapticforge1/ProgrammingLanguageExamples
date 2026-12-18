// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to work in work_java/ and skip the root (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import java.io.File;
import java.io.IOException;

public class Main {
    static void removeAll(File f) {
        File[] kids = f.listFiles();
        if (kids != null) for (File k : kids) removeAll(k);
        f.delete();
    }

    // Windows can briefly hold a deleted file, so removal retries.
    static void removeWork(File work) throws InterruptedException {
        for (int i = 0; i < 50; i++) {
            removeAll(work);
            if (!work.exists()) return;
            Thread.sleep(20);
        }
    }

    public static void main(String[] args) throws InterruptedException {
        File work = new File("work_java");
        removeWork(work);
        work.mkdir();
        try {
            if (new File(work, "docs").mkdir())
                System.out.println("docs successfully created");
            if (new File(work, "output.txt").createNewFile())
                System.out.println("output.txt successfully created");
        } catch (IOException e) {
            System.err.println(e.getMessage());
        }
        System.out.println("Filesystem root skipped (D82): creating files there needs administrator rights");
        removeWork(work);
    }
}
