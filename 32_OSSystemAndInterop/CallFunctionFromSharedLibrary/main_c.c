// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to load the library built by verify (D45) on Windows and Linux. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#ifdef _WIN32
#include <windows.h>
#define LIB_NAME "fakeimglib.dll"
#else
#include <dlfcn.h>
#define LIB_NAME "libfakeimglib.so"
#endif

int myopenimage(const char *in)
{
  static int handle=0;
  fprintf(stderr, "internal openimage opens %s...\n", in);
  return handle++;
}

int main()
{
  void *imglib;
  int (*extopenimage)(const char *);
  int imghandle;
  char path[1024];
  const char *dir = getenv("EXAMPLE_BUILD_DIR");
  snprintf(path, sizeof path, "%s/%s", dir ? dir : ".", LIB_NAME);

#ifdef _WIN32
  imglib = (void *)LoadLibraryA(path);
  if ( imglib != NULL ) {
    extopenimage = (int (*)(const char *))GetProcAddress((HMODULE)imglib, "openimage");
    imghandle = extopenimage ? extopenimage("path/to/image") : myopenimage("path/to/image");
  } else {
    imghandle = myopenimage("path/to/image");
  }
  printf("opened with handle %d\n", imghandle);
  if (imglib != NULL ) FreeLibrary((HMODULE)imglib);
#else
  imglib = dlopen(path, RTLD_LAZY);
  if ( imglib != NULL ) {
    /* "man dlopen" says that C99 standard leaves casting from
       "void *" to a function pointer undefined. The following is the
       POSIX.1-2003 workaround found in man */
    *(void **)(&extopenimage) = dlsym(imglib, "openimage");
    imghandle = extopenimage ? extopenimage("path/to/image") : myopenimage("path/to/image");
  } else {
    imghandle = myopenimage("path/to/image");
  }
  printf("opened with handle %d\n", imghandle);
  if (imglib != NULL ) dlclose(imglib);
#endif
  return EXIT_SUCCESS;
}
