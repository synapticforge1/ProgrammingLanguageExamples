# Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
# Transliterated from main_jl.jl (Rosetta Code has no Nushell solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let english = "I was looking at some rhododendrons in my back garden,
dressed in my khaki shorts, when the telephone rang.
As I answered it, I cheerfully glimpsed that the July sun
caused a fragment of black pine wax to ooze on the velvet quilt
laying in my patio."

# Applied one after another, in this order, as in main_jl.jl: ph, ee, rh and oo first give plain letters
# (f, h, r, w) that the single-letter rules below turn into Greek.
let replacements = [
    [ch χ] [th θ] [ps ψ] [ph f] [Ch Χ] [Th Θ] [Ps Ψ] [Ph F] [ee h] [ck κ] [rh r] [kh χ] [Kh Χ] [oo w]
    [a α] [b β] [c κ] [d δ] [e ε] [f φ] [g γ] [h η] [i ι] [j ι] [k κ] [l λ] [m μ] [n ν] [o ο] [p π]
    [q κ] [r ρ] [s σ] [t τ] [u υ] [v β] [w ω] [x ξ] [y υ] [z ζ]
    [D Δ] [F Φ] [G Γ] [J Ι] [L Λ] [P Π] [Q Κ] [R Ρ] [S Σ] [Y Υ] [W Ω] [X Ξ] [A Α] [I Ι]
]

mut greek = $english
for pair in $replacements {
    # a final s (followed by a non-word character) becomes the final sigma before the plain s rule runs
    if $pair.0 == "s" {
        $greek = ($greek | str replace --all --regex 's(\W)' 'ς$1')
    }
    $greek = ($greek | str replace --all $pair.0 $pair.1)
}
print $greek
