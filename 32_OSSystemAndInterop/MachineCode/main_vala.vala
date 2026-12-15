// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no Vala solution); x64 System V bytes (WSL Linux, D40). Task text: GFDL 1.3. See ATTRIBUTION.md.
// No --pkg posix in this build, so the mman.h calls and constants are declared here.
[CCode (cheader_filename = "sys/mman.h", cname = "mmap")]
extern void* c_mmap (void* addr, size_t length, int prot, int flags, int fd, long offset);
[CCode (cheader_filename = "sys/mman.h", cname = "munmap")]
extern int c_munmap (void* addr, size_t length);
[CCode (cheader_filename = "sys/mman.h", cname = "PROT_READ")]
extern const int C_PROT_READ;
[CCode (cheader_filename = "sys/mman.h", cname = "PROT_WRITE")]
extern const int C_PROT_WRITE;
[CCode (cheader_filename = "sys/mman.h", cname = "PROT_EXEC")]
extern const int C_PROT_EXEC;
[CCode (cheader_filename = "sys/mman.h", cname = "MAP_PRIVATE")]
extern const int C_MAP_PRIVATE;
[CCode (cheader_filename = "sys/mman.h", cname = "MAP_ANONYMOUS")]
extern const int C_MAP_ANONYMOUS;

[CCode (has_target = false)]
delegate int AddFn (int a, int b);

void main () {
    // mov eax, edi ; add eax, esi ; ret   (System V x64: arguments in EDI, ESI)
    uint8[] code = { 0x89, 0xF8, 0x01, 0xF0, 0xC3 };
    void* buf = c_mmap (null, code.length, C_PROT_READ | C_PROT_WRITE | C_PROT_EXEC,
                        C_MAP_PRIVATE | C_MAP_ANONYMOUS, -1, 0);
    if (buf == (void*) (-1)) {
        error ("mmap failed");
    }
    Memory.copy (buf, code, code.length);
    AddFn f = (AddFn) buf;
    int c = f (7, 12);
    c_munmap (buf, code.length);
    print ("%d\n", c);
}
