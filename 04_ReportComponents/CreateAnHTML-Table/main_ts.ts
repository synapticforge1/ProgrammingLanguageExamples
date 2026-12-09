function rand9999(): number {
        return Math.floor(Math.random() * (9999 - 1000 + 1)) + 1000;
    }
    
    function tag(attr: string = '', kwargs: { [key: string]: string }): string {
        for (const [tag, txt] of Object.entries(kwargs)) {
            return `<${tag}${attr}>${txt}</${tag}>`;
        }
        return '';
    }
    
    (function main(): void {
        const header = tag('', { tr: ',X,Y,Z'.split(',').map(txt => tag('', { th: txt })).join('') }) + '\n';
        const rows = Array.from({ length: 5 }, (_, i) => 
            tag('', { tr: tag(' style="font-weight: bold;"', { td: (i + 1).toString() }) +
                Array.from({ length: 3 }, () => tag('', { td: rand9999().toString() })).join('')
            })
        ).join('\n');
        const table = tag('', { table: '\n' + header + rows + '\n' });
        console.log(table);
    })()  