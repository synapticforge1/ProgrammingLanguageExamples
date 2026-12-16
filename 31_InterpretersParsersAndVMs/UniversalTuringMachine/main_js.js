// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// document.write is replaced by console.log, and the rule keys are written out as the machines need them.
function tm(d,s,e,i,b,t,... r) {
	console.log(d)
	if (i<0||i>=t.length) return
	write('*',s,i,t=t.split(''))
	var p={}; r.forEach(e=>((s,r,w,m,n)=>{p[s+'.'+r]={w,n,m:[0,1,-1][1+'RL'.indexOf(m)]}})(... e.split(/[ .:,]+/)))
	for (var n=1; s!=e; n+=1) {
		with (p[s+'.'+t[i]]) t[i]=w,s=n,i+=m
		if (i==-1) i=0,t.unshift(b)
		else if (i==t.length) t[i]=b
		write(n,s,i,t)
	}
	function write(n, s, i, t) {
		var o = s + ' \t '
		t.forEach((c, k) => { o += (k == i ? '[' + c + ']' : c) + ' ' })
		console.log(o)
	}
}

tm( 'incr machine\n',
//	 s    e   i   b    t
	'q0', 'qf', 0, 'B', '111',
//	 s.r: w, m, n
	'q0.1: 1, R, q0',
	'q0.B: 1, S, qf'
)
tm( '\nbusy beaver\n',
	'a', 'halt', 0, '0', '0',
	'a.0: 1, R, b',
	'a.1: 1, L, c',
	'b.0: 1, L, a',
	'b.1: 1, R, b',
	'c.0: 1, L, b',
	'c.1: 1, S, halt'
)
tm( '\nsorting test\n',
	'A', 'STOP', 0, '0', '22212212121212',
	'A.1: 1, R, A',
	'A.2: 3, R, B',
	'A.0: 0, L, E',
	'B.1: 1, R, B',
	'B.2: 2, R, B',
	'B.0: 0, L, C',
	'C.1: 2, L, D',
	'C.2: 2, L, C',
	'C.3: 2, L, E',
	'D.1: 1, L, D',
	'D.2: 2, L, D',
	'D.3: 1, R, A',
	'E.1: 1, L, E',
	'E.0: 0, R, STOP'
)
