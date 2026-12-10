// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added. See ATTRIBUTION.md.
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;

public class Main {
  public static int[] countLetters(String filename) throws IOException{
    int[] freqs = new int[26];
    try(BufferedReader in = new BufferedReader(new FileReader(filename))){
      String line;
      while((line = in.readLine()) != null){
        line = line.toUpperCase();
        for(char ch:line.toCharArray()){
          if(ch >= 'A' && ch <= 'Z'){
            freqs[ch - 'A']++;
          }
        }
      }
    }
    return freqs;
  }

  public static void main(String[] args) throws IOException{
    int[] freqs = countLetters("rsc/unixdict.txt");
    for (int i = 0; i < freqs.length; i++) {
      System.out.println((char) ('a' + i) + "=" + freqs[i]);
    }
  }
}
