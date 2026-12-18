# Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no classes: an object is a record {class, name}, print dispatches on the class, and the records are saved with to nuon to work_nu/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
# Windows can briefly hold a deleted file, so removal retries.
def remove-work [] {
    for _ in 1..50 {
        try { rm -r -f work_nu }
        if not ("work_nu" | path exists) { return }
        sleep 20ms
    }
}

# Entity is the base class, Person inherits from it and overrides the constructor
def new-entity [] { {class: "Entity", name: "Entity"} }
def new-person [] { new-entity | update class "Person" | update name "Cletus" }
def print-name [] { print $in.name }

let instance1 = (new-person)
$instance1 | print-name

let instance2 = (new-entity)
$instance2 | print-name

remove-work
mkdir work_nu

# Serialize
[$instance1 $instance2] | to nuon | save work_nu/objects.dat
print "Serialized..."

# Unserialize
let loaded = (open --raw work_nu/objects.dat | from nuon)
print "Unserialized..."

for object in $loaded { $object | print-name }
remove-work
