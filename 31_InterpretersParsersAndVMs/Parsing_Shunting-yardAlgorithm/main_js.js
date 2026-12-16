// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
function Stack() {
  this.dataStore = [];
  this.top = 0;
  this.push = push;
  this.pop = pop;
  this.peek = peek;
  this.length = length;
}
  
function push(element) {
  this.dataStore[this.top++] = element;
}
  
function pop() {
  return this.dataStore[--this.top];
}
  
function peek() {
  return this.dataStore[this.top-1];
}
  
function length() {
  return this.top;
}
  
var infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
console.log("For infix expression: '" + infix + "'\n");
infix = infix.replace(/\s+/g, ''); // remove spaces, so infix[i]!=" "

var s = new Stack();
var ops = "-+/*^";
var precedence = {"^":4, "*":3, "/":3, "+":2, "-":2};
var associativity = {"^":"Right", "*":"Left", "/":"Left", "+":"Left", "-":"Left"};
var token;
var postfix = "";
var o1, o2;

// the steps: token, action, RPN output, operator stack, notes
var table = [["TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"]];
function row(v, action, note) {
  table.push([v, action, postfix.trim(), s.dataStore.slice(0, s.top).join(" "), note]);
}
var v, note;

for (var i = 0; i < infix.length; i++) {
  token = infix[i];
  if (token >= "0" && token <= "9") { // if token is operand (here limited to 0 <= x <= 9)
    postfix += token + " ";
    row(token, "Add number to output", "");
  }
  else if (ops.indexOf(token) != -1) { // if token is an operator
    o1 = token;
    o2 = s.peek();
    v = token; note = "Pop ops from stack to output";
    while (ops.indexOf(o2)!=-1 && ( // while operator token, o2, on top of the stack
      // and o1 is left-associative and its precedence is less than or equal to that of o2
      (associativity[o1] == "Left" && (precedence[o1] <= precedence[o2]) ) || 
      // the algorithm on wikipedia says: or o1 precedence < o2 precedence, but I think it should be
      // or o1 is right-associative and its precedence is less than that of o2
      (associativity[o1] == "Right" && (precedence[o1] < precedence[o2])) 
      )){
        postfix += o2 + " "; // add o2 to output queue
        s.pop(); // pop o2 of the stack
        row(v, "(Pop op)", note);
        v = note = "";
        o2 = s.peek(); // next round
    }
    s.push(o1); // push o1 onto the stack
    row(v, "Push op token to stack", "");
  }
  else if (token == "(") { // if token is left parenthesis
    s.push(token); // then push it onto the stack
    row(token, "Push op token to stack", "");
  }
  else if (token == ")") { // if token is right parenthesis 
    v = token; note = "Pop ops from stack to output";
    while (s.peek() != "("){ // until token at top is (
      postfix += s.pop() + " ";
      row(v, "(Pop op)", note);
      v = note = "";
    }
    s.pop(); // pop (, but not onto the output queue
    row(v, "(Pop & discard \"(\")", note);
    row(v, "Discard \")\"", "");
  }
}
note = "Drain stack to output";
while (s.length() > 0) {
  postfix += s.pop() + " ";
  row("", "(Pop op)", note);
  note = "";
}

var widths = [0, 1, 2, 3, 4].map(function (i) {
  return Math.max.apply(null, table.map(function (r) { return r[i].length; }));
});
console.log(table[0].map(function (c, i) {
  var pad = widths[i] - c.length, left = Math.floor(pad / 2);
  return " ".repeat(left) + c + " ".repeat(pad - left);
}).join(" "));
table.slice(1).forEach(function (r) {
  console.log(r.map(function (c, i) { return c.padEnd(widths[i]); }).join(" "));
});
console.log("\n The final output RPN is: '" + postfix.trim() + "'");
