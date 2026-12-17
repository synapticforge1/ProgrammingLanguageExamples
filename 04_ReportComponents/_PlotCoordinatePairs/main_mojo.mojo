# Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed (D16): plots the task's data and writes plot.svg instead of opening a window.


def main() raises:
    # 1. Generate Data (y held as integer tenths so all arithmetic is integer)
    var x_data = List[Int]()
    for i in range(10):
        x_data.append(i)
    var y_data: List[Int] = [27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800]

    # 2. Prepare the SVG
    var px = List[Int]()
    var py = List[Int]()
    for i in range(10):
        px.append(40 + 36 * x_data[i])
        py.append(260 - (y_data[i] * 12 + 50) // 100)

    var lines = List[String]()
    lines.append('<svg xmlns="http://www.w3.org/2000/svg" width="400" height="300" viewBox="0 0 400 300">')
    lines.append('<rect width="400" height="300" fill="white"/>')
    lines.append('<line x1="40" y1="260" x2="380" y2="260" stroke="black"/>')
    lines.append('<line x1="40" y1="260" x2="40" y2="20" stroke="black"/>')
    for x in x_data:
        lines.append('<text x="' + String(40 + 36 * x) + '" y="276" font-size="11" text-anchor="middle">' + String(x) + "</text>")
    for v in range(0, 201, 50):
        lines.append('<text x="34" y="' + String(260 - v * 12 // 10 + 4) + '" font-size="11" text-anchor="end">' + String(v) + "</text>")
    var points = String()
    for i in range(10):
        if i > 0:
            points += " "
        points += String(px[i]) + "," + String(py[i])
    lines.append('<polyline fill="none" stroke="blue" points="' + points + '"/>')
    for i in range(10):
        lines.append('<circle cx="' + String(px[i]) + '" cy="' + String(py[i]) + '" r="3" fill="red"/>')
    lines.append("</svg>")

    # 3. Output
    var out = String()
    for i in range(len(lines)):
        out += lines[i] + "\n"
    with open("plot.svg", "w") as f:
        f.write(out)
    print("Wrote plot.svg with 10 points")
