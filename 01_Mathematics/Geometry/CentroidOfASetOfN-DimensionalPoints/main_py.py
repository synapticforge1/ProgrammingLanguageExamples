# /// script
# dependencies = [
#     "numpy>=2.4.1",
# ]
# ///
# Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import numpy as np

def centroid(pts):
    pts = np.array(pts)
    ctr = np.mean(pts, axis=0)
    
    pts_str = ", ".join(["{" + ", ".join(map(str, point)) + "}" for point in pts])
    ctr_str = ", ".join(map(str, ctr))
    
    print(f"{{{pts_str}}} => Centroid: {{{ctr_str}}}")

if __name__ == "__main__":
    pts1 = [[1.0], [2.0], [3.0]]
    pts2 = [[8.0, 2.0], [0.0, 0.0]]
    pts3 = [[5.0, 5.0, 0.0], [10.0, 10.0, 0.0]]
    pts4 = [[1.0, 3.1, 6.5], [-2.0, -5.0, 3.4], [-7.0, -4.0, 9.0], [2.0, 0.0, 3.0]]
    pts5 = [[0.0, 0.0, 0.0, 0.0, 1.0], [0.0, 0.0, 0.0, 1.0, 0.0], [0.0, 0.0, 1.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0, 0.0]]
    
    centroid(pts1)
    centroid(pts2)
    centroid(pts3)
    centroid(pts4)
    centroid(pts5)