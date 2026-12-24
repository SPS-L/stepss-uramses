/*
 * Driver for tools/check_c_api.sh: loads a shared library at run time and
 * looks up every entry of the C interface in it.
 *
 *   check_c_api <shared-library> <entry>...
 *
 * It then calls get_huge_double, the one entry with a known result that needs
 * no simulation, to show that the entries can be called and not only found.
 *
 * Exit status: 0 when every check passed, 1 otherwise, 2 on usage error.
 */
#include <float.h>
#include <stdio.h>

/* One shim over the two dynamic loaders. */
#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#include <windows.h>
typedef HMODULE lib_t;
static lib_t lib_open(const char *path) { return LoadLibraryA(path); }
static void *lib_sym(lib_t h, const char *name) { return (void *)GetProcAddress(h, name); }
static const char *lib_error(void)
{
    static char buf[256];
    DWORD code = GetLastError();
    int n = snprintf(buf, sizeof buf, "Windows error %lu: ", (unsigned long)code);
    FormatMessageA(FORMAT_MESSAGE_FROM_SYSTEM | FORMAT_MESSAGE_IGNORE_INSERTS | FORMAT_MESSAGE_MAX_WIDTH_MASK,
                   NULL, code, 0, buf + n, (DWORD)(sizeof buf - n), NULL);
    return buf;
}
#else
#include <dlfcn.h>
typedef void *lib_t;
static lib_t lib_open(const char *path) { return dlopen(path, RTLD_NOW | RTLD_LOCAL); }
static void *lib_sym(lib_t h, const char *name) { return dlsym(h, name); }
static const char *lib_error(void)
{
    const char *e = dlerror();
    return e ? e : "unknown dlopen error";
}
#endif

int main(int argc, char **argv)
{
    lib_t lib;
    double (*get_huge_double)(void);
    double huge;
    int i, missing = 0;

#ifdef _WIN32
    /* Text mode would end each line with \r\n, which MSYS2 tools do not strip. */
    _setmode(_fileno(stdout), _O_BINARY);
#endif
    if (argc < 3) {
        fprintf(stderr, "usage: %s <shared-library> <entry>...\n", argv[0]);
        return 2;
    }

    lib = lib_open(argv[1]);
    if (!lib) {
        printf("ERROR: cannot load %s: %s\n", argv[1], lib_error());
        return 1;
    }

    for (i = 2; i < argc; i++) {
        if (!lib_sym(lib, argv[i])) {
            printf("ERROR: %s does not export %s\n", argv[1], argv[i]);
            missing++;
        }
    }
    if (missing) {
        printf("ERROR: %d of %d C interface entries are missing.\n", missing, argc - 2);
        return 1;
    }

    get_huge_double = (double (*)(void))lib_sym(lib, "get_huge_double");
    if (!get_huge_double) {
        printf("ERROR: %s does not export get_huge_double\n", argv[1]);
        return 1;
    }
    huge = get_huge_double();
    if (huge != DBL_MAX) {
        printf("ERROR: get_huge_double returns %g instead of %g\n", huge, DBL_MAX);
        return 1;
    }

    printf("OK: all %d C interface entries found in %s\n", argc - 2, argv[1]);
    return 0;
}
