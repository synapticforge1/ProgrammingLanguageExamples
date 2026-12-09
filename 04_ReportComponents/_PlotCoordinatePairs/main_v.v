// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

fn plot(path string, x []int, y10 []int) ! {
	mut lines := []string{}
	lines << '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="300" viewBox="0 0 400 300">'
	lines << '<rect width="400" height="300" fill="white"/>'
	lines << '<line x1="40" y1="260" x2="380" y2="260" stroke="black"/>'
	lines << '<line x1="40" y1="260" x2="40" y2="20" stroke="black"/>'
	for xi in x {
		lines << '<text x="${40 + 36 * xi}" y="276" font-size="11" text-anchor="middle">${xi}</text>'
	}
	for v := 0; v <= 200; v += 50 {
		lines << '<text x="34" y="${260 - v * 12 / 10 + 4}" font-size="11" text-anchor="end">${v}</text>'
	}
	mut pts := []string{}
	for i, xi in x {
		pts << '${40 + 36 * xi},${260 - (y10[i] * 12 + 50) / 100}'
	}
	lines << '<polyline fill="none" stroke="blue" points="${pts.join(' ')}"/>'
	for i, xi in x {
		lines << '<circle cx="${40 + 36 * xi}" cy="${260 - (y10[i] * 12 + 50) / 100}" r="3" fill="red"/>'
	}
	lines << '</svg>'
	os.write_file(path, lines.join('\n') + '\n')!
}

fn main() {
	x := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
	// y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
	y10 := [27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800]
	plot('plot.svg', x, y10) or { panic(err) }
	println('Wrote plot.svg with ${x.len} points')
}
