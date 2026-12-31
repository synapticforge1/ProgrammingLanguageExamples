// Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): a space after each comma, as json.dumps writes it (toString adds it to JSON.stringify).
class LineString {
        private coordinates: number[][];
    
        constructor(coords: number[][]) {
            this.coordinates = coords;
        }
    
        simplify(tolerance: number, preserveTopology: boolean = true): LineString {
            // This is a basic implementation of the Ramer-Douglas-Peucker algorithm
            if (this.coordinates.length <= 2) {
                return new LineString(this.coordinates);
            }
    
            const simplifyDp = (start: number, end: number): number[] => {
                let maxDistance = 0;
                let index = 0;
    
                for (let i = start + 1; i < end; i++) {
                    const distance = this.perpendicularDistance(
                        this.coordinates[i],
                        this.coordinates[start],
                        this.coordinates[end]
                    );
    
                    if (distance > maxDistance) {
                        maxDistance = distance;
                        index = i;
                    }
                }
    
                if (maxDistance > tolerance) {
                    const results1 = simplifyDp(start, index);
                    const results2 = simplifyDp(index, end);
    
                    return [...results1.slice(0, -1), ...results2];
                } else {
                    return [start, end];
                }
            };
    
            const simplified = simplifyDp(0, this.coordinates.length - 1);
            return new LineString(simplified.map(i => this.coordinates[i]));
        }
    
        private perpendicularDistance(point: number[], lineStart: number[], lineEnd: number[]): number {
            const dx = lineEnd[0] - lineStart[0];
            const dy = lineEnd[1] - lineStart[1];
    
            const mag = Math.sqrt(dx * dx + dy * dy);
            if (mag > 0) {
                return Math.abs((point[1] - lineStart[1]) * dx - (point[0] - lineStart[0]) * dy) / mag;
            }
            return 0;
        }
    
        toString(): string {
            return `LineString ${JSON.stringify(this.coordinates).replace(/,/g, ", ")}`;
        }
    }
    
    function main(): void {
        const line = new LineString([
            [0, 0], [1, 0.1], [2, -0.1], [3, 5], [4, 6],
            [5, 7], [6, 8.1], [7, 9], [8, 9], [9, 9]
        ]);
        console.log(line.simplify(1.0, false).toString());
    }
    
    main();
    
    