(function main() {
        const s: number[] = [1, 2, 2, 3, 4, 4, 5];
        
        let prev: number | undefined;
        
        for (let i = 0; i < s.length; i++) {
            const curr = s[i];
            if (i > 0 && curr === prev) {
                console.log(i);
            }
            prev = curr;
        }
})() 