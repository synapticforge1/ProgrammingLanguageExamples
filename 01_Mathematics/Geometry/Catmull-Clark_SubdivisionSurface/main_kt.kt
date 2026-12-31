// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode

// 14 significant digits, an exact tie going to the even digit (D74); Double.toString is the shortest form
fun fmt(x: Double): String =
    if (x == 0.0) "0.0" else BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN)).toDouble().toString()

class Mesh(val p: Array<DoubleArray>, val f: Array<IntArray>)

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
fun subdivide(m: Mesh): Mesh {
    val np = m.p.size
    val nf = m.f.size

    // face point: average of the face's points
    val fp = Array(nf) { DoubleArray(3) }
    for (f in 0 until nf)
        for (j in 0 until 3) {
            var s = 0.0
            for (k in 0 until 4) s += m.p[m.f[f][k]][j]
            fp[f][j] = s / 4
        }

    // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    val keys = IntArray(4 * nf)
    var nk = 0
    for (f in 0 until nf)
        for (k in 0 until 4) {
            val a = m.f[f][k]
            val b = m.f[f][(k + 1) % 4]
            keys[nk++] = (minOf(a, b) * 1000 + maxOf(a, b)) * 1000 + f
        }
    keys.sort()
    val elo = IntArray(nk)
    val ehi = IntArray(nk)
    val ef1 = IntArray(nk)
    val ef2 = IntArray(nk)
    val ec = Array(nk) { DoubleArray(3) }
    val ep = Array(nk) { DoubleArray(3) }
    var ne = 0
    var i = 0
    while (i < nk) {
        elo[ne] = keys[i] / 1000000
        ehi[ne] = keys[i] / 1000 % 1000
        ef1[ne] = keys[i] % 1000
        if (i + 1 < nk && keys[i + 1] / 1000 == keys[i] / 1000) {
            ef2[ne] = keys[i + 1] % 1000
            i += 2
        } else {
            ef2[ne] = -1
            i += 1
        }
        val f2 = if (ef2[ne] < 0) ef1[ne] else ef2[ne]
        for (j in 0 until 3) {
            val s = m.p[elo[ne]][j] + m.p[ehi[ne]][j]
            ec[ne][j] = s / 2
            val t = fp[ef1[ne]][j] + fp[f2][j]
            val cfp = t / 2
            val u = ec[ne][j] + cfp
            ep[ne][j] = u / 2
        }
        ne++
    }

    // sums of the face points and of the edge centers around each point
    val tf = Array(np) { DoubleArray(3) }
    val te = Array(np) { DoubleArray(3) }
    val cf = IntArray(np)
    val ce = IntArray(np)
    for (f in 0 until nf)
        for (k in 0 until 4) {
            val v = m.f[f][k]
            for (j in 0 until 3) tf[v][j] = tf[v][j] + fp[f][j]
            cf[v]++
        }
    for (e in 0 until ne)
        for (v in intArrayOf(elo[e], ehi[e])) {
            for (j in 0 until 3) te[v][j] = te[v][j] + ec[e][j]
            ce[v]++
        }

    // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    val newP = Array(np + nf + ne) { DoubleArray(3) }
    for (v in 0 until np) {
        val n = cf[v].toDouble()
        val m1 = (n - 3.0) / n
        val m2 = 1.0 / n
        val m3 = 2.0 / n
        for (j in 0 until 3) {
            val afp = tf[v][j] / cf[v]
            val ame = te[v][j] / ce[v]
            val p1 = m.p[v][j] * m1
            val p2 = afp * m2
            val p3 = ame * m3
            val p4 = p1 + p2
            newP[v][j] = p4 + p3
        }
    }
    for (f in 0 until nf) newP[np + f] = fp[f]
    for (e in 0 until ne) newP[np + nf + e] = ep[e]

    // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    val newF = Array(4 * nf) { IntArray(4) }
    for (f in 0 until nf) {
        val q = IntArray(4)
        val ed = IntArray(4)
        for (k in 0 until 4) {
            val a = m.f[f][k]
            val b = m.f[f][(k + 1) % 4]
            val lo = minOf(a, b)
            val hi = maxOf(a, b)
            q[k] = a
            ed[k] = -1
            for (e in 0 until ne)
                if (elo[e] == lo && ehi[e] == hi) { ed[k] = np + nf + e; break }
        }
        for (k in 0 until 4)
            newF[4 * f + k] = intArrayOf(q[k], ed[k], np + f, ed[(k + 3) % 4])
    }
    return Mesh(newP, newF)
}

fun main() {
    var m = Mesh(
        arrayOf(
            doubleArrayOf(-1.0, 1.0, 1.0), doubleArrayOf(-1.0, -1.0, 1.0), doubleArrayOf(1.0, -1.0, 1.0), doubleArrayOf(1.0, 1.0, 1.0),
            doubleArrayOf(1.0, -1.0, -1.0), doubleArrayOf(1.0, 1.0, -1.0), doubleArrayOf(-1.0, -1.0, -1.0), doubleArrayOf(-1.0, 1.0, -1.0)
        ),
        arrayOf(
            intArrayOf(0, 1, 2, 3), intArrayOf(3, 2, 4, 5), intArrayOf(5, 4, 6, 7),
            intArrayOf(7, 0, 3, 5), intArrayOf(7, 6, 1, 0), intArrayOf(6, 1, 2, 4)
        )
    )
    val out = StringBuilder()
    out.append("Catmull-Clark subdivision of a cube, 2 iterations\n")
    for (i in 0 until 2) {
        m = subdivide(m)
        out.append("iteration ${i + 1}: ${m.p.size} points, ${m.f.size} faces\n")
    }
    out.append("points\n")
    for (i in m.p.indices)
        out.append("$i ${fmt(m.p[i][0])} ${fmt(m.p[i][1])} ${fmt(m.p[i][2])}\n")
    out.append("faces\n")
    for (i in m.f.indices)
        out.append("$i ${m.f[i][0]} ${m.f[i][1]} ${m.f[i][2]} ${m.f[i][3]}\n")
    print(out)
}
