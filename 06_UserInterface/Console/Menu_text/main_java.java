// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the menu layout, the Exit item and the loop follow main_py.py (same output in every language).
import java.util.*;

public class Main {
    static Scanner sc = new Scanner(System.in);

    public static String select(List<String> list, String prompt){
        if(list.size() == 0) return "";
        String ret = null;
        do{
            System.out.print("\n   M E N U\n\n");
            for(int i=0;i<list.size();i++){
                System.out.print((i + 1) + ": "+list.get(i) + "\n");
            }
            System.out.print("\n" + prompt + " 1 - " + list.size() + " : ");
            System.out.flush();
            if(!sc.hasNextLine()) return "Exit";
            String line = sc.nextLine().trim();
            try {
                int index = Integer.parseInt(line);
                if(index >= 1 && index <= list.size()){
                    ret = list.get(index - 1);
                }
            } catch (NumberFormatException e) {
            }
        }while(ret == null);
        return ret;
    }

    public static void main(String[] args) {
        List<String> items = Arrays.asList("fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit");
        while (true) {
            String choice = select(items, "Enter your choice");
            if (choice.equals("Exit")) {
                System.out.print("\nGoodbye!\n");
                break;
            }
            System.out.print("\nYou chose : " + choice + "\n");
        }
        System.out.flush();
    }
}
