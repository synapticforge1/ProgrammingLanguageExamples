// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Swing window with a JMenuBar; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.awt.Dimension
import javax.swing.JFrame
import javax.swing.JMenu
import javax.swing.JMenuBar
import javax.swing.JMenuItem
import javax.swing.SwingUtilities

fun main() {
    val labels = listOf("1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit")
    var chosen = ""
    lateinit var frame: JFrame
    lateinit var menu: JMenu
    SwingUtilities.invokeAndWait {
        frame = JFrame("M E N U")
        frame.defaultCloseOperation = JFrame.DISPOSE_ON_CLOSE
        frame.size = Dimension(500, 450)
        frame.setLocation(100, 100)
        val bar = JMenuBar()
        menu = JMenu("M E N U")
        for (label in labels) {
            val item = JMenuItem(label)
            item.addActionListener { chosen = item.text }
            menu.add(item)
        }
        bar.add(menu)
        frame.jMenuBar = bar
        frame.isVisible = true
    }
    println("Window created: ${frame.title}")

    println("Menu items: ${menu.itemCount}")
    for (i in 0 until menu.itemCount) println(menu.getItem(i).text)

    // choose item 3 as the user would: click it
    SwingUtilities.invokeAndWait { menu.getItem(2).doClick() }
    println("Menu item invoked: ${chosen.substring(0, 1)}")
    println("You chose : ${chosen.substring(3)}")

    Thread.sleep(1000)
    SwingUtilities.invokeAndWait { frame.dispose() }
    println(if (frame.isDisplayable) "Window open" else "Window closed")
}
