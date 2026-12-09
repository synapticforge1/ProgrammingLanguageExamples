(function main(){
        console.log(['abc', 'ABC', '123'].map((_, i) => 
                ['abc', 'ABC', '123'].map(str => str[i]).join('')
        ).join('\n'));
})();
    