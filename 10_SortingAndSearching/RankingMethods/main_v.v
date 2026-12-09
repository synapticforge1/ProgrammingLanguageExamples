// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Transliterated from main_rs.rs (Rosetta Code has no V (Vlang) solution in this format). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Entry {
	score int
	name  string
}

fn main() {
	scores := [Entry{44, 'Solomon'}, Entry{42, 'Jason'}, Entry{42, 'Errol'}, Entry{41, 'Garry'},
		Entry{41, 'Bernard'}, Entry{41, 'Barry'}, Entry{39, 'Stephen'}]
	n := scores.len
	names := ['scRank', 'mcRank', 'dRank', 'oRank', 'fRank']
	println('\nScores to be ranked (best first):')
	for e in scores {
		println('        ${e.score} ${e.name}')
	}
	for m in 0 .. 5 {
		println('\n${names[m]}:')
		mut dense := 0
		for i in 0 .. n {
			mut lo := i
			mut hi := i
			for lo > 0 && scores[lo - 1].score == scores[i].score {
				lo--
			}
			for hi < n - 1 && scores[hi + 1].score == scores[i].score {
				hi++
			}
			if i == lo {
				dense++
			}
			if m == 4 {
				twice := lo + hi + 2
				frac := if twice % 2 == 1 { '5' } else { '0' }
				println('  ${twice / 2}.${frac}, [${scores[i].score}, \'${scores[i].name}\']')
			} else {
				rank := match m {
					0 { lo + 1 }
					1 { hi + 1 }
					2 { dense }
					else { i + 1 }
				}
				println('  ${rank:3}, [${scores[i].score}, \'${scores[i].name}\']')
			}
		}
	}
}
