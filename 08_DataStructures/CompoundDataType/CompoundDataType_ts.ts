#! bun run --bun
class Point<T> {
        x: T;
        y: T;
    
        constructor(x: T, y: T) {
            this.x = x;
            this.y = y;
        }
}
    
function main() {
        let p = new Point<number>(1.0, 2.5); // p is of type Point<number>
        console.log(`x=${p.x}, y=${p.y}`);
}
    
main();
    
    
    