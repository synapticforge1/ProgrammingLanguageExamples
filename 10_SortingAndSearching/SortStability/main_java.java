// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.Comparator;

public class Main {

  static void show(String title, String[] list) {
    System.out.println(title);
    for (String city : list) {
      System.out.println(city);
    }
  }

  public static void main(String[] args) {
    String[] cityList = { "UK London", "US New York", "US Birmingham", "UK Birmingham", };

    show("Original:", cityList);
    System.out.println();

    String[] cn = cityList.clone();

    // sort by city
    Arrays.sort(cn, new Comparator<String>() {
      public int compare(String lft, String rgt) {
        return lft.substring(3).compareTo(rgt.substring(3));
      }
    });

    show("When sorted by city:", cn);
    System.out.println();

    cn = cityList.clone();

    // sort by country
    Arrays.sort(cn, new Comparator<String>() {
      public int compare(String lft, String rgt) {
        return lft.substring(0, 2).compareTo(rgt.substring(0, 2));
      }
    });

    show("When sorted by country:", cn);
  }
}
