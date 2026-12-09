# /// script
# dependencies = [
#     "numpy>=2.2.6",
#     "pillow>=12.1.0",
# ]
# ///
from PIL import Image
import numpy as np
import os 

def get(self, n):
    return (self >> (n * 8)) & 0xFF

def lerp(s, e, t):
    return s + (e - s) * t

def blerp(c00, c10, c01, c11, tx, ty):
    return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty)

def scale(image, scale_x, scale_y):
    width, height = image.size
    new_width = int(width * scale_x)
    new_height = int(height * scale_y)
    new_image = Image.new(image.mode, (new_width, new_height))
    
    for x in range(new_width):
        for y in range(new_height):
            gx = x / new_width * (width - 1)
            gy = y / new_height * (height - 1)
            gxi = int(gx)
            gyi = int(gy)
            
            c00 = image.getpixel((gxi, gyi))
            c10 = image.getpixel((min(gxi + 1, width - 1), gyi))
            c01 = image.getpixel((gxi, min(gyi + 1, height - 1)))
            c11 = image.getpixel((min(gxi + 1, width - 1), min(gyi + 1, height - 1)))
            
            rgb = [0, 0, 0]
            for i in range(3):
                b00 = c00[i]
                b10 = c10[i]
                b01 = c01[i]
                b11 = c11[i]
                rgb[i] = int(blerp(b00, b10, b01, b11, gx - gxi, gy - gyi))
            
            new_image.putpixel((x, y), tuple(rgb))
    
    return new_image

if __name__ == "__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    #print(cwd)
    lenna = Image.open(cwd+'/rsc/Lenna100.jpg')
    image2 = scale(lenna, 1.6, 1.6)
    image2.save(cwd+'/rsc/Lenna100_larger_py.jpg')
    print("Image scaled and saved successfully.")
