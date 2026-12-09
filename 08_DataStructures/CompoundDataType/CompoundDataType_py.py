class Point:
    def __init__(self, x, y):
        self.x = x
        self.y = y

def main():
    p = Point(1.0, 2.5)
    print(f"x={p.x}, y={p.y}")

if __name__ == "__main__":
    main()