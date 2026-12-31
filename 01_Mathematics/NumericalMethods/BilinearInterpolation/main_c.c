// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data: the task page gives only scale(), and its sampling position is changed to that of main_py.py. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
typedef struct {
    uint32_t *pixels;
    unsigned int w;
    unsigned int h;
} image_t;
#define getByte(value, n) (value >> (n*8) & 0xFF)

uint32_t getpixel(image_t *image, unsigned int x, unsigned int y){
    return image->pixels[(y*image->w)+x];
}

float lerp(float s, float e, float t){return s+(e-s)*t;}
float blerp(float c00, float c10, float c01, float c11, float tx, float ty){
    return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);
}
void putpixel(image_t *image, unsigned int x, unsigned int y, uint32_t color){
    image->pixels[(y*image->w) + x] = color;
}
void scale(image_t *src, image_t *dst, float scalex, float scaley){
    int newWidth = (int)(src->w*scalex);
    int newHeight= (int)(src->h*scaley);
    int x, y;
    for(x= 0, y=0; y < newHeight; x++){
        if(x >= newWidth){
            x = 0; y++;
            if(y >= newHeight) break;
        }
        float gx = x / (float)(newWidth) * (src->w - 1);
        float gy = y / (float)(newHeight) * (src->h - 1);
        int gxi = (int)gx;
        int gyi = (int)gy;
        if(gxi > (int)src->w - 2) gxi = src->w - 2;
        if(gyi > (int)src->h - 2) gyi = src->h - 2;
        uint32_t result=0;
        uint32_t c00 = getpixel(src, gxi, gyi);
        uint32_t c10 = getpixel(src, gxi+1, gyi);
        uint32_t c01 = getpixel(src, gxi, gyi+1);
        uint32_t c11 = getpixel(src, gxi+1, gyi+1);
        uint8_t i;
        for(i = 0; i < 3; i++){
            result |= (uint32_t)(uint8_t)blerp(getByte(c00, i), getByte(c10, i), getByte(c01, i), getByte(c11, i), gx - gxi, gy -gyi) << (8*i);
        }
        putpixel(dst,x, y, result);
    }
}

/* Plain-text PPM: P3, width, height, 255, then r g b per pixel. Red is byte 0 of a pixel. */
int readppm(const char *name, image_t *image){
    FILE *f = fopen(name, "r");
    if(!f) return 0;
    int ok = fscanf(f, "P3 %u %u 255", &image->w, &image->h) == 2;
    if(ok){
        image->pixels = malloc(image->w * image->h * sizeof(uint32_t));
        for(unsigned int i = 0; ok && i < image->w * image->h; i++){
            unsigned int r, g, b;
            ok = fscanf(f, "%u %u %u", &r, &g, &b) == 3;
            if(ok) image->pixels[i] = r | g << 8 | b << 16;
        }
    }
    fclose(f);
    return ok;
}
int writeppm(const char *name, image_t *image){
    FILE *f = fopen(name, "wb");
    if(!f) return 0;
    fprintf(f, "P3\n%u %u\n255\n", image->w, image->h);
    for(unsigned int y = 0; y < image->h; y++)
        for(unsigned int x = 0; x < image->w; x++){
            uint32_t c = getpixel(image, x, y);
            fprintf(f, "%u %u %u%c", getByte(c, 0), getByte(c, 1), getByte(c, 2), x + 1 < image->w ? ' ' : '\n');
        }
    return fclose(f) == 0;
}
unsigned int checksum(image_t *image){
    unsigned int sum = 0;
    for(unsigned int i = 0; i < image->w * image->h; i++)
        for(int n = 0; n < 3; n++)
            sum = (sum * 31 + getByte(image->pixels[i], n)) % 1000003;
    return sum;
}

int main(void){
    image_t src, dst;
    if(!readppm("rsc/test_image.ppm", &src)){
        fprintf(stderr, "cannot read rsc/test_image.ppm\n");
        return 1;
    }
    dst.w = (unsigned int)(src.w * 1.6f);
    dst.h = (unsigned int)(src.h * 1.6f);
    dst.pixels = malloc(dst.w * dst.h * sizeof(uint32_t));
    scale(&src, &dst, 1.6f, 1.6f);
    if(!writeppm("test_image_larger.ppm", &dst)) return 1;
    printf("Wrote test_image_larger.ppm: %ux%u, checksum %u\n", dst.w, dst.h, checksum(&dst));
    free(src.pixels);
    free(dst.pixels);
    return 0;
}
