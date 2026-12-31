// Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
// Transliterated from main_py.py (Rosetta Code has no C3 solution), with the determinant written out as the 2D formula of the RC C solution (the same value as numpy's 3x3 one for these inputs). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A triangle is six numbers: x1, y1, x2, y2, x3, y3. The eight cases are those of main_py.py; each prints the result, then the expected result.
import std::io;

alias Tri = double[6];

fn double det2D(Tri t)
{
    return t[0] * (t[3] - t[5]) + t[2] * (t[5] - t[1]) + t[4] * (t[1] - t[3]);
}

// Triangles must be expressed anti-clockwise: swap the 2nd and 3rd points when allowed, else fail
fn bool checkTriWinding(Tri* t, bool allowReversed)
{
    if (det2D(*t) < 0.0)
    {
        if (!allowReversed) { return false; }
        double x = (*t)[2];
        double y = (*t)[3];
        (*t)[2] = (*t)[4];
        (*t)[3] = (*t)[5];
        (*t)[4] = x;
        (*t)[5] = y;
    }
    return true;
}

// Points on the boundary are considered as colliding when onBoundary, else they are not
fn bool chkEdge(Tri t, double eps, bool onBoundary)
{
    if (onBoundary) { return det2D(t) < eps; }
    return det2D(t) <= eps;
}

fn bool triTri2D(Tri a1, Tri a2, double eps, bool allowReversed, bool onBoundary)
{
    Tri t1 = a1;
    Tri t2 = a2;
    if (!checkTriWinding(&t1, allowReversed) || !checkTriWinding(&t2, allowReversed)) { return false; }

    // For each edge E of one triangle, if all points of the other lie on the external side of E the triangles do not collide.
    Tri[2] firsts = { t1, t2 };
    Tri[2] seconds = { t2, t1 };
    for (int p = 0; p < 2; p++)
    {
        Tri a = firsts[p];
        Tri b = seconds[p];
        for (int i = 0; i < 3; i++)
        {
            int j = (i + 1) % 3;
            bool all = true;
            for (int k = 0; k < 3; k++)
            {
                Tri e = { a[2 * i], a[2 * i + 1], a[2 * j], a[2 * j + 1], b[2 * k], b[2 * k + 1] };
                if (!chkEdge(e, eps, onBoundary)) { all = false; }
            }
            if (all) { return false; }
        }
    }
    return true;
}

fn String str(bool b)
{
    if (b) { return "True"; }
    return "False";
}

fn void show(bool got, bool expected)
{
    io::printfn("%s %s", str(got), str(expected));
}

fn void main()
{
    show(triTri2D({ 0, 0, 5, 0, 0, 5 }, { 0, 0, 5, 0, 0, 6 }, 0.0, false, true), true);
    show(triTri2D({ 0, 0, 0, 5, 5, 0 }, { 0, 0, 0, 6, 5, 0 }, 0.0, true, true), true);
    show(triTri2D({ 0, 0, 5, 0, 0, 5 }, { -10, 0, -5, 0, -1, 6 }, 0.0, false, true), false);
    show(triTri2D({ 0, 0, 5, 0, 2.5, 5 }, { 0, 4, 2.5, -1, 5, 4 }, 0.0, false, true), true);
    show(triTri2D({ 0, 0, 1, 1, 0, 2 }, { 2, 1, 3, 0, 3, 2 }, 0.0, false, true), false);
    show(triTri2D({ 0, 0, 1, 1, 0, 2 }, { 2, 1, 3, -2, 3, 4 }, 0.0, false, true), false);
    // Barely touching
    show(triTri2D({ 0, 0, 1, 0, 0, 1 }, { 1, 0, 2, 0, 1, 1 }, 0.0, false, true), true);
    show(triTri2D({ 0, 0, 1, 0, 0, 1 }, { 1, 0, 2, 0, 1, 1 }, 0.0, false, false), false);
}
