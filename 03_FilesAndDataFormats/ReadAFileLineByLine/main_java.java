// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added and the shared file name. See ATTRIBUTION.md.
import java.io.BufferedReader;
import java.io.FileReader;

public class Main {
    public static void main(String[] args) {
        try (FileReader fr = new FileReader("rsc/input.txt"); BufferedReader br = new BufferedReader(fr)) {
            String line;
            while ((line = br.readLine()) != null) {
                System.out.println(line.strip());
            }
        }
        catch (Exception x) {
            x.printStackTrace();
        }
    }
}
