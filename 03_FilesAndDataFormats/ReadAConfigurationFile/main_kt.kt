// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: reads rsc/rosetta.conf, keeps insertion order, splits the family on "," (the RC code split on " , "), reads SEEDSREMOVED, prints like main_py.py.
import java.io.PrintStream
import java.nio.charset.StandardCharsets
import java.nio.file.Files
import java.nio.file.Paths

data class Configuration(val map: Map<String, Any?>) {
    val fullName: String by map
    val favoriteFruit: String by map
    val needsPeeling: Boolean by map
    val seedsRemoved: String by map
    val otherFamily: List<String> by map
}

fun main(args: Array<String>) {
    System.setOut(PrintStream(System.out, true, "UTF-8"))
    val lines = Files.readAllLines(Paths.get("rsc/rosetta.conf"), StandardCharsets.UTF_8)
    val keyValuePairs = lines.map{ it.trim() }
            .filterNot { it.isEmpty() }
            .filterNot(::commentedOut)
            .map(::toKeyValuePair)

    val configurationMap = linkedMapOf<String, Any>("needsPeeling" to true)
    for (pair in keyValuePairs) {
        val (key, value) = pair
        when (key) {
            "FULLNAME"       -> configurationMap.put("fullName", value)
            "FAVOURITEFRUIT" -> configurationMap.put("favoriteFruit", value)
            "NEEDSPEELING"   -> configurationMap.put("needsPeeling", value.lowercase() == "true")
            "SEEDSREMOVED"   -> configurationMap.put("seedsRemoved", value)
            "OTHERFAMILY"    -> configurationMap.put("otherFamily", value.split(",").map { it.trim() })
            else             -> println("Encountered unexpected key $key=$value")
        }
    }
    val configuration = Configuration(configurationMap)
    val titles = mapOf("fullName" to "Full Name", "favoriteFruit" to "Favorite Fruit", "needsPeeling" to "Needs Peeling",
        "seedsRemoved" to "Seeds Removed", "otherFamily" to "Other Family")
    for ((key, value) in configuration.map) {
        println("${titles[key]}:")
        println(if (value is List<*>) value.joinToString(", ", "[", "]") { "'$it'" } else value)
        println()
    }
}

private fun commentedOut(line: String) = line.startsWith("#") || line.startsWith(";")

private fun toKeyValuePair(line: String) = line.split(Regex(" "), 2).let {
    Pair(it[0], if (it.size == 1) "" else it[1])
}
