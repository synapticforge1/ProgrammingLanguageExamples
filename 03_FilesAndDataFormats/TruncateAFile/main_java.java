// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class, the error checks and the shared test data added. See ATTRIBUTION.md.
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.channels.FileChannel;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;

public class Main {
   static void truncFile(String fileName, long newSize) throws IOException {
      if (!new File(fileName).isFile()) {
         System.out.println("File not found");
         return;
      }
      //turn on "append" so it doesn't clear the file
      FileChannel outChan = new FileOutputStream(fileName, true).getChannel();
      if (newSize >= outChan.size()) {
         outChan.close();
         System.out.println("Requested file size isn't less than existing size");
         return;
      }
      outChan.truncate(newSize);
      outChan.close();
      System.out.println("Truncated test.txt to " + newSize + " bytes");
   }

   // retries removal (Windows can briefly hold a deleted file)
   static void removeWork(Path work) throws IOException, InterruptedException {
      for (int i = 0; i < 50; i++) {
         try {
            Files.deleteIfExists(work.resolve("test.txt"));
            Files.deleteIfExists(work);
         } catch (IOException e) {
            // still held: try again
         }
         if (Files.notExists(work)) return;
         Thread.sleep(20);
      }
      Files.deleteIfExists(work.resolve("test.txt"));
      Files.deleteIfExists(work);
   }

   public static void main(String[] args) throws IOException, InterruptedException {
      Path work = Path.of("work_java");
      removeWork(work);
      Files.createDirectories(work);
      Path path = work.resolve("test.txt");
      Files.copy(Path.of("rsc/test.txt"), path, StandardCopyOption.REPLACE_EXISTING);
      System.out.println("before: test.txt has " + Files.size(path) + " bytes");
      truncFile(path.toString(), 10);
      System.out.println("after: test.txt has " + Files.size(path) + " bytes: " + Files.readString(path));
      truncFile(path.toString(), 10);
      truncFile(work.resolve("missing.txt").toString(), 5);
      removeWork(work);
   }
}
