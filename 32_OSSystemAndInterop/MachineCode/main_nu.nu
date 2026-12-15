# Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Exempt (D40): Nu has no FFI or executable memory. This version decodes the same x64 byte sequence
# (89 C8 01 D0 C3 = mov eax,ecx / add eax,edx / ret) and interprets it on a register file.
# Registers by x86 number: eax ecx edx ebx esp ebp esi edi.
def interpret [code: list<int>, a: int, b: int] {
    mut regs = [0 $a $b 0 0 0 0 0]  # ecx = first argument, edx = second (Windows x64)
    mut pc = 0
    loop {
        let op = ($code | get $pc)
        $pc = $pc + 1
        if $op == 0xC3 { break }  # ret
        let modrm = ($code | get $pc)
        $pc = $pc + 1
        let reg = ($modrm // 8) mod 8
        let rm = $modrm mod 8
        if $op == 0x89 {
            $regs = ($regs | update $rm ($regs | get $reg))  # mov r/m32, r32
        } else if $op == 0x01 {
            $regs = ($regs | update $rm (($regs | get $rm) + ($regs | get $reg)))  # add r/m32, r32
        }
    }
    $regs | get 0
}

print (interpret [0x89 0xC8 0x01 0xD0 0xC3] 7 12)
