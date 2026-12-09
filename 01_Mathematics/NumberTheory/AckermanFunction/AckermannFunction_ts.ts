function ack(m: number, n: number): number {
    if (m==0) return n + 1;
    else if (n==0) return ack(m - 1, 1);
    else return ack(m - 1, ack(m, n - 1));} 
(function main(): void {
    for (let m = 0; m <= 4; m++) {
        for (let n = 0; n < 5 - m; n++) {
            console.log(`A(${m}, ${n}) = ${ack(m, n)}`);}}}).call(this);