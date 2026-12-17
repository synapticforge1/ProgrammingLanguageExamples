// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (print goes to console.log, toFixed(6) output, a Circle radius of 1 by default, the y default fixed). See ATTRIBUTION.md.
/* create new Point in one of these ways:
 *    var p = new Point(x,y);
 *    var p = new Point(a_point);
 * default value for x,y is 0
 */
function Point() {
    var arg1 = arguments[0];
    var arg2 = arguments[1];

    if (arg1 instanceof Point) {
        this.x = arg1.x;
        this.y = arg1.y;
    }
    else { 
        this.x = arg1 == null ? 0 : arg1;
        this.y = arg2 == null ? 0 : arg2;
    } 

    this.set_x = function(_x) {this.x = _x;}
    this.set_y = function(_y) {this.y = _y;}
}

Point.prototype.print = function() {
    var out = "<Point x: " + this.x.toFixed(6) + " y: " + this.y.toFixed(6) + ">";
    console.log(out);
}

/* create new Circle in one of these ways:
 *    var c = new Circle(x,y,r);
 *    var c = new Circle(a_circle);
 *    var c = new Circle(a_point,r);
 * default value for x,y is 0 and for r is 1
 */
function Circle() {
    var arg1 = arguments[0];
    var arg2 = arguments[1];
    var arg3 = arguments[2];

    if (arg1 instanceof Circle) {
        this.x = arg1.x;
        this.y = arg1.y;
        this.r = arg1.r;
    }
    else if (arg1 instanceof Point) {
        this.x = arg1.x;
        this.y = arg1.y;
        this.r = arg2 == null ? 1 : arg2;
    }
    else { 
        this.x = arg1 == null ? 0 : arg1;
        this.y = arg2 == null ? 0 : arg2;
        this.r = arg3 == null ? 1 : arg3;
    } 

    this.set_x = function(_x) {this.x = _x;}
    this.set_y = function(_y) {this.y = _y;}
    this.set_r = function(_r) {this.r = _r;}
}

Circle.prototype.print = function() {
    var out = "<Circle x: " + this.x.toFixed(6) + " y: " + this.y.toFixed(6) + " radius: " + this.r.toFixed(6) + ">";
    console.log(out);
}

var list = [
    new Point(), new Point(3, 4), new Point(0, 4), new Point(3),
    new Circle(), new Circle(3, 4), new Circle(3, 4, 7), new Circle(0, 0, 10), new Circle(127),
];
for (var q of list) q.print();
var p = new Point(1.25, 3.87);
p.print();
p.set_x(10.81);
p.print();
var c = new Circle(p, 21.4);
c.print();
c.set_x(1.0);
c.print();
