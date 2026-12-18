// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared output (second solution, with the default temp folder instead of D:/). See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public final class Main {

    public static void main(String[] args) throws IOException  {
        // Create a temporary file in the default temporary directory.
        // We should use java.nio.file.Files instead of the old java.io.File, as it is more secure.
        // If the file cannot be created, it will throw an exception.
        Path temporaryFilePath = Files.createTempFile("example", ".tmp");

        // For uniqueness, the Java API will insert a random number between the given prefix
        // and the file extension.
        System.out.println("Temporary file created exclusively - Exists: " + Files.exists(temporaryFilePath));

        // ... write to file, read it back in, delete it ...
        Files.write(temporaryFilePath, "Hello, temporary file".getBytes(StandardCharsets.UTF_8));
        System.out.println("Wrote and read back: " + new String(Files.readAllBytes(temporaryFilePath), StandardCharsets.UTF_8));

        Files.delete(temporaryFilePath);
        System.out.println("Cleanup Check - Exists: " + Files.exists(temporaryFilePath));
    }

}
