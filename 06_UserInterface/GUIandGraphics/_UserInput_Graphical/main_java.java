// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated for a test run (D67: the same Swing library, with the controls in one frame that the program fills, reads back and closes itself instead of two blocking JOptionPane input dialogs). See ATTRIBUTION.md.
import javax.swing.*;
import java.io.PrintStream;

public class Main {
    public static void main(String[] args) throws Exception {
        PrintStream out = new PrintStream(System.out, true, "UTF-8");
        JFrame frame = new JFrame("Insert values");
        frame.setLayout(null);
        frame.setBounds(100, 100, 360, 180);
        JLabel stringLabel = new JLabel("Enter a String");
        stringLabel.setBounds(10, 10, 110, 24);
        JTextField stringField = new JTextField();
        stringField.setBounds(130, 10, 200, 24);
        JLabel numberLabel = new JLabel("Enter an Integer");
        numberLabel.setBounds(10, 46, 110, 24);
        JSpinner numberField = new JSpinner(new SpinnerNumberModel(0, 0, 80000, 1));
        numberField.setBounds(130, 46, 200, 24);
        JButton ok = new JButton("Ok");
        ok.setBounds(130, 86, 80, 28);
        frame.add(stringLabel);
        frame.add(stringField);
        frame.add(numberLabel);
        frame.add(numberField);
        frame.add(ok);
        SwingUtilities.invokeAndWait(() -> frame.setVisible(true));
        out.println("Window created");

        // The program fills the controls itself (no human at the keyboard).
        SwingUtilities.invokeAndWait(() -> {
            stringField.setText("Hello, World");
            numberField.setValue(75000);
        });

        // Keep the window on screen for about one second.
        Thread.sleep(1000);

        // Read the controls back.
        String[] string = new String[1];
        int[] number = new int[1];
        SwingUtilities.invokeAndWait(() -> {
            string[0] = stringField.getText();
            number[0] = (Integer) numberField.getValue();
        });
        out.println("String entered: " + string[0]);
        out.println("Integer entered: " + number[0]);

        SwingUtilities.invokeAndWait(frame::dispose);
        out.println("Window closed");
    }
}
