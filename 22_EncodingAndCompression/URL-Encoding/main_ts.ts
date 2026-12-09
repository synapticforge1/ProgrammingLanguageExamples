// @ts-ignore
import utf8 from 'npm:utf8';

(function main() {
    const url = "http://foo bar/";
    const encodedUrl = encodeURIComponent(utf8.encode(url));
    console.log(encodedUrl);
})()