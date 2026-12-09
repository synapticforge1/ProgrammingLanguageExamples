import axios from 'npm:axios';
import { JSDOM } from 'npm:jsdom';

async function main() {
    const text = "Deno";
    const font = "larry3d";
    const url = `http://www.network-science.de/ascii/ascii.php?TEXT=${text}&FONT=${font}&RICH=no&FORM=left&WIDT=1000`;

    try {
        const response = await axios.get(url);
        let asciiText = response.data;

        const preAscii = "<TD><PRE>";
        const postAscii = "\n</PRE>";
        asciiText = asciiText.substring(asciiText.indexOf(preAscii) + preAscii.length);
        asciiText = asciiText.substring(0, asciiText.indexOf(postAscii));

        // Decode HTML entities
        const dom = new JSDOM('<!DOCTYPE html><body>' + asciiText + '</body>');
        const decodedAsciiText = dom.window.document.body.textContent;

        console.log(decodedAsciiText);
    } catch (error) {
        if (axios.isAxiosError(error)) {
            console.error('Error fetching ASCII art:', (error as Error).message);
        } else if (error instanceof Error) {
            console.error('An unexpected error occurred:', error.message);
        } else {
            console.error('An unexpected error occurred:', error);
        }
    }
}

main();

