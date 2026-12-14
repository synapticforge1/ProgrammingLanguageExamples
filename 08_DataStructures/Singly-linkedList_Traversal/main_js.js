// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function LinkedList(value, next) {
    this._value = value;
    this._next = next;
}
LinkedList.prototype.value = function() {
    if (arguments.length == 1)
        this._value = arguments[0];
    else
        return this._value;
}
LinkedList.prototype.next = function() {
    if (arguments.length == 1)
        this._next = arguments[0];
    else
        return this._next;
}

// convenience function to assist the creation of linked lists.
function createLinkedListFromArray(ary) {
    var head = new LinkedList(ary[0], null);
    var prev = head;
    for (var i = 1; i < ary.length; i++) {
        var node = new LinkedList(ary[i], null);
        prev.next(node);
        prev = node;
    }
    return head;
}

LinkedList.prototype.traverse = function(func) {
    func(this);
    if (this.next() != null)
        this.next().traverse(func);
}

var parts = [];
LinkedList.prototype.print = function() {
    this.traverse( function(node) {parts.push(node.value())} );
    console.log(parts.join(" -> "));
}

var head = createLinkedListFromArray(["big", "fjords", "vex", "quick", "waltz", "nymph"]);
head.print();
