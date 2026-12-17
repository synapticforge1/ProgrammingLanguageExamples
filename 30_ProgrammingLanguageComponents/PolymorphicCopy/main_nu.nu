# Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no classes and no references: an object is a record (its class name, its verb and myValue) in a list called
# the heap, and a handle (an index into the heap) plays the reference. "u = b" copies the handle; clone appends a copy
# of the record, so the copy keeps the class of the original.
def new-obj [cls: string, word: string] {
    {cls: $cls, word: $word, myValue: "I'm a T."}
}

def speak [heap: list, h: int] {
    let o = ($heap | get $h)
    print $"($o.cls) ($o.word) ($o.myValue)"
}

def set-value [heap: list, h: int, v: string] {
    $heap | update $h {|o| $o | update myValue $v}
}

print "creating initial objects of types S1, S2, and T"
mut heap = [(new-obj "S1" "Meow") (new-obj "S2" "Woof") (new-obj "T" "Hello")]
let a = 0
let b = 1
mut u = 2
$heap = (set-value $heap $a "Green")
speak $heap $a
$heap = (set-value $heap $b "Blue")
speak $heap $b
$heap = (set-value $heap $u "Purple")
speak $heap $u

print "Making copy of a as u, colors and types should match"
$heap = ($heap | append ($heap | get $a))
$u = (($heap | length) - 1)
speak $heap $u
speak $heap $a
print "Assigning new color to u, A's color should be unchanged."
$heap = (set-value $heap $u "Orange")
speak $heap $u
speak $heap $a

print "Assigning u to reference same object as b, colors and types should match"
$u = $b
speak $heap $u
speak $heap $b
print "Assigning new color to u. Since u,b references same object b's color changes as well"
$heap = (set-value $heap $u "Yellow")
speak $heap $u
speak $heap $b
