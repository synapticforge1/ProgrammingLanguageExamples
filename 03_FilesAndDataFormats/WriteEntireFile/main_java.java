// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_java/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;

public final class Main {

	// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
	static void removeWork(Path dir) throws IOException, InterruptedException {
		for (int i = 0; i < 50 && Files.exists(dir); i++) {
			try {
				Files.deleteIfExists(dir.resolve("filename.txt"));
				Files.deleteIfExists(dir);
			} catch (IOException e) {
				Thread.sleep(20);
			}
		}
		if (Files.exists(dir)) throw new IOException("cannot remove " + dir);
	}

	public static void main(String[] aArgs) throws IOException, InterruptedException {
		Path dir = Path.of("work_java");
		removeWork(dir);
		Files.createDirectories(dir);
		String filePath = "work_java/filename.txt";

		String contents = "Old content, longer than the new text.";
		Files.write(Path.of(filePath), contents.getBytes(), StandardOpenOption.CREATE);
		System.out.println("wrote filename.txt (" + Files.size(Path.of(filePath)) + " bytes)");

		contents = "Sample text.";
		Files.write(Path.of(filePath), contents.getBytes(), StandardOpenOption.CREATE,
				StandardOpenOption.TRUNCATE_EXISTING);
		System.out.println("overwrote filename.txt (" + Files.size(Path.of(filePath)) + " bytes)");

		System.out.println("read back: " + Files.readString(Path.of(filePath)));

		removeWork(dir);
	}

}
