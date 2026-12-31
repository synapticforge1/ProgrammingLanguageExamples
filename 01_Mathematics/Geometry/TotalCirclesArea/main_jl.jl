# Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
# Transliterated from main_py.py (the Rosetta Code Julia solution uses a different method and prints a different result, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Float output follows D74: the bounding box and each area estimate are printed with @sprintf %.14g (14 significant digits), plus ".0" on a whole number.
using Printf

struct Circle
    x::Float64
    y::Float64
    r::Float64
end

# %.14g, plus ".0" on a whole number (Python's repr)
function fmt(x)
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

# Van der Corput sequence, term n in the given base
function vdc(n::Int, base::Int)
    v = 0.0
    denom = 1.0
    while n > 0
        denom *= base
        rem = n % base
        n = n ÷ base
        v += rem / denom
    end
    return v
end

function bounding_box(cs)
    minx = Inf; maxx = -Inf; miny = Inf; maxy = -Inf
    for c in cs
        minx = min(minx, c.x - c.r)
        maxx = max(maxx, c.x + c.r)
        miny = min(miny, c.y - c.r)
        maxy = max(maxy, c.y + c.r)
    end
    return (minx, maxx, miny, maxy)
end

function circle_is_in_circle(c1, c2)
    dx = c2.x - c1.x
    dy = c2.y - c1.y
    return dx * dx + dy * dy <= (c1.r - c2.r) * (c1.r - c2.r)
end

function remove_covered_circles!(cs)
    i = 1
    while i <= length(cs)
        j = length(cs)
        while j > i
            if circle_is_in_circle(cs[i], cs[j])
                deleteat!(cs, j)
            end
            j -= 1
        end
        i += 1
    end
end

function main()
    circles = [
        Circle(1.6417233788, 1.6121789534, 0.0848270516),
        Circle(-1.4944608174, 1.2077959613, 1.1039549836),
        Circle(0.6110294452, -0.6907087527, 0.9089162485),
        Circle(0.3844862411, 0.2923344616, 0.2375743054),
        Circle(-0.2495892950, -0.3832854473, 1.0845181219),
        Circle(1.7813504266, 1.6178237031, 0.8162655711),
        Circle(-0.1985249206, -0.8343333301, 0.0538864941),
        Circle(-1.7011985145, -0.1263820964, 0.4776976918),
        Circle(-0.4319462812, 1.4104420482, 0.7886291537),
        Circle(0.2178372997, -0.9499557344, 0.0357871187),
        Circle(-0.6294854565, -1.3078893852, 0.7653357688),
        Circle(1.7952608455, 0.6281269104, 0.2727652452),
        Circle(1.4168575317, 1.0683357171, 1.1016025378),
        Circle(1.4637371396, 0.9463877418, 1.1846214562),
        Circle(-0.5263668798, 1.7315156631, 1.4428514068),
        Circle(-1.2197352481, 0.9144146579, 1.0727263474),
        Circle(-0.1389358881, 0.1092805780, 0.7350208828),
        Circle(1.5293954595, 0.0030278255, 1.2472867347),
        Circle(-0.5258728625, 1.3782633069, 1.3495508831),
        Circle(-0.1403562064, 0.2437382535, 1.3804956588),
        Circle(0.8055826339, -0.0482092025, 0.3327165165),
        Circle(-0.6311979224, 0.7184578971, 0.2491045282),
        Circle(1.4685857879, -0.8347049536, 1.3670667538),
        Circle(-0.6855727502, 1.6465021616, 1.0593087096),
        Circle(0.0152957411, 0.0638919221, 0.9771215985)
    ]
    sort!(circles, by = c -> c.r, rev = true)

    println("Originally ", length(circles), " circles")
    bb = bounding_box(circles)
    println("Bounding box: (", join(fmt.(bb), ", "), ")")
    remove_covered_circles!(circles)
    println("  down to ", length(circles), "  due to some being wholly covered by others")

    minx, maxx, miny, maxy = bounding_box(circles)
    circles2 = [Circle(c.x - minx, c.y - miny, c.r * c.r) for c in circles]
    scalex = maxx - minx
    scaley = maxy - miny
    pcount = 0
    inside = 0
    last = ""

    while true
        pcount += 1
        px = vdc(pcount - 1, 2) * scalex
        py = vdc(pcount - 1, 3) * scaley
        for c in circles2
            dx = px - c.x
            dy = py - c.y
            if dx * dx + dy * dy <= c.r
                inside += 1
                break
            end
        end
        if pcount % 100000 == 0
            area = (inside / pcount) * scalex * scaley
            @printf("Points: %8d, Area estimate: %s\n", pcount, fmt(area))
            cur = @sprintf("%.4f", area)
            if cur == last
                break
            end
            last = cur
        end
    end

    println("The value has settled to ", last)
end

main()
