#! deno run

var st = performance.now();
for (var i = 1; i < 100000+1; i++){
  var text = new TextEncoder().encode(i+" ")
  Deno.writeAllSync(Deno.stdout,text);}
console.log(" ");
console.log(performance.now()-st+" ms");
