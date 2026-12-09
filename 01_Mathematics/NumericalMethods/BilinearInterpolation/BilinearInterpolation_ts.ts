
import { Bitmap, Color, Image } from 'npm:some-image-library'; // Replace 'some-image-library' with actual image manipulation library for TypeScript

function lerp(s: number, e: number, t: number): number {
    return s + (e - s) * t;
}

function blerp(c00: number, c10: number, c01: number, c11: number, tx: number, ty: number): number {
    return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);
}

function scale(self: Bitmap, scaleX: number, scaleY: number): Image {
    const newWidth: number = Math.floor(self.width * scaleX);
    const newHeight: number = Math.floor(self.height * scaleY);
    const newImage: Bitmap = new Bitmap(newWidth, newHeight); // Assuming Bitmap constructor exists and works similarly to C#

    for (let x = 0; x < newWidth; x++) {
        for (let y = 0; y < newHeight; y++) {
            const gx: number = x / newWidth * (self.width - 1);
            const gy: number = y / newHeight * (self.height - 1);
            const gxi: number = Math.floor(gx);
            const gyi: number = Math.floor(gy);
            const c00: Color = self.getPixel(gxi, gyi);
            const c10: Color = self.getPixel(gxi + 1, gyi);
            const c01: Color = self.getPixel(gxi, gyi + 1);
            const c11: Color = self.getPixel(gxi + 1, gyi + 1);
            const red: number = Math.floor(blerp(c00.r, c10.r, c01.r, c11.r, gx - gxi, gy - gyi));
            const green: number = Math.floor(blerp(c00.g, c10.g, c01.g, c11.g, gx - gxi, gy - gyi));
            const blue: number = Math.floor(blerp(c00.b, c10.b, c01.b, c11.b, gx - gxi, gy - gyi));
            const rgb: Color = new Color(red, green, blue); // Assuming Color constructor exists and works similarly to C#
            newImage.setPixel(x, y, rgb);
        }
    }
    return newImage;
}

// Main function equivalent in TypeScript (assuming this is running in a Node.js environment)
async function main() {
    const newImage: Image = await loadImage('Lenna100.jpg'); // Replace 'loadImage' with actual image loading function
    if (newImage instanceof Bitmap) {
        const result: Image = scale(newImage, 1.6, 1.6);
        await saveImage(result, 'Lenna100_larger.jpg'); // Replace 'saveImage' with actual image saving function
    } else {
        console.log("Could not open the source file.");
    }
}

main();