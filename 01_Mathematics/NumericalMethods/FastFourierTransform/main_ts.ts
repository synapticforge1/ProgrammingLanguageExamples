// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): built-in functions replace the npm package.
// Changed (D92): fields are declared in the class body, because Node only strips types.

class Complex {
    real: number;
    imag: number;

    constructor(real: number, imag: number) {
        this.real = real;
        this.imag = imag;
    }

    plus(other: Complex): Complex {
        return new Complex(this.real + other.real, this.imag + other.imag);
    }

    minus(other: Complex): Complex {
        return new Complex(this.real - other.real, this.imag - other.imag);
    }

    times(other: Complex): Complex {
        return new Complex(
            this.real * other.real - this.imag * other.imag,
            this.real * other.imag + this.imag * other.real
        );
    }

    abs(): number {
        return Math.sqrt(this.real * this.real + this.imag * this.imag);
    }
}

function fft(x: number[]): Complex[] {
    const N = x.length;
    if (N <= 1) return x.map(val => new Complex(val, 0));

    const even = fft(x.filter((_, index) => index % 2 === 0));
    const odd = fft(x.filter((_, index) => index % 2 !== 0));

    const T = Array(N / 2).fill(null).map((_, k) => {
        const angle = -2 * Math.PI * k / N;
        return new Complex(Math.cos(angle), Math.sin(angle)).times(odd[k]);
    });

    return [
        ...Array(N / 2).fill(null).map((_, k) => even[k].plus(T[k])),
        ...Array(N / 2).fill(null).map((_, k) => even[k].minus(T[k]))
    ];
}

(function main() {
    const result = fft([1, 1, 1, 1, 0, 0, 0, 0]);
    console.log(result.map(c => c.abs().toFixed(3)).join(' '));
})();
