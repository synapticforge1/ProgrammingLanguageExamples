// @ts-ignore
import { randomNormal } from 'npm:d3-random';

(function main(): void {
    const mean: number = 50;
    const stddev: number = 4;
    const size: number = 100000;
    
    const randomGauss = randomNormal(mean, stddev);
    const data: number[] = Array.from({ length: size }, () => randomGauss());

    const mn: number = data.reduce((sum, value) => sum + value, 0) / size;
    const sd: number = Math.sqrt(
        data.reduce((sum, value) => sum + value * value, 0) / size -
        Math.pow(data.reduce((sum, value) => sum + value, 0) / size, 2)
    );

    console.log(`Sample mean = ${mn}; Stddev = ${sd}; max = ${Math.max(...data)}; min = ${Math.min(...data)} for ${size} values`);

    // Histogram calculation
    const binCount = 50;
    const min = Math.min(...data);
    const max = Math.max(...data);
    const binWidth = (max - min) / binCount;
    const bins = Array(binCount).fill(0);

    data.forEach(value => {
        const binIndex = Math.min(Math.floor((value - min) / binWidth), binCount - 1);
        bins[binIndex]++;
    });

    console.log("Histogram data:");
    bins.forEach((count, index) => {
        const binStart = min + index * binWidth;
        const binEnd = binStart + binWidth;
        console.log(`Bin ${index + 1}: [${binStart.toFixed(2)}, ${binEnd.toFixed(2)}] Count: ${count}`);
    });
})()