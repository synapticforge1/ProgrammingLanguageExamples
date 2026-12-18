// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: reads rsc/rosetta.conf instead of writing and reading a sample, treats a flag's value as text ("false"), and prints like main_py.py.
import os

fn parse_config(text string) map[string][]string {
	mut cfg := map[string][]string{}
	for raw in text.split('\n') {
		line := raw.trim_space()
		if line == '' || line.starts_with('#') || line.starts_with(';') {
			continue
		}
		mut name := ''
		mut value := ''
		if eq := line.index('=') {
			name = line[..eq].trim_space()
			value = line[eq + 1..].trim_space()
		} else {
			// first whitespace separates the name from the value
			mut sp := -1
			for i, c in line {
				if c == ` ` || c == `\t` {
					sp = i
					break
				}
			}
			if sp == -1 {
				name = line
			} else {
				name = line[..sp]
				value = line[sp + 1..].trim_space()
			}
		}
		key := name.to_upper()
		if value == '' {
			cfg[key] = []string{} // boolean flag present
		} else {
			cfg[key] = value.split(',').map(it.trim_space())
		}
	}
	return cfg
}

// A flag with no value is true; "NEEDSPEELING false" gives the text the file holds.
fn flag(cfg map[string][]string, key string, absent string) string {
	if key !in cfg {
		return absent
	}
	if cfg[key].len == 0 {
		return 'true'
	}
	return cfg[key][0]
}

fn main() {
	cfg := parse_config(os.read_file('rsc/rosetta.conf') or { panic(err) })
	fullname := cfg['FULLNAME'][0]
	favouritefruit := cfg['FAVOURITEFRUIT'][0]
	otherfamily := cfg['OTHERFAMILY']
	println('Needs Peeling:\n${flag(cfg, 'NEEDSPEELING', 'true')}\n')
	println('Full Name:\n${fullname}\n')
	println('Favorite Fruit:\n${favouritefruit}\n')
	println('Seeds Removed:\n${flag(cfg, 'SEEDSREMOVED', 'false')}\n')
	println("Other Family:\n[${otherfamily.map("'" + it + "'").join(', ')}]\n")
}
