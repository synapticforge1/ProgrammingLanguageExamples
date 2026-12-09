#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

// Assuming a simple RGB structure
typedef struct {
    uint8_t R;
    uint8_t G;
    uint8_t B;
} RGB;

// Assuming a simple Bitmap structure
typedef struct {
    int width;
    int height;
    RGB *pixels;
} Bitmap;

float Lerp(float s, float e, float t) {
    return s + (e - s) * t;
}

float Blerp(float c00, float c10, float c01, float c11, float tx, float ty) {
    return Lerp(Lerp(c00, c10, tx), Lerp(c01, c11, tx), ty);
}

// Function to get a pixel from the bitmap
RGB GetPixel(Bitmap *bmp, int x, int y) {
    return bmp->pixels[y * bmp->width + x];
}

// Function to set a pixel in the bitmap
void SetPixel(Bitmap *bmp, int x, int y, RGB color) {
    bmp->pixels[y * bmp->width + x] = color;
}

Bitmap *Scale(Bitmap *self, float scaleX, float scaleY) {
    int newWidth = (int)(self->width * scaleX);
    int newHeight = (int)(self->height * scaleY);
    Bitmap *newImage = malloc(sizeof(Bitmap));
    newImage->width = newWidth;
    newImage->height = newHeight;
    newImage->pixels = malloc(newWidth * newHeight * sizeof(RGB));

    for (int x = 0; x < newWidth; x++) {
        for (int y = 0; y < newHeight; y++) {
            float gx = ((float)x) / newWidth * (self->width - 1);
            float gy = ((float)y) / newHeight * (self->height - 1);
            int gxi = (int)gx;
            int gyi = (int)gy;
            RGB c00 = GetPixel(self, gxi, gyi);
            RGB c10 = GetPixel(self, gxi + 1, gyi);
            RGB c01 = GetPixel(self, gxi, gyi + 1);
            RGB c11 = GetPixel(self, gxi + 1, gyi + 1);
            int red = (int)Blerp(c00.R, c10.R, c01.R, c11.R, gx - gxi, gy - gyi);
            int green = (int)Blerp(c00.G, c10.G, c01.G, c11.G, gx - gxi, gy - gyi);
            int blue = (int)Blerp(c00.B, c10.B, c01.B, c11.B, gx - gxi, gy - gyi);
            RGB rgb = {red, green, blue};
            SetPixel(newImage, x, y, rgb);
        }
    }
    return newImage;
}

int main() {
    // This part of the code would be specific to how you load and save images in C
    // For example, you might use a library like libbmp to handle BMP files
    // The following is a placeholder for the actual image loading and saving logic

    Bitmap *sourceImage; // Load your source image here
    Bitmap *scaledImage = Scale(sourceImage, 1.6f, 1.6f);
    // Save your scaled image here

    // Don't forget to free the memory allocated for the images
    free(sourceImage->pixels);
    free(sourceImage);
    free(scaledImage->pixels);
    free(scaledImage);

    return 0;
}