# /// script
# dependencies = [
#     "numpy>=2.4.0",
# ]
# ///

import numpy as np # type: ignore

if __name__ == "__main__":
    height = [1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63,
              1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83]
    weight = [52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93,
              61.29, 63.11, 64.47, 66.28, 68.10, 69.92, 72.19, 74.46]

    X = np.array([[1.0, h, h**2] for h in height])
    y = np.array(weight).reshape(-1, 1)

    XT = X.T
    XTX = np.dot(XT, X)
    XTXInv = np.linalg.inv(XTX)
    XTXInvXT = np.dot(XTXInv, XT)
    result = np.dot(XTXInvXT, y)

    print(result.flatten())