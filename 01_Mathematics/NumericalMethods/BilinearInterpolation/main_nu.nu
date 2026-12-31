# Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
# The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
# A plain-text PPM: P3, width, height, 255, then r g b per pixel.
def open-image [path: string] {
    let values = (open --raw $path | str trim | split row --regex '\s+' | skip 1 | into int)
    {width: $values.0, height: $values.1, pixels: ($values | skip 3 | chunks 3)}
}

def get-pixel [image: record, x: int, y: int] {
    $image.pixels | get ($y * $image.width + $x)
}

def save-image [image: record, path: string] {
    let rows = ($image.pixels | chunks $image.width | each {|row| $row | flatten | str join " " })
    $"P3\n($image.width) ($image.height)\n255\n($rows | str join "\n")\n" | save --raw --force $path
}

def checksum [image: record] {
    $image.pixels | flatten | reduce --fold 0 {|v, total| ($total * 31 + $v) mod 1000003 }
}

def lerp [s: number, e: number, t: float] {
    $s + ($e - $s) * $t
}

def blerp [c00: number, c10: number, c01: number, c11: number, tx: float, ty: float] {
    lerp (lerp $c00 $c10 $tx) (lerp $c01 $c11 $tx) $ty
}

def scale [image: record, scale_x: float, scale_y: float] {
    let width = $image.width
    let height = $image.height
    let new_width = ($width * $scale_x | into int)
    let new_height = ($height * $scale_y | into int)

    # Row by row, because the new pixels are collected in file order.
    let pixels = (0..<$new_height | each {|y|
        0..<$new_width | each {|x|
            let gx = $x / $new_width * ($width - 1) | into float
            let gy = $y / $new_height * ($height - 1) | into float
            let gxi = ($gx | into int)
            let gyi = ($gy | into int)

            let c00 = (get-pixel $image $gxi $gyi)
            let c10 = (get-pixel $image ([($gxi + 1) ($width - 1)] | math min) $gyi)
            let c01 = (get-pixel $image $gxi ([($gyi + 1) ($height - 1)] | math min))
            let c11 = (get-pixel $image ([($gxi + 1) ($width - 1)] | math min) ([($gyi + 1) ($height - 1)] | math min))

            0..2 | each {|i|
                blerp ($c00 | get $i) ($c10 | get $i) ($c01 | get $i) ($c11 | get $i) ($gx - $gxi) ($gy - $gyi) | into int
            }
        }
    } | flatten)
    {width: $new_width, height: $new_height, pixels: $pixels}
}

let image = (open-image rsc/test_image.ppm)
let image2 = (scale $image 1.6 1.6)
save-image $image2 test_image_larger.ppm
print $"Wrote test_image_larger.ppm: ($image2.width)x($image2.height), checksum (checksum $image2)"
