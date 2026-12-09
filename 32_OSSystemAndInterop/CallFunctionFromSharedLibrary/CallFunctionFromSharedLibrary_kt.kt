import java.lang.RuntimeException
import com.sun.jna.Library
import com.sun.jna.Native
import com.sun.jna.Platform

interface CLibrary : Library {
    fun add(num1: Int, num2: Int): Int
}

fun main() {
    val libName = if (Platform.isWindows()) "add" else "add.so"
    val lib = Native.load(libName, CLibrary::class.java)
    try {
        val result = lib.add(1, 2)
        println(result)
    } catch (e: RuntimeException) {
        e.printStackTrace()
    }
}


