// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the file is work_kt/config.txt (temp file work_kt/temp_config.txt); uppercase() replaces the removed toUpperCase(); main copies rsc/config.txt into a fresh work_kt/ folder and prints the updated file back from there, then removes work_kt/ (D82; retries removal: Windows can briefly hold a deleted file).
// version 1.2.0

import java.io.File

class ConfigData(
    val favouriteFruit: String,
    val needsPeeling: Boolean,
    val seedsRemoved: Boolean,
    val numberOfBananas: Int,
    val numberOfStrawberries: Int
)

fun updateConfigFile(fileName: String, cData: ConfigData) {
    val inp = File(fileName)
    val lines = inp.readLines()
    val tempFileName = "work_kt/temp_config.txt"
    val out = File(tempFileName)
    val pw = out.printWriter()
    var hadFruit = false
    var hadPeeling = false
    var hadSeeds = false
    var hadBananas = false
    var hadStrawberries = false

    for (line in lines) {
        if (line.isEmpty() || line[0] == '#') {
            pw.println(line)
            continue
        }
        val ln = line.trimStart(';').trim(' ', '\t').uppercase()
        if (ln.isEmpty()) continue
        if (ln.take(14) == "FAVOURITEFRUIT") {
            if (hadFruit) continue
            hadFruit = true
            pw.println("FAVOURITEFRUIT ${cData.favouriteFruit}")
        }
        else if (ln.take(12) == "NEEDSPEELING") {
            if (hadPeeling) continue
            hadPeeling = true
            if (cData.needsPeeling)
                pw.println("NEEDSPEELING")
            else
                pw.println("; NEEDSPEELING")
        }
        else if (ln.take(12) == "SEEDSREMOVED") {
            if (hadSeeds) continue
            hadSeeds = true
            if (cData.seedsRemoved)
                pw.println("SEEDSREMOVED")
            else
                pw.println("; SEEDSREMOVED")
        }
        else if(ln.take(15) == "NUMBEROFBANANAS") {
            if (hadBananas) continue
            hadBananas = true
            pw.println("NUMBEROFBANANAS ${cData.numberOfBananas}")
        }
        else if(ln.take(20) == "NUMBEROFSTRAWBERRIES") {
            if (hadStrawberries) continue
            hadStrawberries = true
            pw.println("NUMBEROFSTRAWBERRIES ${cData.numberOfStrawberries}")
        }
    }

    if (!hadFruit) {
        pw.println("FAVOURITEFRUIT ${cData.favouriteFruit}")
    }

    if (!hadPeeling) {
        if (cData.needsPeeling)
            pw.println("NEEDSPEELING")
        else
            pw.println("; NEEDSPEELING")
    }

    if (!hadSeeds) {
        if (cData.seedsRemoved)
            pw.println("SEEDSREMOVED")
        else
            pw.println("; SEEDSREMOVED")
    }

    if (!hadBananas) {
       pw.println("NUMBEROFBANANAS ${cData.numberOfBananas}")
    }

    if (!hadStrawberries) {
       pw.println("NUMBEROFSTRAWBERRIES ${cData.numberOfStrawberries}")
    }

    pw.close()
    inp.delete()
    out.renameTo(inp)
}

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
fun removeWork() {
    val dir = File("work_kt")
    repeat(50) {
        dir.deleteRecursively()
        if (!dir.exists()) return
        Thread.sleep(20)
    }
    if (!dir.deleteRecursively() && dir.exists()) throw RuntimeException("cannot remove work_kt")
}

fun main(args: Array<String>) {
    removeWork()
    File("work_kt").mkdirs()
    val fileName = "work_kt/config.txt"
    File("rsc/config.txt").copyTo(File(fileName))
    val cData = ConfigData("banana", false, true, 1024, 62000)
    updateConfigFile(fileName, cData)
    print(File(fileName).readText())
    removeWork()
}
