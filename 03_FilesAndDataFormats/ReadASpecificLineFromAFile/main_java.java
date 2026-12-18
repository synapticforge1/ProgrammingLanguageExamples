// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the class is Main, the file is rsc/input.txt, and the messages are the shared ones.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class Main {

	public static void main(String[] aArgs) throws IOException {
		String fileName = "rsc/input.txt";
		Path filePath = Path.of(fileName);

		String seventhLine = Files.lines(filePath).skip(6).findFirst().orElse(ERROR_TOO_FEW_LINES);

		String messageToUser = seventhLine.isBlank() ? ERROR_EMPTY_LINE
				: seventhLine == ERROR_TOO_FEW_LINES ? seventhLine : "The seventh line is : " + seventhLine.trim();
		System.out.println(messageToUser);
	}

	private static final String ERROR_TOO_FEW_LINES = "There are fewer than 7 lines in the file";
	private static final String ERROR_EMPTY_LINE = "The seventh line is empty";

}
