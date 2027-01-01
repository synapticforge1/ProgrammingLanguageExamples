# Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
# Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
# The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
# verify.ts gives the path of the library it built; otherwise Julia looks for it by name.
const WEBVIEW = get(ENV, "EXAMPLE_LIBRARY", "libwebview")

# The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
function submit(id::Cstring, arguments::Cstring, window::Ptr{Cvoid})::Cvoid
    number, text = split(chop(unsafe_string(arguments), head = 2, tail = 2), "\",\"", limit = 2)
    println("String entered: ", text)
    println("Integer entered: ", parse(Int, number))
    @ccall WEBVIEW.webview_terminate(window::Ptr{Cvoid})::Cint
    return
end

function main()
    html = read("rsc/index.html", String)
    window = @ccall WEBVIEW.webview_create(0::Cint, C_NULL::Ptr{Cvoid})::Ptr{Cvoid}
    if window == C_NULL
        println("Window not created")
        exit(1)
    end
    submit_callback = @cfunction(submit, Cvoid, (Cstring, Cstring, Ptr{Cvoid}))
    @ccall WEBVIEW.webview_set_title(window::Ptr{Cvoid}, "Input Example"::Cstring)::Cint
    @ccall WEBVIEW.webview_set_size(window::Ptr{Cvoid}, 400::Cint, 300::Cint, 0::Cint)::Cint
    @ccall WEBVIEW.webview_bind(window::Ptr{Cvoid}, "uiSubmit"::Cstring, submit_callback::Ptr{Cvoid}, window::Ptr{Cvoid})::Cint
    script = "window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });"
    @ccall WEBVIEW.webview_init(window::Ptr{Cvoid}, script::Cstring)::Cint
    @ccall WEBVIEW.webview_set_html(window::Ptr{Cvoid}, html::Cstring)::Cint
    println("Window created")
    @ccall WEBVIEW.webview_run(window::Ptr{Cvoid})::Cint # until submit ends it
    @ccall WEBVIEW.webview_destroy(window::Ptr{Cvoid})::Cint
    println("Window closed")
end

main()
