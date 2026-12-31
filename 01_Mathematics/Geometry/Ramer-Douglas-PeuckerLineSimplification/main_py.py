# Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import json
import math

class LineString:
    def __init__(self, coordinates):
        self.coordinates = coordinates

    def simplify(self, tolerance, preserve_topology=True):
        if len(self.coordinates) <= 2:
            return LineString(self.coordinates)

        def simplify_dp(start, end):
            max_distance = 0.0
            index = 0

            for i in range(start + 1, end):
                distance = self._perpendicular_distance(
                    self.coordinates[i],
                    self.coordinates[start],
                    self.coordinates[end]
                )

                if distance > max_distance:
                    max_distance = distance
                    index = i

            if max_distance > tolerance:
                results1 = simplify_dp(start, index)
                results2 = simplify_dp(index, end)
                # Combine results, removing the duplicate middle point
                return results1[:-1] + results2
            else:
                return [start, end]

        simplified_indices = simplify_dp(0, len(self.coordinates) - 1)
        new_coords = [self.coordinates[i] for i in simplified_indices]
        return LineString(new_coords)

    def _perpendicular_distance(self, point, line_start, line_end):
        dx = line_end[0] - line_start[0]
        dy = line_end[1] - line_start[1]

        mag = math.sqrt(dx * dx + dy * dy)
        if mag > 0:
            return abs((point[1] - line_start[1]) * dx - (point[0] - line_start[0]) * dy) / mag
        return 0.0

    def __str__(self):
        # json.dumps ensures the output matches JS style [0, 0] format
        return f"LineString {json.dumps(self.coordinates)}"

def main():
    line = LineString([
        [0, 0], [1, 0.1], [2, -0.1], [3, 5], [4, 6],
        [5, 7], [6, 8.1], [7, 9], [8, 9], [9, 9]
    ])
    print(line.simplify(1.0, False))

if __name__ == "__main__":
    main()