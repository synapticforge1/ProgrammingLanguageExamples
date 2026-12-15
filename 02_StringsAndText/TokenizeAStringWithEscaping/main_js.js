// Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (console output instead of document.write). See ATTRIBUTION.md.
function tokenize(s, esc, sep) {
	for (var a=[], t='', i=0, e=s.length; i<e; i+=1) {
		var c = s.charAt(i)
		if (c == esc) t+=s.charAt(++i)
		else if (c != sep) t+=c
		else a.push(t), t=''		
	}
	a.push(t)
	return a
}

var s = 'one^|uno||three^^^^|four^^^|^cuatro|'
var a = tokenize(s,'^','|')
console.log('[' + a.map(function (t) { return "'" + t + "'" }).join(', ') + ']')
