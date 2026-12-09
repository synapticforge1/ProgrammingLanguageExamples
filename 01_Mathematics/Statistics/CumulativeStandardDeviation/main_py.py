import math

class SD:
    def __init__(self):
        self.sum = 0.0
        self.sum2 = 0.0
        self.n = 0.0

    def calculate(self, x: float) -> float:
        self.sum += x
        self.sum2 += x * x
        self.n += 1.0
        return math.sqrt(self.sum2 / self.n - (self.sum * self.sum) / (self.n * self.n))

if __name__ == "__main__":
    sd = SD()
    for value in [2, 4, 4, 4, 5, 5, 7, 9]:
        result = sd.calculate(float(value))
        print(f"{value}, {result}")