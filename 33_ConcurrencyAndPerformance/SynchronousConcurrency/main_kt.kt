// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (the count is taken before join, which would deadlock). See ATTRIBUTION.md.
import java.util.concurrent.SynchronousQueue
import kotlin.concurrent.thread
import java.io.File

const val EOT = "\u0004"  // end of transmission

fun main() {
    val queue = SynchronousQueue<String>()

    val work = thread {
        var count = 0

        while (true) {
             val line = queue.take()
             if (line == EOT) {
                queue.put(count.toString())
                break
             }
             println(line)
             count++
        }
    }

    File("rsc/input.txt").forEachLine { line -> queue.put(line) }
    queue.put(EOT)

    val count = queue.take().toInt()
    work.join()
    println("Printed $count lines.")
}
