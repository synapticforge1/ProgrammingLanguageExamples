// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to close itself after about a second and print the check lines (D67). See ATTRIBUTION.md.
import javax.swing.JFrame
import javax.swing.SwingUtilities

fun main(args : Array<String>) {
    val w = JFrame("Hello").apply {
        setSize(800, 600)
        defaultCloseOperation = JFrame.EXIT_ON_CLOSE
        isVisible = true
    }
    println("Window created: " + w.title)
    System.out.flush()

    Thread.sleep(1000)

    SwingUtilities.invokeAndWait { w.dispose() }   // what closing the window does
    println(if (w.isDisplayable) "Window still open" else "Window closed")
    System.exit(0)
}
