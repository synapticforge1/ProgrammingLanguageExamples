// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Existing C version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given. Also fixed: both text buffers start as empty strings (strcat on realloc(NULL) memory crashed), includefile returns only the replacement for the include (it returned the rest of the text too, so the text grew without end), and pos is no longer recomputed from freed memory.
// Changed (D99): a file name of 1024 characters or more is skipped with a warning, and after 1000 includes the program stops: a file that includes itself never ended.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_BUFFER 1024
#define MAX_INCLUDES 1000

char* includefile(const char* s) {
    char* start = strstr(s, "include(\"");
    char* result = strdup(s);
    if (start) { char* e = strstr(start + 9, "\")"); if (e) { size_t n = e + 2 - start; free(result); result = malloc(n + 1); memcpy(result, start, n); result[n] = 0; } }
    if (start) {
        char* end = strstr(start + 9, "\")");
        if (end) {
            int filename_len = end - (start + 9);
            char filename[MAX_BUFFER];
            if (filename_len >= MAX_BUFFER) {
                fprintf(stderr, "Warning: file name too long\n");
                return result;
            }
            strncpy(filename, start + 9, filename_len);
            filename[filename_len] = '\0';

            FILE* file = fopen(filename, "r");
            if (file) {
                char* content = calloc(1, 1);
                size_t content_size = 0;
                char buffer[MAX_BUFFER];

                while (fgets(buffer, sizeof(buffer), file) != NULL) {
                    content_size += strlen(buffer);
                    content = realloc(content, content_size + 1);
                    if (content == NULL) {
                        fprintf(stderr, "Memory allocation failed\n");
                        fclose(file);
                        return result;
                    }
                    strcat(content, buffer);
                }

                fclose(file);

                int prefix_len = 0;
                int suffix_len = 0;
                char* new_result = malloc(prefix_len + strlen(content) + suffix_len + 1);
                if (new_result == NULL) {
                    fprintf(stderr, "Memory allocation failed\n");
                    free(content);
                    return result;
                }

                strncpy(new_result, s, prefix_len);
                new_result[prefix_len] = '\0';
                strcat(new_result, content);

                free(content);
                free(result);
                result = new_result;
            } else {
                fprintf(stderr, "Warning: Unable to open file %s\n", filename);
            }
        }
    }
    return result;
}

int main(int argc, char* argv[]) {
    FILE* infile = fopen((argc > 1) ? argv[1] : "rsc/input.txt", "r");
    FILE* outfile = (argc > 2) ? fopen(argv[2], "w") : stdout;

    if (infile == NULL) {
        fprintf(stderr, "Error opening input file\n");
        return 1;
    }

    if (outfile == NULL) {
        fprintf(stderr, "Error opening output file\n");
        fclose(infile);
        return 1;
    }

    char* input_text = calloc(1, 1);
    size_t input_size = 0;
    char buffer[MAX_BUFFER];

    while (fgets(buffer, sizeof(buffer), infile) != NULL) {
        input_size += strlen(buffer);
        input_text = realloc(input_text, input_size + 1);
        if (input_text == NULL) {
            fprintf(stderr, "Memory allocation failed\n");
            fclose(infile);
            fclose(outfile);
            return 1;
        }
        strcat(input_text, buffer);
    }

    char* output = strdup(input_text);
    char* pos = output;
    int includes = 0;

    while ((pos = strstr(pos, "include(\"")) != NULL) {
        char* end = strstr(pos + 9, "\")");
        if (end) {
            if (++includes > MAX_INCLUDES) {
                fprintf(stderr, "Error: more than %d includes\n", MAX_INCLUDES);
                return 1;
            }
            int len = end - pos + 2;
            char* included = includefile(pos);
            size_t new_len = strlen(output) - len + strlen(included);
            char* new_output = malloc(new_len + 1);

            if (new_output == NULL) {
                fprintf(stderr, "Memory allocation failed\n");
                free(output);
                free(input_text);
                fclose(infile);
                fclose(outfile);
                return 1;
            }

            strncpy(new_output, output, pos - output);
            new_output[pos - output] = '\0';
            strcat(new_output, included);
            strcat(new_output, end + 2);

            size_t off = pos - output;
            if (strlen(included) == (size_t)len && strncmp(included, pos, len) == 0) off += len; // file missing: skip this include
            free(included);
            free(output);
            output = new_output;
            pos = output + off;
        } else {
            break;
        }
    }

    fprintf(outfile, "%s", output);

    free(output);
    free(input_text);
    fclose(infile);
    fclose(outfile);

    return 0;
}

