# Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (show prints the shared format; the objects are created and printed in main). See ATTRIBUTION.md.
using Printf

mutable struct Point
	x::Float64
	y::Float64
end

Base.show(io::IO, p::Point) = @printf(io, "<Point x: %f y: %f>", p.x, p.y)

getx(p::Point) = p.x
gety(p::Point) = p.y

setx(p::Point, x) = (p.x = x)
sety(p::Point, y) = (p.y = y)

mutable struct Circle
	x::Float64
	y::Float64
	r::Float64
end

getx(c::Circle) = c.x
gety(c::Circle) = c.y
getr(c::Circle) = c.r

setx(c::Circle, x) = (c.x = x)
sety(c::Circle, y) = (c.y = y)
setr(c::Circle, r) = (c.r = r)

Base.show(io::IO, c::Circle) = @printf(io, "<Circle x: %f y: %f radius: %f>", c.x, c.y, c.r)

# the polymorphic print: the method is chosen by the type of the argument
for q in (Point(0, 0), Point(3, 4), Point(0, 4), Point(3, 0),
          Circle(0, 0, 1), Circle(3, 4, 1), Circle(3, 4, 7), Circle(0, 0, 10), Circle(127, 0, 1))
    println(q)
end
p = Point(1.25, 3.87)
println(p)
setx(p, 10.81)
println(p)
c = Circle(getx(p), gety(p), 21.4)
println(c)
setx(c, 1.0)
println(c)
