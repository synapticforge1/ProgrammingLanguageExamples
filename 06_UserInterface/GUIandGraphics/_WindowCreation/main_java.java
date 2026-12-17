// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to close itself after about a second and print the check lines (D67). See ATTRIBUTION.md.
import javax.swing.JFrame;
import javax.swing.SwingUtilities;

public class Main {
     public static void main(String[] args) throws Exception {
         JFrame w = new JFrame("Hello");
         w.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
         w.setSize(800,600);
         w.setVisible(true);
         System.out.println("Window created: " + w.getTitle());
         System.out.flush();

         Thread.sleep(1000);

         SwingUtilities.invokeAndWait(w::dispose);   // what closing the window does
         System.out.println(w.isDisplayable() ? "Window still open" : "Window closed");
         System.exit(0);
     }
}
