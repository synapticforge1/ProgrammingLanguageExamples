function radians(degrees: number): number {
    return degrees * (Math.PI / 180);
}

function degrees(radians: number): number {
    return radians * (180 / Math.PI);
}

(function main() {
    const rad: number = Math.PI / 4;
    const deg: number = 45.0;

    console.log("Sine:", Math.sin(rad), Math.sin(radians(deg)));
    console.log("Cosine:", Math.cos(rad), Math.cos(radians(deg)));
    console.log("Tangent:", Math.tan(rad), Math.tan(radians(deg)));

    const arcsine: number = Math.asin(Math.sin(rad));
    console.log("Arcsine:", arcsine, degrees(arcsine));

    const arccosine: number = Math.acos(Math.cos(rad));
    console.log("Arccosine:", arccosine, degrees(arccosine));

    const arctangent: number = Math.atan(Math.tan(rad));
    console.log("Arctangent:", arctangent, degrees(arctangent));
})()