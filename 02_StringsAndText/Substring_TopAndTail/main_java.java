// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
  public static void main( String[] args ){
    for ( String s : new String[] { "knights", "socks", "brooms" } ) {
      // select a specific substring to exclude the first and last characters
      System.out.println( "['" + s.substring( 1 ) + "', '" + s.substring( 0, s.length() - 1 )
          + "', '" + s.substring( 1, s.length() - 1 ) + "']" );
    }
  }
}
