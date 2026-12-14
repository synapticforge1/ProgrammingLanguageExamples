# Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
# Transliterated from main_go.go (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A stack is a list whose end is the top.
def push [stack: list<int>, x: int] { $stack | append $x }
def pop [stack: list<int>] { $stack | drop 1 }
def peek [stack: list<int>] { $stack | last }
def is-empty [stack: list<int>] { ($stack | length) == 0 }

mut s: list<int> = []
print $"empty: (is-empty $s)"
for i in 1..3 {
    $s = (push $s $i)
    print $"push ($i)"
}
print $"empty: (is-empty $s)"
while not (is-empty $s) {
    print $"pop (peek $s)"
    $s = (pop $s)
}
print $"empty: (is-empty $s)"
