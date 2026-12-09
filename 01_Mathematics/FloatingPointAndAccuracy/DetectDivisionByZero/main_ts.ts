function divCheck(x: number, y: number): number | string {
        if (y === 0) {
                return "Attempt to divide by zero";
        } else {
                return x / y;
        }
}
    
(function main() {
        console.log(divCheck(0, 40));
        console.log(divCheck(40, 0));
})(); 