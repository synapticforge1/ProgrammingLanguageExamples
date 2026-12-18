// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (street field 50 wide, two records, labelled printing) and to work in work_java/ (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import java.io.File;
import java.io.IOException;
import java.io.PrintStream;
import java.nio.ByteBuffer;
import java.nio.channels.FileChannel;
import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;

public final class Main {

	// Windows can briefly hold a deleted file, so removal retries.
	static void removeAll(File f) {
		File[] kids = f.listFiles();
		if (kids != null) for (File k : kids) removeAll(k);
		f.delete();
	}

	static void removeWork(File work) throws Exception {
		for (int i = 0; i < 50; i++) {
			removeAll(work);
			if (!work.exists()) return;
			Thread.sleep(20);
		}
		throw new IOException("cannot remove work_java");
	}

	public static void main(String[] args) throws Exception {
		PrintStream out = new PrintStream(System.out, true, "UTF-8");
		Address[] addresses = new Address[] {
			new Address("FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"),
			new Address("The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500")
		};

		File work = new File("work_java");
		removeWork(work);
		work.mkdir();
		Path path = Path.of("work_java/addresses.dat");
		FileChannel fileChannel = FileChannel.open(path, StandardOpenOption.CREATE,
														 StandardOpenOption.READ, 
														 StandardOpenOption.WRITE);			
		for ( int i = 0; i < addresses.length; i++ ) {
			byte[] data = addresses[i].addressRecord().getBytes();
		    ByteBuffer writeBuffer = ByteBuffer.wrap(data);
		    fileChannel.position(i * Address.RECORD_LENGTH);
		    while ( writeBuffer.hasRemaining() ) {
		        fileChannel.write(writeBuffer);
		    }			
		}
		
		for ( int i = addresses.length - 1; i >= 0; i-- ) {
			fileChannel.position(i * Address.RECORD_LENGTH);
			ByteBuffer readBuffer = ByteBuffer.allocate(Address.RECORD_LENGTH);
			fileChannel.read(readBuffer);
			String r = new String(readBuffer.array(), StandardCharsets.UTF_8);
			out.println("Id       : " + (i + 1));
			out.println("Name     : " + r.substring(0, 30).stripTrailing());
			out.println("Street   : " + r.substring(30, 80).stripTrailing());
			out.println("City     : " + r.substring(80, 95).stripTrailing());
			out.println("State    : " + r.substring(95, 100).stripTrailing());
			out.println("Zip Code : " + r.substring(100, 110).stripTrailing());
			out.println();
		}
		
		fileChannel.close();
		removeWork(work);
	}
	
}

final class Address {
	
	public Address(String aName, String aStreet, String aCity, String aState, String aZipCode) {
		name = aName; street = aStreet; city = aCity; state = aState; zipCode = aZipCode;
	}
	
	public String addressRecord() {
		String record = "";
		record += String.format("%-30s", name);
		record += String.format("%-50s", street);
		record += String.format("%-15s", city);
		record += String.format("%-5s", state);
		record += String.format("%-10s", zipCode);
		return record;		
	}
	
	public static final int RECORD_LENGTH = 30 + 50 + 15 + 5 + 10;
	
	private String name, street, city, state, zipCode;
	
}
