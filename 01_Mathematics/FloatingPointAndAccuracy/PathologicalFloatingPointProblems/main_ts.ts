// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: rounding is half even like Python decimal (so the 500-digit bank results agree), and values print with 16 decimals (half up) instead of toNumber().
// @ts-ignore
import Decimal from 'npm:decimal.js@10.6.0';

Decimal.set({ precision: 500, rounding: Decimal.ROUND_HALF_EVEN });

function fixed16(x: Decimal): string {
    return x.toFixed(16, Decimal.ROUND_HALF_UP);
}

function mullerSeq(n: number): Decimal {
    const seq: Decimal[] = [new Decimal(0), new Decimal(2), new Decimal(-4)];
    for (let i = 3; i <= n; i++) {
        const nextValue = new Decimal(111).minus(
            new Decimal(1130).dividedBy(seq[i-1])
        ).plus(
            new Decimal(3000).dividedBy(seq[i-1].times(seq[i-2]))
        );
        seq.push(nextValue);
    }
    return seq[n];
}

function bank(years: number): Decimal {
    const e = new Decimal('2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351');
    let balance = e.minus(1);
    for (let year = 1; year <= years; year++) {
        balance = balance.times(year).minus(1);
    }
    return balance;
}

function rump(genericA: number, genericB: number): Decimal {
    const a = new Decimal(genericA);
    const b = new Decimal(genericB);
    const fractionalResult = new Decimal('333.75').times(b.pow(6))
        .plus(a.pow(2).times(
            new Decimal(11).times(a.pow(2)).times(b.pow(2))
                .minus(b.pow(6))
                .minus(new Decimal(121).times(b.pow(4)))
                .minus(2)
        ))
        .plus(new Decimal('5.5').times(b.pow(8)))
        .plus(a.dividedBy(new Decimal(2).times(b)));
    return fractionalResult;
}

function main() {
    for (const n of [3, 4, 5, 6, 7, 8, 20, 30, 50, 100]) {
        console.log(`${n.toString().padStart(4)} -> ${fixed16(mullerSeq(n))}`);
    }
    console.log();

    console.log("Bank balance after 25 years = ", fixed16(bank(25)));
    console.log();

    for (let year = 200; year <= 255; year += 5) {
        console.log(year, '->', fixed16(bank(year)));
    }
    console.log();

    console.log("rump(77617, 33096) = ", fixed16(rump(77617.0, 33096.0)));
}

main();

