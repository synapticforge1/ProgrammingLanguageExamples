# Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
"""Strips first nest of block comments"""
function _stripcomments(txt::AbstractString, dlm::Tuple{String,String})
    dlml, dlmr = dlm
    indx = findfirst(dlml, txt)
    if !isnothing(indx)
        out = ""
        out *= txt[1:indx.start-1]
        txt = txt[indx.start+length(dlml):end]
        txt = _stripcomments(txt, dlm)
        indx = findfirst(dlmr, txt)
        @assert(!isnothing(indx), "cannot find a closer delimiter \"$dlmr\" in $txt")
        out *= txt[indx.start+length(dlmr):end]
    else
        out = txt
    end
    return out
end

"""Strips nests of block comments"""
function stripcomments(txt::AbstractString, dlm::Tuple{String,String}=("/*", "*/"))
    dlml, dlmr = dlm

    while occursin(dlml, txt)
        txt = _stripcomments(txt, dlm)
    end

    return txt
end

function main()
    println("\nNON-NESTED BLOCK COMMENT EXAMPLE:")
    smpl = join([
        "  /**",
        "   * Some comments",
        "   * longer comments here that we can parse.",
        "   *",
        "   * Rahoo ",
        "   */",
        "   function subroutine() {",
        "    a = /* inline comment */ b + c ;",
        "   }",
        "   /*/ <-- tricky comments */",
        "",
        "   /**",
        "    * Another comment.",
        "    */",
        "    function something() {",
        "    }"], "\n")
    println(stripcomments(smpl))

    println("\nNESTED BLOCK COMMENT EXAMPLE:")
    smpl = join([
        "  /**",
        "   * Some comments",
        "   * longer comments here that we can parse.",
        "   *",
        "   * Rahoo ",
        "   *//*",
        "   function subroutine() {",
        "    a = /* inline comment */ b + c ;",
        "   }",
        "   /*/ <-- tricky comments */",
        "   */",
        "   /**",
        "    * Another comment.",
        "    */",
        "    function something() {",
        "    }"], "\n")
    println(stripcomments(smpl))
end

main()
