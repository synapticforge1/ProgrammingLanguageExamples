# Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no classes: a record is the object and a closure-free def is the method.
# The population counter is kept by threading the count through the constructor.
def my-class-new [] { {name1: 0} }
def my-class-some-method [obj: record] { $obj | update name1 1 }

def my-other-class-new [name: string, count: int, --gender: string = "Male", --age: string = "-"] {
    {object: {name: $name, gender: $gender, age: $age}, count: ($count + 1)}
}

let myclass = (my-class-new | my-class-some-method $in)

let p1 = (my-other-class-new "John" 0)
let person1 = $p1.object
print $"Name: ($person1.name)\tGender: ($person1.gender)\tAge: ($person1.age)"
print ""

let p2 = (my-other-class-new "Jane" $p1.count --gender "Female" --age "23")
let person2 = $p2.object
print $"Name: ($person2.name)\tGender: ($person2.gender)\tAge: ($person2.age)"
