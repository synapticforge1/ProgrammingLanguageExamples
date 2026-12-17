# Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no classes: an object is a record that holds its data and a print closure, so ($o.print | do $in $o) calls the
# method of whichever kind of object it is. Nu keeps no state in closures, so setting x returns a changed copy.
def f6 [v: float] { $v | into string --decimals 6 }

def new-point [x: float, y: float] {
    {
        x: $x, y: $y,
        print: {|o| print $"<Point x: (f6 $o.x) y: (f6 $o.y)>" }
    }
}

def new-circle [x: float, y: float, r: float] {
    {
        x: $x, y: $y, radius: $r,
        print: {|o| print $"<Circle x: (f6 $o.x) y: (f6 $o.y) radius: (f6 $o.radius)>" }
    }
}

def show [o: record] { do $o.print $o }

[
    (new-point 0.0 0.0) (new-point 3.0 4.0) (new-point 0.0 4.0) (new-point 3.0 0.0)
    (new-circle 0.0 0.0 1.0) (new-circle 3.0 4.0 1.0) (new-circle 3.0 4.0 7.0)
    (new-circle 0.0 0.0 10.0) (new-circle 127.0 0.0 1.0)
] | each {|o| show $o } | ignore

mut p = (new-point 1.25 3.87)
show $p
$p = ($p | update x 10.81)
show $p
mut c = (new-circle $p.x $p.y 21.4)
show $c
$c = ($c | update x 1.0)
show $c
