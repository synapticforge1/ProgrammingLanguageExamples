#!/usr/bin/env bun

var st = performance.now();
for (var i = 1; i < 100000+1; i++){
  process.stdout.write(i+" ");}
console.log(" ");
console.log(performance.now()-st+" ms");
