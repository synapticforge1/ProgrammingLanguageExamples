// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC overloads for a known character or substring took m+1 characters; they take m here.
public class Main {
    public static String Substring(String str, int n, int m){
        return str.substring(n, n+m);
    }
    public static String Substring(String str, int n){
        return str.substring(n);
    }
    public static String Substring(String str){
        return str.substring(0, str.length()-1);
    }
    public static String Substring(String str, char c, int m){
        return str.substring(str.indexOf(c), str.indexOf(c)+m);
    }
    public static String Substring(String str, String sub, int m){
        return str.substring(str.indexOf(sub), str.indexOf(sub)+m);
    }

    public static void main(String[] args) {
        String s = "abcdefgh";
        int n = 2, m = 3;
        System.out.println(Substring(s, n - 1, m));
        System.out.println(Substring(s, n - 1));
        System.out.println(Substring(s));
        System.out.println(Substring(s, 'd', m));
        System.out.println(Substring(s, "cd", m));
    }
}
