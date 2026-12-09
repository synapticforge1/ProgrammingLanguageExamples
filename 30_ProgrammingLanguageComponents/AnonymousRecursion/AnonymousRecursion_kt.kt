fun fib(n: Long): Long? {
    fun actualFib(n: Long): Long {
        return if (n < 2) n else actualFib(n - 1) + actualFib(n - 2)
    }
    return if (n < 0) null else actualFib(n)
}

fun main() {
    println("Fib(-1) = ${fib(-1)}")
    println("Fib(0) = ${fib(0)}")
    println("Fib(1) = ${fib(1)}")
    println("Fib(2) = ${fib(2)}")
    println("Fib(3) = ${fib(3)}")
    println("Fib(4) = ${fib(4)}")
    println("Fib(5) = ${fib(5)}")
    println("Fib(10) = ${fib(10)}")
}