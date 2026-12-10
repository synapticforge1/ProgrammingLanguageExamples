// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Collections
import java.util.stream.IntStream

object WheelController {
    private val IS_NUMBER = "[0-9]".toRegex()
    private const val TWENTY = 20
    private var wheelMap = mutableMapOf<String, WheelModel>()

    private fun advance(wheel: String) {
        val w = wheelMap[wheel]
        if (w!!.list[w.position].matches(IS_NUMBER)) {
            w.printThePosition()
        } else {
            val wheelName = w.list[w.position]
            advance(wheelName)
        }
        w.advanceThePosition()
    }

    private fun run(group: String) {
        println("Intersecting Number Wheel group:\n  $group")
        print("  Generates:\n   ")
        IntStream.rangeClosed(1, TWENTY)
            .forEach { advance("A") }
        println(" ...\n")
        wheelMap.clear()
    }

    fun start() {
        wheelMap["A"] = WheelModel("1", "2", "3")
        run("A: 1 2 3")
        wheelMap["A"] = WheelModel("1", "B", "2")
        wheelMap["B"] = WheelModel("3", "4")
        run("A: 1 B 2; B: 3 4")
        wheelMap["A"] = WheelModel("1", "D", "D")
        wheelMap["D"] = WheelModel("6", "7", "8")
        run("A: 1 D D; D: 6 7 8")
        wheelMap["A"] = WheelModel("1", "B", "C")
        wheelMap["B"] = WheelModel("3", "4")
        wheelMap["C"] = WheelModel("5", "B")
        run("A: 1 B C; B: 3 4; C: 5 B")
    }
}

internal class WheelModel(vararg values: String?) {
    var list = mutableListOf<String>()
    var position: Int
    private var endPosition: Int

    override fun toString(): String {
        return list.toString()
    }

    fun advanceThePosition() {
        if (position == endPosition) {
            position = INITIAL // new beginning
        } else {
            position++ // advance position
        }
    }

    fun printThePosition() {
        print(" ${list[position]}")
    }

    companion object {
        private const val INITIAL = 0
    }

    init {
        Collections.addAll<String>(list, *values)
        position = INITIAL
        endPosition = list.size - 1
    }
}

fun main() = WheelController.start()
