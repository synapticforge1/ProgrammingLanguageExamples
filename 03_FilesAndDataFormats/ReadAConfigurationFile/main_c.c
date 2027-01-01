// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Transliterated from main_py.py (the Rosetta Code C solution needs the libconfini library, which is not available here). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): the list text has room for a line of nothing but commas, which grows to four characters for each comma.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_ITEMS 16
#define MAX_LINE 512

// An ordered map of printable values, like the Python dict: a key keeps the position it first got.
static char *keys[MAX_ITEMS];
static char *values[MAX_ITEMS];
static int count = 0;

static void put(const char *key, const char *value) {
	for (int i = 0; i < count; i++) {
		if (strcmp(keys[i], key) == 0) {
			free(values[i]);
			values[i] = strdup(value);
			return;
		}
	}
	keys[count] = strdup(key);
	values[count] = strdup(value);
	count++;
}

static char *trim(char *s) {
	while (*s == ' ' || *s == '\t' || *s == '\r' || *s == '\n') s++;
	char *end = s + strlen(s);
	while (end > s && (end[-1] == ' ' || end[-1] == '\t' || end[-1] == '\r' || end[-1] == '\n')) *--end = '\0';
	return s;
}

int main(void) {
	FILE *f = fopen("rsc/rosetta.conf", "r");
	if (!f) {
		printf("Error: Configuration file not found: rsc/rosetta.conf\n");
		return 0;
	}
	put("Needs Peeling", "true");

	char raw[MAX_LINE];
	while (fgets(raw, sizeof raw, f)) {
		char *line = trim(raw);
		if (line[0] == '\0' || line[0] == '#' || line[0] == ';') continue;

		char *value = strchr(line, ' ');
		if (value) *value++ = '\0'; else value = line + strlen(line);
		const char *key = line;

		if (strcmp(key, "FULLNAME") == 0) {
			put("Full Name", value);
		} else if (strcmp(key, "FAVOURITEFRUIT") == 0) {
			put("Favorite Fruit", value);
		} else if (strcmp(key, "NEEDSPEELING") == 0) {
			put("Needs Peeling", value);
		} else if (strcmp(key, "SEEDSREMOVED") == 0) {
			put("Seeds Removed", value);
		} else if (strcmp(key, "OTHERFAMILY") == 0) {
			char list[5 * MAX_LINE] = "[";
			char *rest = value;
			for (;;) {
				char *comma = strchr(rest, ',');
				if (comma) *comma = '\0';
				if (list[1] != '\0') strcat(list, ", ");
				strcat(list, "'");
				strcat(list, trim(rest));
				strcat(list, "'");
				if (!comma) break;
				rest = comma + 1;
			}
			strcat(list, "]");
			put("Other Family", list);
		} else {
			printf("Encountered unexpected key %s=%s\n", key, value);
		}
	}
	fclose(f);

	for (int i = 0; i < count; i++) {
		printf("%s:\n%s\n\n", keys[i], values[i]);
	}
	return 0;
}
