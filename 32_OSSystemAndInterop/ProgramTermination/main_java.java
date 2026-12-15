// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Cleanup is a shutdown hook; System.exit(0) runs it (Runtime.halt would skip it), so the line after exit never prints.
public class Main {
    public static void main(String[] args) {
        boolean problem = true;
        Runtime.getRuntime().addShutdownHook(new Thread(() -> System.out.println("Cleanup: exit handler ran")));
        System.out.println("The program is running");
        if (problem) {
            System.out.println("A problem occurred: exiting early with status 0");
            System.exit(0);
        }
        System.out.println("This line won't be printed");
    }
}
