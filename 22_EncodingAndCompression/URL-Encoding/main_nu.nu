# Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def url-encode [s: string] {
    # the UTF-8 bytes of the string as upper-case hex pairs
    let pairs = ($s | encode utf-8 | encode hex | str uppercase | split chars | chunks 2 | each {|p| $p | str join })
    $pairs | each {|p|
        let c = ($p | into int --radix 16)
        let alnum = ($c >= 48 and $c <= 57) or ($c >= 65 and $c <= 90) or ($c >= 97 and $c <= 122)
        if $alnum {
            char --integer $c
        } else {
            '%' + $p
        }
    } | str join
}

print (url-encode "http://foo bar/")
print (url-encode "Hello, World! ~-._*'()+ é€")
