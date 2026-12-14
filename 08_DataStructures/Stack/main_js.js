// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function Stack() {
    this.data = new Array();

    this.push  = function(element) {this.data.push(element)}
    this.pop   = function() {return this.data.pop()}
    this.empty = function() {return this.data.length == 0}
    this.peek  = function() {return this.data[this.data.length - 1]}
}

var s = new Stack();
console.log("empty: " + s.empty());
for (var i = 1; i <= 3; i++) {
    s.push(i);
    console.log("push " + i);
}
console.log("empty: " + s.empty());
while (!s.empty()) console.log("pop " + s.pop());
console.log("empty: " + s.empty());
