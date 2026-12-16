// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added. See ATTRIBUTION.md.
// Interactive session (D54):
//    $JAVA_HOME/bin/jshell
//    | Welcome to JShell -- Version 20
//    | For an introduction type: /help
//    jshell> String f(String a, String b, String c) { return a + c + c + b; }
//    |  created method f(String,String,String)
//    jshell> f("Rosetta", "Code", ":")
//    $2 ==> "Rosetta::Code"
// This program runs the same definition and call as a file.

public class Main {
    public static void main(String[] args) {
        System.out.println(f("Rosetta", "Code", ":"));
    }

    public static String f(String a, String b, String c) {
        return a + c + c + b;
    }
}
