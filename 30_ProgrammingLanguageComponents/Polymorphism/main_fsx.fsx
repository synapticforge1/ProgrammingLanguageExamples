// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data (printing, the objects built in the script, mutable coordinates). See ATTRIBUTION.md.
open System.Globalization

type Printable =
  abstract member Print : unit -> unit

type Point(?x, ?y) =
  member val x = defaultArg x 0.0 with get, set
  member val y = defaultArg y 0.0 with get, set
  interface Printable with
     member t.Print() = printfn "%s" (System.String.Format(CultureInfo.InvariantCulture, "<Point x: {0:F6} y: {1:F6}>", t.x, t.y))

type Circle(?center, ?radius) =
  member t.center : Point = defaultArg center (new Point())
  member t.radius = defaultArg radius 1.0
  interface Printable with
    member t.Print() =
      printfn "%s" (System.String.Format(CultureInfo.InvariantCulture, "<Circle x: {0:F6} y: {1:F6} radius: {2:F6}>", t.center.x, t.center.y, t.radius))

let list : Printable list = [
  new Point() :> Printable; new Point(3.0, 4.0); new Point(y = 4.0); new Point(x = 3.0)
  new Circle(); new Circle(new Point(3.0, 4.0)); new Circle(new Point(3.0, 4.0), 7.0)
  new Circle(radius = 10.0); new Circle(new Point(x = 127.0))
]
for q in list do q.Print()
let p = new Point(1.25, 3.87)
(p :> Printable).Print()
p.x <- 10.81
(p :> Printable).Print()
let c = new Circle(new Point(p.x, p.y), 21.4)
(c :> Printable).Print()
c.center.x <- 1.0
(c :> Printable).Print()
