(function main() {
    const data = JSON.parse('{ "foo": 1, "bar": [10, "apples"] }');
    const sample: { [key: string]: number[] | string } = { "blue": [1, 2], "ocean": "water" };
    const jsonString: string = JSON.stringify(sample);
    
    console.log(jsonString);
    console.log(sample);
    console.log(data);
})()