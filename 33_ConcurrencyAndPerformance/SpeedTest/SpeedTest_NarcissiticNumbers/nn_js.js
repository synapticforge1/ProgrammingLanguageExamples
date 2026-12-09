let milliseconds = Date.now();
function isnarcissist(x) {
    var b = 0;
    var xs = x.toString();
    var l = xs.length;
    for (let i=0;i<l+1;i++) {
        b += (Number(xs.charAt(i)))**l;
    }
    if (x == b) {
        return true;
    } else {
        return false;
    }
}

var n = 28;
var cnt = 1;
var i = 0;
console.log("Finding the first ", n, " Narcissistic numbers:");
while (cnt < n+1){
    if (isnarcissist(i) == true) {
        console.log(cnt,", ",i);
        cnt += 1;
    }
    i++;
}
console.log("");
console.log(Date.now()-milliseconds+" ms");