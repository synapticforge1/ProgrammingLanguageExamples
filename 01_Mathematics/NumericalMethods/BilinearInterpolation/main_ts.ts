import sharp from 'npm:sharp@0.34.5';
import currentModulePaths from 'npm:current-module-paths@1.1.3'

function lerp(s: number, e: number, t: number): number {
    return s + (e - s) * t;
}

function blerp(c00: number, c10: number, c01: number, c11: number, tx: number, ty: number): number {
    return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);
}

async function scale(image: sharp.Sharp, scale_x: number, scale_y: number): Promise<sharp.Sharp> {
    const metadata = await image.metadata();
    const width = metadata.width!;
    const height = metadata.height!;
    const new_width = Math.floor(width * scale_x);
    const new_height = Math.floor(height * scale_y);
    
    const buffer = await image.raw().toBuffer();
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
    
    return sharp(new_buffer, {
        raw: {
            width: new_width,
            height: new_height,
            channels: 3
        }
    });
}

(async function main() {
    try {
        const __dirname = currentModulePaths(import.meta.url);
        const cwd = __dirname;
        const lenna = sharp(cwd.__dirname+'/rsc/Lenna100.jpg');
        const image2 = await scale(lenna, 1.6, 1.6);
        await image2.toFile(cwd.__dirname+'/rsc/Lenna100_larger_ts.jpg');
        console.log("Image processing completed successfully.");
    } catch (error) {
        console.error("An error occurred:", error);
    }
})();