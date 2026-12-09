function toFraction(x: number): string {
    if (x < 0) {
        return "-" + toFraction(-x);
    }
    const tolerance = 1.0E-6;
    let h1 = 1.0;
    let h2 = 0.0;
    let k1 = 0.0;
    let k2 = 1.0;
    let b = x;
    do {
        const a = Math.floor(b);
        let aux = h1;
        h1 = a * h1 + h2;
        h2 = aux;
        aux = k1;
        k1 = a * k1 + k2;
        k2 = aux;
        b = 1 / (b - a);
    } while (Math.abs(x - h1 / k1) > x * tolerance);

    return `${Math.round(h1)}/${Math.round(k1)}`;
}

(function main() {
    const floats = [0.9054054, 0.518518, 0.75];
    for (const d of floats) {
        const fraction = toFraction(d);
        console.log(`${d} ${fraction}`);
    }

    const strings = "0.9054054 0.518518 0.75".split(" ");
    for (const s of strings) {
        const fraction = toFraction(parseFloat(s));
        console.log(`${s} ${fraction}`);
    }
})();