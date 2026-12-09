#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_BUFFER 1024

char* includefile(const char* s) {
    char* result = strdup(s);
    char* start = strstr(s, "include(\"");
    if (start) {
        char* end = strstr(start + 9, "\")");
        if (end) {
            int filename_len = end - (start + 9);
            char filename[MAX_BUFFER];
            strncpy(filename, start + 9, filename_len);
            filename[filename_len] = '\0';

            FILE* file = fopen(filename, "r");
            if (file) {
                char* content = NULL;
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

                int prefix_len = start - s;
                int suffix_len = strlen(end + 2);
                char* new_result = malloc(prefix_len + strlen(content) + suffix_len + 1);
                if (new_result == NULL) {
                    fprintf(stderr, "Memory allocation failed\n");
                    free(content);
                    return result;
                }

                strncpy(new_result, s, prefix_len);
                new_result[prefix_len] = '\0';
                strcat(new_result, content);
                strcat(new_result, end + 2);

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
    FILE* infile = (argc > 1) ? fopen(argv[1], "r") : stdin;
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

    char* input_text = NULL;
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

    while ((pos = strstr(pos, "include(\"")) != NULL) {
        char* end = strstr(pos + 9, "\")");
        if (end) {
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

            free(included);
            free(output);
            output = new_output;
            pos = output + (pos - output);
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

