// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The class is Main (single-file launch). main copies rsc/input_original.txt into a fresh work_java/ folder (D82), prints, calls delete(file, 2, 3), prints again and cleans up. Retries removal (Windows can briefly hold a deleted file). printFile is new; printFile is new.
import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.FileWriter;
import java.nio.file.Files;
import java.nio.file.Path;

public class Main
{
	public static void main(String[] args) throws Exception
	{
		Path work = Path.of("work_java");
		removeWork(work);
		Files.createDirectories(work);
		//Enter name of the file here
		String filename="work_java/input.txt";
		Files.copy(Path.of("rsc/input_original.txt"), Path.of(filename));
		//Enter starting line here
		int startline=2;
		//Enter number of lines here.
		int numlines=3;
		
		Main now=new Main();
		now.printFile("input.txt",filename,"before removal");
		now.delete(filename,startline,numlines);
		now.printFile("input.txt",filename,"after removal of 3 lines starting from the second");
		removeWork(work);
	}
	// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
	static void removeWork(Path work) throws Exception
	{
		for (int i = 0; i < 50; i++)
		{
			try { Files.deleteIfExists(work.resolve("input.txt")); Files.deleteIfExists(work); } catch (Exception e) { }
			if (!Files.exists(work)) return;
			Thread.sleep(20);
		}
		throw new Exception("cannot remove " + work);
	}
	void printFile(String name, String filename, String message) throws Exception
	{
		System.out.println("\nContents of "+name+" "+message+":");
		BufferedReader br=new BufferedReader(new FileReader(filename));
		String line;
		while((line=br.readLine())!=null)
			System.out.println(line.strip());
		br.close();
	}
	void delete(String filename, int startline, int numlines)
	{
		try
		{
			BufferedReader br=new BufferedReader(new FileReader(filename));
			
			//String buffer to store contents of the file
			StringBuffer sb=new StringBuffer("");
			
			//Keep track of the line number
			int linenumber=1;
			String line;
			
			while((line=br.readLine())!=null)
			{
				//Store each valid line in the string buffer
				if(linenumber<startline||linenumber>=startline+numlines)
					sb.append(line+"\n");
				linenumber++;
			}
			if(startline+numlines>linenumber)
				System.out.println("End of file reached.");
			br.close();
			
			FileWriter fw=new FileWriter(new File(filename));
			//Write entire string buffer into the file
			fw.write(sb.toString());
			fw.close();
		}
		catch (Exception e)
		{
			System.out.println("Something went horribly wrong: "+e.getMessage());
		}
	}
}
