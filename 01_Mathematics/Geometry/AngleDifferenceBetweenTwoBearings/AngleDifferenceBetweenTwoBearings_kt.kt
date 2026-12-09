fun deltaBearing(b1: Double, b2: Double): Double {
    return ((b2 - b1 + 540) % 360) - 180
}

val dataSet = listOf(
    listOf(20.0, 45.0),
    listOf(-45.0, 45.0),
    listOf(-85.0, 90.0),
    listOf(-95.0, 90.0),
    listOf(-45.0, 125.0),
    listOf(-45.0, 145.0),
    listOf(29.4803, -88.6381),
    listOf(-78.3251, -159.036),
    listOf(-70099.74233810938, 29840.67437876723),
    listOf(-165313.6666297357, 33693.9894517456),
    listOf(1174.8380510598456, -154146.66490124757),
    listOf(60175.77306795546, 42213.07192354373)
)

println(".${" b1 ".padStart(10, '-').padEnd(20, '-')}.${" b2 ".padStart(10, '-').padEnd(20, '-')}.${" db ".padStart(5, '-').padEnd(10, '-')}.")

for (d in dataSet) {
    println("|${d[0].toString().padStart(19)}|${d[1].toString().padStart(19)}|${"%.4f".format(deltaBearing(d[0], d[1])).padStart(10)}|")
}


