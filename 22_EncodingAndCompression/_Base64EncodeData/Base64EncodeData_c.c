#include <stdio.h>
#include <stdlib.h>
#include <curl/curl.h>
#include <openssl/bio.h>
#include <openssl/evp.h>

size_t write_data(void *ptr, size_t size, size_t nmemb, FILE *stream) {
    size_t written = fwrite(ptr, size, nmemb, stream);
    return written;
}

char *base64_encode(const unsigned char *input, int length) {
    BIO *bmem, *b64;
    BUF_MEM *bptr;
    b64 = BIO_new(BIO_f_base64());
    bmem = BIO_new(BIO_s_mem());
    b64 = BIO_push(b64, bmem);
    BIO_write(b64, input, length);
    BIO_flush(b64);
    BIO_get_mem_ptr(b64, &bptr);

    char *buff = (char *)malloc(bptr->length);
    memcpy(buff, bptr->data, bptr->length - 1);
    buff[bptr->length - 1] = 0;

    BIO_free_all(b64);

    return buff;
}

int main(void) {
    CURL *curl;
    FILE *fp;
    CURLcode res;
    char *url = "http://rosettacode.org/favicon.ico";
    char outfilename[FILENAME_MAX] = "favicon.ico";
    char *encoded_data;
    long file_len;
    unsigned char *buffer;

    curl_global_init(CURL_GLOBAL_ALL);
    curl = curl_easy_init();
    if (curl) {
        fp = fopen(outfilename, "wb");
        if (!fp) {
            perror("Cannot open file for writing");
            return 1;
        }
        curl_easy_setopt(curl, CURLOPT_URL, url);
        curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, write_data);
        curl_easy_setopt(curl, CURLOPT_WRITEDATA, fp);
        res = curl_easy_perform(curl);
        curl_easy_cleanup(curl);
        fclose(fp);
        if (res != CURLE_OK) {
            fprintf(stderr, "curl_easy_perform() failed: %s\n", curl_easy_strerror(res));
            return 1;
        }

        // Read the downloaded file into a buffer
        fp = fopen(outfilename, "rb");
        if (!fp) {
            perror("Cannot open file for reading");
            return 1;
        }
        fseek(fp, 0, SEEK_END);
        file_len = ftell(fp);
        rewind(fp);
        buffer = (unsigned char *)malloc(file_len * sizeof(unsigned char));
        fread(buffer, file_len, 1, fp);
        fclose(fp);

        // Encode the buffer to base64
        encoded_data = base64_encode(buffer, file_len);
        printf("%s\n", encoded_data);

        // Clean up
        free(buffer);
        free(encoded_data);
    }
    curl_global_cleanup();
    return 0;
}