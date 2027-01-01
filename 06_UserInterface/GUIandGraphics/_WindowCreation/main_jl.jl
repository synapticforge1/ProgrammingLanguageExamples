# Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
# Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
# After a second the page calls closeWindow with its heading: the program prints it and closes the window.
# verify.ts gives the path of the library it built; otherwise Julia looks for it by name.
const WEBVIEW = get(ENV, "EXAMPLE_LIBRARY", "libwebview")

# The page's arguments arrive as a JSON list, here ["..."].
function close_window(id::Cstring, arguments::Cstring, window::Ptr{Cvoid})::Cvoid
    println("The page shows: ", chop(unsafe_string(arguments), head = 2, tail = 2))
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
    callback = @cfunction(close_window, Cvoid, (Cstring, Cstring, Ptr{Cvoid}))
    @ccall WEBVIEW.webview_set_title(window::Ptr{Cvoid}, "Hello"::Cstring)::Cint
    @ccall WEBVIEW.webview_set_size(window::Ptr{Cvoid}, 800::Cint, 600::Cint, 0::Cint)::Cint
    @ccall WEBVIEW.webview_bind(window::Ptr{Cvoid}, "closeWindow"::Cstring, callback::Ptr{Cvoid}, window::Ptr{Cvoid})::Cint
    script = "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));"
    @ccall WEBVIEW.webview_init(window::Ptr{Cvoid}, script::Cstring)::Cint
    @ccall WEBVIEW.webview_set_html(window::Ptr{Cvoid}, html::Cstring)::Cint
    println("Window created: Hello")
    @ccall WEBVIEW.webview_run(window::Ptr{Cvoid})::Cint # until close_window ends it
    @ccall WEBVIEW.webview_destroy(window::Ptr{Cvoid})::Cint
    println("Window closed")
end

main()
