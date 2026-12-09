// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class City(val name: String, val pop: Double)

val cities = listOf(
    City("Lagos", 21.0),
    City("Cairo", 15.2),
    City("Kinshasa-Brazzaville", 11.3),
    City("Greater Johannesburg", 7.55),
    City("Mogadishu", 5.85),
    City("Khartoum-Omdurman", 4.98),
    City("Dar Es Salaam", 4.7),
    City("Alexandria", 4.58),
    City("Abidjan", 4.4),
    City("Casablanca", 3.98)
)

fun main() {
    val index = cities.indexOfFirst { it.name == "Dar Es Salaam" }
    println(index)
    val name = cities.first { it.pop < 5.0 }.name
    println(name)
    val pop = cities.first { it.name[0] == 'A' }.pop
    println(pop)
}
