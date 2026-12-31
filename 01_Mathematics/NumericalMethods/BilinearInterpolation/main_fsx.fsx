// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
open System
open System.IO

type Image = { Width: int; Height: int; Pixels: int[][] }

let newImage width height =
    { Width = width; Height = height; Pixels = Array.init (width * height) (fun _ -> [| 0; 0; 0 |]) }

/// A plain-text PPM: P3, width, height, 255, then r g b per pixel.
let openImage (path: string) =
    let fields = File.ReadAllText(path).Split([| ' '; '\r'; '\n' |], StringSplitOptions.RemoveEmptyEntries)
    let values = fields |> Array.skip 1 |> Array.map int
    { Width = values.[0]; Height = values.[1]; Pixels = values |> Array.skip 3 |> Array.chunkBySize 3 }

let getPixel image x y = image.Pixels.[y * image.Width + x]
let putPixel image x y rgb = image.Pixels.[y * image.Width + x] <- rgb

let save (path: string) image =
    let rows =
        image.Pixels
        |> Array.chunkBySize image.Width
        |> Array.map (fun row -> String.Join(" ", Array.concat row) + "\n")
    File.WriteAllText(path, $"P3\n{image.Width} {image.Height}\n255\n" + String.Concat(rows))

let checksum image =
    image.Pixels |> Array.concat |> Array.fold (fun total v -> (total * 31 + v) % 1000003) 0

let lerp (s: float) e t = s + (e - s) * t

let blerp c00 c10 c01 c11 tx ty = lerp (lerp c00 c10 tx) (lerp c01 c11 tx) ty

let scale image scaleX scaleY =
    let width, height = image.Width, image.Height
    let newWidth = int (float width * scaleX)
    let newHeight = int (float height * scaleY)
    let larger = newImage newWidth newHeight

    for x in 0 .. newWidth - 1 do
        for y in 0 .. newHeight - 1 do
            let gx = float x / float newWidth * float (width - 1)
            let gy = float y / float newHeight * float (height - 1)
            let gxi = int gx
            let gyi = int gy

            let c00 = getPixel image gxi gyi
            let c10 = getPixel image (min (gxi + 1) (width - 1)) gyi
            let c01 = getPixel image gxi (min (gyi + 1) (height - 1))
            let c11 = getPixel image (min (gxi + 1) (width - 1)) (min (gyi + 1) (height - 1))

            let rgb =
                Array.init 3 (fun i ->
                    int (blerp (float c00.[i]) (float c10.[i]) (float c01.[i]) (float c11.[i]) (gx - float gxi) (gy - float gyi)))
            putPixel larger x y rgb
    larger

let image = openImage "rsc/test_image.ppm"
let image2 = scale image 1.6 1.6
save "test_image_larger.ppm" image2
printfn "Wrote test_image_larger.ppm: %dx%d, checksum %d" image2.Width image2.Height (checksum image2)
