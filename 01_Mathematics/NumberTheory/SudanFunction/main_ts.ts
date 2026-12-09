function F(n: number, x: number, y: number): number {
        if (n === 0) {
          return x + y;
        } else if (y === 0) {
          return x;
        } else {
          return F(n - 1, F(n, x, y - 1), F(n, x, y - 1) + y);
        }
      }

(function main(){
      console.log("F(1,3,3) = ", F(1, 3, 3));
})()  