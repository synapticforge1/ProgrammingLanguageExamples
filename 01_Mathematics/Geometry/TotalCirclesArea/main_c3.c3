// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are printed with %.14g (14 significant digits), plus ".0" on a whole number.
import std::io;

struct Circle
{
    double x;
    double y;
    double r;
}

// %.14g also drops the trailing zeros; ".0" on a whole number (Python's repr)
fn String fmt(double x)
{
    String s = string::tformat("%.14g", x);
    foreach (c : s)
    {
        if (c == '.' || c == 'e') return s;
    }
    return string::tformat("%s.0", s);
}

// Van der Corput sequence, term n in the given base
fn double vdc(long n, int base)
{
    double v = 0.0;
    double denom = 1.0;
    while (n > 0)
    {
        denom *= (double)base;
        long rem = n % base;
        n /= base;
        v += (double)rem / denom;
    }
    return v;
}

fn void bounding_box(Circle* c, int n, double* minx, double* maxx, double* miny, double* maxy)
{
    *minx = 1e300;
    *miny = 1e300;
    *maxx = -1e300;
    *maxy = -1e300;
    for (int i = 0; i < n; i++)
    {
        if (c[i].x - c[i].r < *minx) *minx = c[i].x - c[i].r;
        if (c[i].x + c[i].r > *maxx) *maxx = c[i].x + c[i].r;
        if (c[i].y - c[i].r < *miny) *miny = c[i].y - c[i].r;
        if (c[i].y + c[i].r > *maxy) *maxy = c[i].y + c[i].r;
    }
}

fn bool circle_is_in_circle(Circle c1, Circle c2)
{
    double dx = c2.x - c1.x;
    double dy = c2.y - c1.y;
    return dx * dx + dy * dy <= (c1.r - c2.r) * (c1.r - c2.r);
}

fn int remove_covered_circles(Circle* c, int n)
{
    for (int i = 0; i < n; i++)
    {
        for (int j = n - 1; j > i; j--)
        {
            if (circle_is_in_circle(c[i], c[j]))
            {
                for (int k = j; k + 1 < n; k++) c[k] = c[k + 1];
                n--;
            }
        }
    }
    return n;
}

fn void main()
{
    Circle[25] circles = {
        { 1.6417233788, 1.6121789534, 0.0848270516 },
        { -1.4944608174, 1.2077959613, 1.1039549836 },
        { 0.6110294452, -0.6907087527, 0.9089162485 },
        { 0.3844862411, 0.2923344616, 0.2375743054 },
        { -0.2495892950, -0.3832854473, 1.0845181219 },
        { 1.7813504266, 1.6178237031, 0.8162655711 },
        { -0.1985249206, -0.8343333301, 0.0538864941 },
        { -1.7011985145, -0.1263820964, 0.4776976918 },
        { -0.4319462812, 1.4104420482, 0.7886291537 },
        { 0.2178372997, -0.9499557344, 0.0357871187 },
        { -0.6294854565, -1.3078893852, 0.7653357688 },
        { 1.7952608455, 0.6281269104, 0.2727652452 },
        { 1.4168575317, 1.0683357171, 1.1016025378 },
        { 1.4637371396, 0.9463877418, 1.1846214562 },
        { -0.5263668798, 1.7315156631, 1.4428514068 },
        { -1.2197352481, 0.9144146579, 1.0727263474 },
        { -0.1389358881, 0.1092805780, 0.7350208828 },
        { 1.5293954595, 0.0030278255, 1.2472867347 },
        { -0.5258728625, 1.3782633069, 1.3495508831 },
        { -0.1403562064, 0.2437382535, 1.3804956588 },
        { 0.8055826339, -0.0482092025, 0.3327165165 },
        { -0.6311979224, 0.7184578971, 0.2491045282 },
        { 1.4685857879, -0.8347049536, 1.3670667538 },
        { -0.6855727502, 1.6465021616, 1.0593087096 },
        { 0.0152957411, 0.0638919221, 0.9771215985 }
    };
    int n = 25;

    // insertion sort, largest radius first (stable)
    for (int i = 1; i < n; i++)
    {
        Circle key = circles[i];
        int j = i - 1;
        while (j >= 0 && circles[j].r < key.r)
        {
            circles[j + 1] = circles[j];
            j--;
        }
        circles[j + 1] = key;
    }

    double minx;
    double maxx;
    double miny;
    double maxy;
    io::printfn("Originally %d circles", n);
    bounding_box(&circles, n, &minx, &maxx, &miny, &maxy);
    io::printfn("Bounding box: (%s, %s, %s, %s)", fmt(minx), fmt(maxx), fmt(miny), fmt(maxy));
    n = remove_covered_circles(&circles, n);
    io::printfn("  down to %d  due to some being wholly covered by others", n);

    bounding_box(&circles, n, &minx, &maxx, &miny, &maxy);
    Circle[25] circles2;
    for (int i = 0; i < n; i++)
    {
        circles2[i] = { circles[i].x - minx, circles[i].y - miny, circles[i].r * circles[i].r };
    }
    double scalex = maxx - minx;
    double scaley = maxy - miny;
    long pcount = 0;
    long inside = 0;
    String last = "";

    while (true)
    {
        pcount++;
        double px = vdc(pcount - 1, 2) * scalex;
        double py = vdc(pcount - 1, 3) * scaley;
        for (int k = 0; k < n; k++)
        {
            double dx = px - circles2[k].x;
            double dy = py - circles2[k].y;
            if (dx * dx + dy * dy <= circles2[k].r)
            {
                inside++;
                break;
            }
        }
        if (pcount % 100000 == 0)
        {
            double area = ((double)inside / (double)pcount) * scalex * scaley;
            String num = string::tformat("%d", pcount);
            String pad = "";
            for (usz p = num.len; p < 8; p++) pad = string::tformat("%s ", pad);
            io::printfn("Points: %s%s, Area estimate: %s", pad, num, fmt(area));
            String cur = string::format(mem, "%.4f", area);
            if (cur == last) break;
            last = cur;
        }
    }

    io::printfn("The value has settled to %s", last);
}
