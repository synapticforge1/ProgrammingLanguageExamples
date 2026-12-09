function trString(oldString: string, repDict: Map<string, Map<number, string>>): string {
    const seen = new Map<string, number>();
    const newChars: string[] = [];
    
    for (const c of oldString) {
        seen.set(c, (seen.get(c) || 0) + 1);
        const i = seen.get(c)!;
        newChars.push(repDict.has(c) && repDict.get(c)!.has(i) ? repDict.get(c)!.get(i)! : c);
    }
    
    return newChars.join('');
}

const rep = new Map<string, Map<number, string>>([
    ['a', new Map([[1, 'A'], [2, 'B'], [4, 'C'], [5, 'D']])],
    ['b', new Map([[1, 'E']])],
    ['r', new Map([[2, 'F']])]
]);

console.log('abracadabra ->', trString('abracadabra', rep));