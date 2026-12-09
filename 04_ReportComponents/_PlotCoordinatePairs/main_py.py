# Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D16): plots the task's data and writes plot.svg instead of opening a toga window.

# 1. Generate Data (y held as integer tenths so all arithmetic is integer)
x_data = list(range(10))
y_data = [27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800]

# 2. Prepare the SVG
px = [40 + 36 * x for x in x_data]
py = [260 - (y * 12 + 50) // 100 for y in y_data]

lines = [
    '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="300" viewBox="0 0 400 300">',
    '<rect width="400" height="300" fill="white"/>',
    '<line x1="40" y1="260" x2="380" y2="260" stroke="black"/>',
    '<line x1="40" y1="260" x2="40" y2="20" stroke="black"/>',
]
for x in x_data:
    lines.append(f'<text x="{40 + 36 * x}" y="276" font-size="11" text-anchor="middle">{x}</text>')
for v in range(0, 201, 50):
    lines.append(f'<text x="34" y="{260 - v * 12 // 10 + 4}" font-size="11" text-anchor="end">{v}</text>')
points = " ".join(f"{a},{b}" for a, b in zip(px, py))
lines.append(f'<polyline fill="none" stroke="blue" points="{points}"/>')
for a, b in zip(px, py):
    lines.append(f'<circle cx="{a}" cy="{b}" r="3" fill="red"/>')
lines.append("</svg>")

# 3. Output
with open("plot.svg", "w", newline="\n") as f:
    f.write("\n".join(lines) + "\n")
print("Wrote plot.svg with 10 points")
