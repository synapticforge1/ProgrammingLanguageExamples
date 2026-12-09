#! deno run
import * as base64 from 'npm:base-64';
import fetch from 'npm:node-fetch';
import Buffer from 'npm:buffer';

fetch('http://rosettacode.org/favicon.ico')
  .then(response => response.arrayBuffer())
  .then(buffer => {
    const encoded = base64.encode(Buffer.from(buffer).toString('binary'));
    console.log(encoded);
  });