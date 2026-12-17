// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the missing commas in the object literals are added, Sub calls Super directly (the RC call through
// the prototype's constructor recurses forever), and each list is printed with console.log.
// Sample classes for reflection
function Super(name) {
    this.name = name;
    this.superOwn = function() { return 'super owned'; };
}
Super.prototype = {
    constructor: Super,
    className: 'super',
    toString: function() { return "Super(" + this.name + ")"; },
    doSup: function() { return 'did super stuff'; }
}

function Sub() {
    Super.apply(this, arguments);
    this.rest = [].slice.call(arguments, 1);
    this.subOwn = function() { return 'sub owned'; };
}
Sub.prototype = Object.assign(
    new Super('prototype'),
    {
        constructor: Sub,
        className: 'sub',
        toString: function() { return "Sub(" + this.name + ")"; },
        doSub: function() { return 'did sub stuff'; }
    });

Object.defineProperty(Sub.prototype, 'shush', {
    value: function() { return ' non-enumerable'; },
    enumerable: false // the default
});

var sup = new Super('sup'),
    sub = new Sub('sub', 0, 'I', 'two');

Object.defineProperty(sub, 'quiet', {
    value: function() { return 'sub owned non-enumerable'; },
    enumerable: false
});

// get enumerable methods on an object and its ancestors
function get_method_names(obj) {
    var methods = [];
    for (var p in obj) {
        if (typeof obj[p] == 'function') {
            methods.push(p);
        }
    }
    return methods;
}

console.log("enumerable methods, own and inherited:", JSON.stringify(get_method_names(sub)));

// get enumerable properties on an object and its ancestors
function get_property_names(obj) {
    var properties = [];
    for (var p in obj) {
        properties.push(p);
    }
    return properties;
}

// alternate way to get enumerable method names on an object and its ancestors
function get_method_names(obj) {
    return get_property_names(obj)
        .filter(function(p) {return typeof obj[p] == 'function';});
}

console.log("same, through the property list:", JSON.stringify(get_method_names(sub)));

// get enumerable & non-enumerable method names set directly on an object
console.log("own methods, enumerable or not:", JSON.stringify(Object.getOwnPropertyNames(sub)
    .filter(function(p) {return typeof sub[p] == 'function';})));

// get enumerable method names set directly on an object
console.log("own enumerable methods:", JSON.stringify(Object.keys(sub)
    .filter(function(p) {return typeof sub[p] == 'function';})));

// get enumerable method names & values set directly on an object
console.log("own enumerable methods with values:", Object.entries(sub)
    .filter(function(p) {return typeof p[1] == 'function';})
    .map(function(p) {return p[0] + " = " + p[1]();}).join("; "));
