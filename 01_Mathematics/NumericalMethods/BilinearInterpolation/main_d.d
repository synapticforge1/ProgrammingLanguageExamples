// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for LDC 1.43 (do instead of body) and for colour: a small Image struct replaces the page's grayscale_image module. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
import std.stdio;
import std.algorithm : map;
import std.array : array, split;
import std.conv : to;
import std.file : readText, write;
import std.format : format;
import std.range : chunks;

alias RGB = ubyte[3];

struct Image
{
    uint nx, ny;
    RGB[] pixels;

    this(in uint nx, in uint ny) pure nothrow @safe
    {
        this.nx = nx;
        this.ny = ny;
        pixels = new RGB[nx * ny];
    }

    ref inout(RGB) opIndex(in uint x, in uint y) inout pure nothrow @safe @nogc
    {
        return pixels[y * nx + x];
    }
}

/// Rescale each of the three colour values of a pixel.
Image rescale(in Image src, in float scaleX, in float scaleY)
pure nothrow @safe
in {
    assert(src.nx > 1 && src.ny > 1, "Minimal input image size is 2x2.");
    assert(cast(uint)(src.nx * scaleX) > 0, "Output image width must be > 0.");
    assert(cast(uint)(src.ny * scaleY) > 0, "Output image height must be > 0.");
} do {
    alias FP = float;
    static FP lerp(in FP s, in FP e, in FP t) pure nothrow @safe @nogc {
        return s + (e - s) * t;
    }

    static FP blerp(in FP c00, in FP c10, in FP c01, in FP c11,
                    in FP tx, in FP ty) pure nothrow @safe @nogc {
        return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);
    }

    immutable newWidth = cast(uint)(src.nx * scaleX);
    immutable newHeight = cast(uint)(src.ny * scaleY);
    auto result = Image(newWidth, newHeight);

    foreach (immutable y; 0 .. newHeight)
        foreach (immutable x; 0 .. newWidth) {
            immutable FP gx = x / FP(newWidth) * (src.nx - 1);
            immutable FP gy = y / FP(newHeight) * (src.ny - 1);
            immutable gxi = cast(uint)gx;
            immutable gyi = cast(uint)gy;

            immutable c00 = src[gxi,     gyi    ];
            immutable c10 = src[gxi + 1, gyi    ];
            immutable c01 = src[gxi,     gyi + 1];
            immutable c11 = src[gxi + 1, gyi + 1];

            foreach (immutable i; 0 .. 3) {
                immutable pixel = blerp(c00[i], c10[i], c01[i], c11[i], gx - gxi, gy - gyi);
                result[x, y][i] = cast(ubyte)pixel;
            }
        }

    return result;
}

/// A plain-text PPM: P3, width, height, 255, then r g b per pixel.
Image loadPPM(in string fileName)
{
    const v = fileName.readText.split[1 .. $].map!(to!uint).array;
    auto image = Image(v[0], v[1]);
    foreach (i, ref p; image.pixels)
        foreach (c; 0 .. 3)
            p[c] = cast(ubyte) v[3 + i * 3 + c];
    return image;
}

void savePPM(in Image image, in string fileName)
{
    string text = format("P3\n%d %d\n255\n", image.nx, image.ny);
    foreach (row; image.pixels.chunks(image.nx))
        text ~= format("%(%(%d %)%| %)\n", row);
    write(fileName, text);
}

void main() {
    const im = loadPPM("rsc/test_image.ppm");
    const larger = im.rescale(1.6, 1.6);
    larger.savePPM("test_image_larger.ppm");
    uint checksum = 0;
    foreach (p; larger.pixels)
        foreach (v; p)
            checksum = (checksum * 31 + v) % 1_000_003;
    writefln("Wrote test_image_larger.ppm: %dx%d, checksum %d", larger.nx, larger.ny, checksum);
}
