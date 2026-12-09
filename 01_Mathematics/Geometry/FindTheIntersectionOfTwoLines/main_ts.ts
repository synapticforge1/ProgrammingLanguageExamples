function lineIntersect(
        Ax1: number, Ay1: number, Ax2: number, Ay2: number,
        Bx1: number, By1: number, Bx2: number, By2: number
    ): [number, number] | undefined {
        const d = (By2 - By1) * (Ax2 - Ax1) - (Bx2 - Bx1) * (Ay2 - Ay1);
        
        if (d !== 0) {
            const uA = ((Bx2 - Bx1) * (Ay1 - By1) - (By2 - By1) * (Ax1 - Bx1)) / d;
            const uB = ((Ax2 - Ax1) * (Ay1 - By1) - (Ay2 - Ay1) * (Ax1 - Bx1)) / d;
    
            if (0 <= uA && uA <= 1 && 0 <= uB && uB <= 1) {
                const x = Ax1 + uA * (Ax2 - Ax1);
                const y = Ay1 + uA * (Ay2 - Ay1);
                return [x, y];
            }
        }
        
        return undefined;
    }
    
    // Main execution
   (function main() {
        const [a, b] = [4, 0];
        const [c, d] = [6, 10];  // try [6, 4] for non-intersecting test
        const [e, f] = [0, 3];
        const [g, h] = [10, 7];
    
        const pt = lineIntersect(a, b, c, d, e, f, g, h);
        console.log(pt);
    })();