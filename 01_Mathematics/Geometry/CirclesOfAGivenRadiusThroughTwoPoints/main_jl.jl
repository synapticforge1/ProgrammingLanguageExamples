# Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; its status texts are now the error texts of main_py, the order of the checks follows main_py and the diameter case gives two equal circles; each value rounded to 14 significant digits with @sprintf %.14g, D74). See ATTRIBUTION.md.
using Printf

struct Point2D
    x::Float64
    y::Float64
end

struct Circle
    c::Point2D
    r::Float64
    Circle(a::Point2D, z = 0.0) = new(a, z)
end

# %.14g, plus ".0" on a whole number (Python's repr)
function fmt(x)
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

""" Create a translation matrix that translates by vector v = [dx, dy] """
function tformtranslate(v)
    dx, dy = v[1], v[2]
    return [1.0 0.0 dx;
            0.0 1.0 dy;
            0.0 0.0 1.0]
end

""" Create a rotation matrix that rotates by the given angle (in radians) """
function tformrotate(angle)
    c = cos(angle)
    s = sin(angle)
    return [c -s 0.0;
            s  c 0.0;
            0.0 0.0 1.0]
end

function circlepoints(a::Point2D, b::Point2D, r::Float64)
    cp = Circle[]
    r == 0 && return (cp, "radius of zero")
    a == b && return (cp, "coincident points gives infinite number of Circles")
    ca = Complex(a.x, a.y)
    cb = Complex(b.x, b.y)
    d = (ca + cb) / 2
    tfd = tformtranslate([real(d), imag(d)])
    tfr = tformrotate(angle(cb-ca))
    tfm = tfd * tfr
    u = abs(cb - ca) / 2
    r - u > -5eps(r) || return (cp, "separation of points > diameter")
    if r - u < 5eps(r)
        # Use homogeneous coordinates: [x, y, 1]
        transformed = tfm * [0.0, 0.0, 1.0]
        push!(cp, Circle(Point2D(transformed[1], transformed[2]), r))
        push!(cp, Circle(Point2D(transformed[1], transformed[2]), r))
        return (cp, "")
    end
    v = sqrt(r^2 - u^2)
    for w in [v, -v]
        # Use homogeneous coordinates: [x, y, 1]
        transformed = tfm * [0.0, w, 1.0]
        push!(cp, Circle(Point2D(transformed[1], transformed[2]), r))
    end
    return (cp, "")
end

const tp = [
    Point2D(0.1234, 0.9876),
    Point2D(0.0000, 2.0000),
    Point2D(0.1234, 0.9876),
    Point2D(0.1234, 0.9876),
    Point2D(0.1234, 0.9876)]

const tq = [
    Point2D(0.8765, 0.2345),
    Point2D(0.0000, 0.0000),
    Point2D(0.1234, 0.9876),
    Point2D(0.8765, 0.2345),
    Point2D(0.1234, 0.9876)]

const tr = [2.0, 1.0, 2.0, 0.5, 0.0]

for i in eachindex(tp)
    p = tp[i]
    q = tq[i]
    r = tr[i]
    (cp, rstatus) = circlepoints(p, q, r)
    println("Through points:")
    println("  Pt(x=", fmt(p.x), ", y=", fmt(p.y), "),")
    println("  Pt(x=", fmt(q.x), ", y=", fmt(q.y), ")")
    @printf("  and radius %f\n", r)
    println("You can construct the following circles:")
    if isempty(cp)
        println("  ERROR: ", rstatus)
    else
        for k in cp
            ctr = k.c
            println("  Circle(x=", fmt(ctr.x), ", y=", fmt(ctr.y), ", r=", fmt(abs(k.r)), ")")
        end
    end
    println()
end
