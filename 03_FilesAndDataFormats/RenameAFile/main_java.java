// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_java/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so its rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Stream;

public final class Main {

	static void removeAll(Path p) throws IOException {
		if (Files.exists(p)) {
			try (Stream<Path> walk = Files.walk(p)) {
				for (Path q : (Iterable<Path>) walk.sorted(Comparator.reverseOrder())::iterator) {
					Files.delete(q);
				}
			}
		}
	}

	// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
	static void removeWork(Path p) throws IOException {
		for (int attempt = 0; attempt < 50; attempt++) {
			try { removeAll(p); } catch (IOException e) { }
			if (!Files.exists(p)) return;
			try { Thread.sleep(20); } catch (InterruptedException ie) { }
		}
		throw new IOException("cannot remove " + p);
	}

	public static void main(String[] args) throws IOException {
		Path work = Path.of("work_java");
		removeWork(work);
		Files.createDirectories(work.resolve("docs"));
		Files.copy(Path.of("docs", "input.txt"), work.resolve("docs").resolve("input.txt"));

		// shown names, then the names inside the work folder
		List<String> shown  = List.of("docs/input.txt", "docs");
		List<String> target = List.of("docs/output.txt", "mydocs");
		for ( int i = 0; i < shown.size(); i++ ) {
			for (int attempt = 0; ; attempt++) {
				try {
					Files.move(work.resolve(shown.get(i)), work.resolve(target.get(i)));
					break;
				} catch (IOException e) {
					if (attempt >= 100) throw e;
					try { Thread.sleep(20); } catch (InterruptedException ie) { }
				}
			}
			System.out.println( Files.exists(work.resolve(target.get(i))) ?
				"Renamed " + shown.get(i) + " to " + target.get(i) :
				"Unable to rename file: " + shown.get(i));
		}
		System.out.println("mydocs/output.txt exists: " + Files.exists(work.resolve("mydocs/output.txt")));
		removeWork(work);
		System.out.println("Filesystem root: skipped (needs administrator rights)");
	}

}
