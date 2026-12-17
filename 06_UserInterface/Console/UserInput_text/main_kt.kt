// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// version 1.1

fun main(args: Array<String>) {
    print("Enter a Number: ")
    val number = readLine()?.trim()?.toIntOrNull()
    if (number == null) {
        print("Error: Please enter a valid integer for the number.\n")
        return
    }
    print("Enter a String: ")
    val s = readLine() ?: ""
    print("\n--- Results ---\nYour input:\n $number $s\n")
}
