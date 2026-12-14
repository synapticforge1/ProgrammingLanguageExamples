// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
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

LinkedList.prototype.insertAfter = function(searchValue, nodeToInsert) {
    if (this._value == searchValue) {
        nodeToInsert.next(this.next());
        this.next(nodeToInsert);
    }
    else if (this.next() == null)
        throw new Error(0, "value '" + searchValue + "' not found in linked list.")
    else
        this.next().insertAfter(searchValue, nodeToInsert);
}

function show(head) {
    var parts = [];
    for (var p = head; p !== null; p = p.next())
        parts.push(String(p.value()));
    console.log(parts.join(" -> "));
}

var list = createLinkedListFromArray(['A', 'B']);
show(list);
list.insertAfter('A', new LinkedList('C', null));
show(list);
list.insertAfter('B', new LinkedList('D', null));
show(list);
