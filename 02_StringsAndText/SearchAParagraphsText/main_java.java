// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public class Main {

	public static void main(String[] args) throws IOException {	
		Path filePath = Path.of("rsc/Traceback.txt");
		String fileContents = Files.readString(filePath, StandardCharsets.UTF_8).replace("\r\n", "\n");
	    String[] paragraphs = fileContents.split(PARAGRAPH_SEPARATOR);
	    for ( String paragraph : paragraphs ) {
	    	if ( paragraph.contains("SystemError") ) {
	    		int index = paragraph.indexOf("Traceback (most recent call last):");
	    		if ( index >= 0 ) {
	            	System.out.println(paragraph.substring(index));
	            	System.out.println("----------------");
	            }
    		}
	    }
	}
	
	private static final String PARAGRAPH_SEPARATOR = "\n\n";

}
