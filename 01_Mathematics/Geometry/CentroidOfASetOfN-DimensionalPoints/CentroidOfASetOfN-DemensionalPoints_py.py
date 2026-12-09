import numpy as np

def centroid(pts):
    ctr = np.mean(pts, axis=0)
    print(f"{pts} => Centroid: {ctr}")

pts1 = np.array([[1], [2], [3]])
pts2 = np.array([[8, 2], [0, 0]])
pts3 = np.array([[5, 5, 0], [10, 10, 0]])
pts4 = np.array([[1, 3.1, 6.5], [-2, -5, 3.4], [-7, -4, 9], [2, 0, 3]])
pts5 = np.array([[0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0]])

centroid(pts1)
centroid(pts2)
centroid(pts3)
centroid(pts4)
centroid(pts5)