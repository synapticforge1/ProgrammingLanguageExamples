#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main() {
    char data[] = "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=";
    int data_len = strlen(data);
    int output_len = 4 * ((data_len + 2) / 3); // Base64 decoding length
    char *decoded_data = (char *)malloc(output_len);

    if (decoded_data == NULL) {
        fprintf(stderr, "Memory allocation failed\n");
        return 1;
    }

    // Assuming the function 'base64_decode' exists and is implemented correctly
    // This function should take the base64 encoded data, its length, the output buffer, and the output length
    // and return the length of the decoded string or a negative value if an error occurred.
    int decoded_len = base64_decode(data, data_len, decoded_data, output_len);

    if (decoded_len < 0) {
        fprintf(stderr, "Base64 decoding failed\n");
        free(decoded_data);
        return 1;
    }

    // Add a null terminator to the decoded string
    decoded_data[decoded_len] = '\0';

    printf("%s\n", decoded_data);

    free(decoded_data);
    return 0;
}