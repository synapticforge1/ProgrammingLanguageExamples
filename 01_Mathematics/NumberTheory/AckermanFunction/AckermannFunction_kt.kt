fun ack(m: Int, n: Int): Int {
    if (m == 0) return n + 1
    else if (n == 0) return ack(m - 1, 1)
    else return ack(m - 1, ack(m, n - 1))}
fun main() {
    for (m in 0..4) {
        for (n in 0 until 5 - m) {
            println("A($m, $n) = ${ack(m, n)}")}}}