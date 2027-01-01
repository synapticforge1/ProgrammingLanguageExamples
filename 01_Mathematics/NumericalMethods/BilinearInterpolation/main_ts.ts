// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D84): reads the plain-text PPM rsc/test_image.ppm (20x20, made for this collection) instead of a JPEG and writes test_image_larger.ppm; the small RawImage type with readPpm and writePpm replaces sharp, so scale() is no longer async, the printed line gives the size and a checksum of all output values, and an error ends the program with exit code 1.
// Changed (D92): Node's standard library replaces Deno's.
import { readFileSync, writeFileSync } from 'node:fs';
import process from 'node:process';

// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
import { dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

interface RawImage { width: number; height: number; data: Uint8Array; }

// A plain-text PPM: P3, width, height, 255, then r g b per pixel.
function readPpm(path: string): RawImage {
    const fields = readFileSync(path, 'utf8').trim().split(/\s+/);
    return { width: Number(fields[1]), height: Number(fields[2]), data: Uint8Array.from(fields.slice(4), Number) };
}

function writePpm(path: string, image: RawImage): void {
    let text = `P3\n${image.width} ${image.height}\n255\n`;
    for (let y = 0; y < image.height; y++) {
        text += image.data.slice(y * image.width * 3, (y + 1) * image.width * 3).join(' ') + '\n';
    }
    writeFileSync(path, text);
}

function checksum(image: RawImage): number {
    return image.data.reduce((sum, v) => (sum * 31 + v) % 1000003, 0);
}

function lerp(s: number, e: number, t: number): number {
    return s + (e - s) * t;
}

function blerp(c00: number, c10: number, c01: number, c11: number, tx: number, ty: number): number {
    return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);
}

function scale(image: RawImage, scale_x: number, scale_y: number): RawImage {
    const width = image.width;
    const height = image.height;
    const new_width = Math.floor(width * scale_x);
    const new_height = Math.floor(height * scale_y);
    
    const buffer = image.data;
    const new_buffer = new Uint8Array(new_width * new_height * 3);

    for (let x = 0; x < new_width; x++) {
        for (let y = 0; y < new_height; y++) {
            const gx = x / new_width * (width - 1);
            const gy = y / new_height * (height - 1);
            const gxi = Math.floor(gx);
            const gyi = Math.floor(gy);
            
            const getPixel = (x: number, y: number) => {
                const i = (y * width + x) * 3;
                return [buffer[i], buffer[i + 1], buffer[i + 2]];
            };

            const c00 = getPixel(gxi, gyi);
            const c10 = getPixel(Math.min(gxi + 1, width - 1), gyi);
            const c01 = getPixel(gxi, Math.min(gyi + 1, height - 1));
            const c11 = getPixel(Math.min(gxi + 1, width - 1), Math.min(gyi + 1, height - 1));
            
            const rgb = [0, 0, 0];
            for (let i = 0; i < 3; i++) {
                const b00 = c00[i];
                const b10 = c10[i];
                const b01 = c01[i];
                const b11 = c11[i];
                rgb[i] = Math.floor(blerp(b00, b10, b01, b11, gx - gxi, gy - gyi));
            }
            
            const new_i = (y * new_width + x) * 3;
            new_buffer[new_i] = rgb[0];
            new_buffer[new_i + 1] = rgb[1];
            new_buffer[new_i + 2] = rgb[2];
        }
    }
    
    return { width: new_width, height: new_height, data: new_buffer };
}

(function main() {
    try {
        const cwd = dirname(fileURLToPath(import.meta.url));
        const image = readPpm(cwd+'/rsc/test_image.ppm');
        const image2 = scale(image, 1.6, 1.6);
        writePpm(cwd+'/test_image_larger.ppm', image2);
        console.log(`Wrote test_image_larger.ppm: ${image2.width}x${image2.height}, checksum ${checksum(image2)}`);
    } catch (error) {
        console.error("An error occurred:", error);
        process.exit(1);
    }
})();
