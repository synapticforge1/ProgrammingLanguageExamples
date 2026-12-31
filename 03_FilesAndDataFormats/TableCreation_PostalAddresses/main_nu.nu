# Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Works in work_nu/ (D82); removal retries (Windows can briefly hold a deleted file). Nu cannot seek, so a record is written by
# splicing it into the bytes of the file at its position.
const record_length = 127  # 8 bytes id, 2 bytes text length, 117 bytes text
const file = "work_nu/addresses.dat"

# Windows can briefly hold a deleted file, so removal retries.
def remove-work [] {
    for _ in 1..50 {
        try { rm -r -f work_nu }
        if not ("work_nu" | path exists) { return }
        sleep 20ms
    }
    error make { msg: "cannot remove work_nu" }
}

# n as big-endian bytes, `count` of them
def be-bytes [n: int, count: int] {
    mut b = 0x[]
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    for k in (0..($count - 1) | reverse) {
        let byte = (($n bit-shr (8 * $k)) bit-and 255)
        $b = (bytes build $b ($byte | into binary --compact))
    }
    $b
}

def fixed [s: string, n: int] {
    $s | fill --width $n --alignment left | str substring 0..<$n
}

def write-record [id: int, name: string, street: string, city: string, state: string, zip: string] {
    let text = ((fixed $name 30) + (fixed $street 50) + (fixed $city 25) + $state + (fixed $zip 10))
    let rec = (bytes build (be-bytes $id 8) (be-bytes ($text | str length) 2) ($text | into binary))
    let old = (open --raw $file | into binary)
    let at = ($id - 1) * $record_length
    let head = if ($old | bytes length) > $at { $old | bytes at 0..<$at } else { $old }
    let end = $at + $record_length
    let tail = if ($old | bytes length) > $end { $old | bytes at $end.. } else { 0x[] }
    bytes build $head $rec $tail | save --raw --force $file
}

def read-record [id: int] {
    let at = ($id - 1) * $record_length
    let rec = (open --raw $file | into binary | bytes at $at..<($at + $record_length))
    let id2 = ($rec | bytes at 0..<8 | into int --endian big)
    if $id != $id2 {
        print "Database is corrupt"
        exit 1
    }
    let n = ($rec | bytes at 8..<10 | into int --endian big)
    let text = ($rec | bytes at 10..<(10 + $n) | decode utf-8)
    {
        id: $id
        name: ($text | str substring 0..<30 | str trim --right)
        street: ($text | str substring 30..<80 | str trim --right)
        city: ($text | str substring 80..<105 | str trim --right)
        state: ($text | str substring 105..<107)
        zip: ($text | str substring 107.. | str trim --right)
    }
}

remove-work
mkdir work_nu
0x[] | save --raw $file
# write the address records to the file
write-record 1 "FSF Inc." "51 Franklin Street" "Boston" "MA" "02110-1301"
write-record 2 "The White House" "The Oval Office, 1600 Pennsylvania Avenue NW" "Washington" "DC" "20500"

# now read them back in reverse order and print them out
for i in [2 1] {
    let a = (read-record $i)
    print $"Id       : ($a.id)"
    print $"Name     : ($a.name)"
    print $"Street   : ($a.street)"
    print $"City     : ($a.city)"
    print $"State    : ($a.state)"
    print $"Zip Code : ($a.zip)"
    print ""
}
remove-work
