fun main(args: Array<String>) {
    println("This program is named ${args[0]}.")
    for (i in 1 until args.size) {
        println("the argument #$i is ${args[i]}")
    }
}