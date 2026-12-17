// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for a test run (D67: the same Swing library, with the controls in one frame that the program fills, reads back and closes itself instead of a blocking JOptionPane input dialog). See ATTRIBUTION.md.
import java.io.PrintStream
import javax.swing.*

fun main() {
    val out = PrintStream(System.out, true, "UTF-8")
    val frame = JFrame("Insert values")
    frame.layout = null
    frame.setBounds(100, 100, 360, 180)
    val stringLabel = JLabel("Enter a String").apply { setBounds(10, 10, 110, 24) }
    val stringField = JTextField().apply { setBounds(130, 10, 200, 24) }
    val numberLabel = JLabel("Enter 75000").apply { setBounds(10, 46, 110, 24) }
    val numberField = JSpinner(SpinnerNumberModel(0, 0, 80000, 1)).apply { setBounds(130, 46, 200, 24) }
    val ok = JButton("Ok").apply { setBounds(130, 86, 80, 28) }
    for (c in listOf(stringLabel, stringField, numberLabel, numberField, ok)) frame.add(c)
    SwingUtilities.invokeAndWait { frame.isVisible = true }
    out.println("Window created")

    // The program fills the controls itself (no human at the keyboard).
    SwingUtilities.invokeAndWait {
        stringField.text = "Hello, World"
        numberField.value = 75000
    }

    // Keep the window on screen for about one second.
    Thread.sleep(1000)

    // Read the controls back.
    var string = ""
    var number = 0
    SwingUtilities.invokeAndWait {
        string = stringField.text
        number = numberField.value as Int
    }
    out.println("String entered: $string")
    out.println("Integer entered: $number")

    SwingUtilities.invokeAndWait { frame.dispose() }
    out.println("Window closed")
}
