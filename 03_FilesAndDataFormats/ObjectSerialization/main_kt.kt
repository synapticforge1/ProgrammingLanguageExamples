// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (Person is "Cletus") and to work in work_kt/objects.dat (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import java.io.*

open class Entity(val name: String = "Entity"): Serializable {
    override fun toString() = name

    companion object {
        val serialVersionUID = 3504465751164822571L
    }
}

class Person(name: String = "Cletus"): Entity(name), Serializable {
    companion object {
        val serialVersionUID = -9170445713373959735L
    }
}

// Windows can briefly hold a deleted file, so removal retries.
fun removeWork(work: File) {
    for (i in 0 until 50) {
        work.deleteRecursively()
        if (!work.exists()) return
        Thread.sleep(20)
    }
}

fun main(args: Array<String>) {
    val instance1 = Person()
    println(instance1)

    val instance2 = Entity()
    println(instance2)

    val work = File("work_kt")
    removeWork(work)
    work.mkdir()

    // serialize
    try {
        val out = ObjectOutputStream(FileOutputStream("work_kt/objects.dat"))
        out.writeObject(instance1)
        out.writeObject(instance2)
        out.close()
        println("Serialized...")
    }
    catch (e: IOException) {
        println("Error occurred whilst serializing")
        System.exit(1)
    }

    // deserialize 
    try {
        // Warning (security): loading Java objects can run code of any class the program can reach. Only load files that this program wrote itself.
        val inp = ObjectInputStream(FileInputStream("work_kt/objects.dat"))
        val readObject1 = inp.readObject()
        val readObject2 = inp.readObject()
        inp.close()
        println("Unserialized...")
        println(readObject1)
        println(readObject2)        
    }
    catch (e: IOException) {
        println("Error occurred whilst deserializing")
        System.exit(1)
    }
    catch (e: ClassNotFoundException) {
        println("Unknown class for deserialized object")
        System.exit(1)
    }
    removeWork(work)
}
