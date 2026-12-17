// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_java.java (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swing (as the Rosetta Code Java solution); D67: the window closes itself after a second.
import java.awt.EventQueue
import java.awt.Frame
import javax.swing.JFrame
import javax.swing.JLabel
import javax.swing.border.EmptyBorder

class ControlledWindow(title: String) : JFrame(title) {
    init {
        rootPane.border = EmptyBorder(3, 3, 3, 3)
        defaultCloseOperation = DISPOSE_ON_CLOSE
        add(JLabel("I am the window under control."))
        setBounds(0, 0, 400, 300)
        isVisible = true
    }
}

lateinit var window: ControlledWindow

fun tf(b: Boolean) = if (b) "true" else "false"

// Run a step on the UI thread and give the window system a moment to settle
fun ui(step: () -> Unit) {
    EventQueue.invokeAndWait { step() }
    Thread.sleep(200)
}

fun minimized() = (window.extendedState and Frame.ICONIFIED) != 0
fun maximized() = (window.extendedState and Frame.MAXIMIZED_BOTH) == Frame.MAXIMIZED_BOTH

fun main() {
    ui { window = ControlledWindow("Universal Window Manager") }
    println("Window created: ${window.title}")

    ui { window.isVisible = false }
    println("Window hidden: visible=${tf(window.isVisible)}")

    ui { window.isVisible = true }
    println("Window shown: visible=${tf(window.isVisible)}")

    ui { window.state = Frame.ICONIFIED }
    println("Window minimized: minimized=${tf(minimized())}")

    ui { window.extendedState = Frame.NORMAL }
    println("Window restored: minimized=${tf(minimized())} maximized=${tf(maximized())}")

    ui { window.extendedState = Frame.MAXIMIZED_BOTH }
    println("Window maximized: maximized=${tf(maximized())}")

    ui { window.extendedState = Frame.NORMAL }
    println("Window restored: minimized=${tf(minimized())} maximized=${tf(maximized())}")

    ui { window.setLocation(100, 80) }
    println("Window moved: x=${window.x} y=${window.y}")

    ui { window.setBounds(window.x, window.y, 640, 480) }
    println("Window resized: width=${window.width} height=${window.height}")

    Thread.sleep(1000)

    ui { window.dispose() }
    println("Window closed: exists=${tf(window.isDisplayable)}")
    System.exit(0)
}
