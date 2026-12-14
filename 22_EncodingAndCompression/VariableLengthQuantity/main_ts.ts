// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function tobits(n: number, _group: number = 8, _sep: string = '_', _pad: boolean = false): string {
        let bits = n.toString(2).split('').reverse().join('');
        let answer: string;
    
        if (_pad) {
            bits = n.toString(2).padStart(Math.ceil(bits.length / _group) * _group, '0').split('').reverse().join('');
            answer = bits.match(new RegExp(`.{1,${_group}}`, 'g'))!.join(_sep).split('').reverse().join('');
            answer = '0'.repeat(_sep.length - 1) + answer;
        } else {
            answer = bits.match(new RegExp(`.{1,${_group}}`, 'g'))!.join(_sep).split('').reverse().join('');
        }
    
        return answer;
}
    
function tovlq(n: number): string {
        return tobits(n, 7, '1_', true);
}
    
function toint(vlq: string): number {
        return parseInt(vlq.split('_1').join(''), 2);
}
    
function vlqsend(vlq: string): void {
        vlq.split('_').reverse().forEach((byte, i) => {
            console.log(`Sent byte ${i.toString().padStart(3)}: 0x${parseInt(byte, 2).toString(16).padStart(2, '0')}`);
        });
}
    
(function main(): void {
        const numbers = [254, 255, 256, 257, -2 + (1 << 16), -1 + (1 << 16), 1 << 16, 1 + (1 << 16), 0x200000, 0x1fffff];
        
        for (const n of numbers) {
            console.log(`int: ${n.toString().padStart(7)} bin: ${tobits(n, 8, '_', true).padStart(26)} vlq: ${tovlq(n).padStart(35)} vlq->int: ${toint(tovlq(n)).toString().padStart(7)}`);
        }
})()  