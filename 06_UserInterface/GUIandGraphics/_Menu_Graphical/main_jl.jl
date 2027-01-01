# Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
# Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
# The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
# verify.ts gives the path of the library it built; otherwise Julia looks for it by name.
const WEBVIEW = get(ENV, "EXAMPLE_LIBRARY", "libwebview")

# The page's arguments arrive as a JSON list, here ["..."].
first_argument(arguments) = chop(unsafe_string(arguments), head = 2, tail = 2)

print_line(id::Cstring, arguments::Cstring, unused::Ptr{Cvoid})::Cvoid = println(first_argument(arguments))

function submit(id::Cstring, arguments::Cstring, window::Ptr{Cvoid})::Cvoid
    println("You chose : ", first_argument(arguments))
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
    line_callback = @cfunction(print_line, Cvoid, (Cstring, Cstring, Ptr{Cvoid}))
    submit_callback = @cfunction(submit, Cvoid, (Cstring, Cstring, Ptr{Cvoid}))
    @ccall WEBVIEW.webview_set_title(window::Ptr{Cvoid}, "M E N U"::Cstring)::Cint
    @ccall WEBVIEW.webview_set_size(window::Ptr{Cvoid}, 500::Cint, 450::Cint, 0::Cint)::Cint
    @ccall WEBVIEW.webview_bind(window::Ptr{Cvoid}, "printLine"::Cstring, line_callback::Ptr{Cvoid}, window::Ptr{Cvoid})::Cint
    @ccall WEBVIEW.webview_bind(window::Ptr{Cvoid}, "uiSubmit"::Cstring, submit_callback::Ptr{Cvoid}, window::Ptr{Cvoid})::Cint
    script = "window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });"
    @ccall WEBVIEW.webview_init(window::Ptr{Cvoid}, script::Cstring)::Cint
    @ccall WEBVIEW.webview_set_html(window::Ptr{Cvoid}, html::Cstring)::Cint
    println("Window created: M E N U")
    @ccall WEBVIEW.webview_run(window::Ptr{Cvoid})::Cint # until submit ends it
    @ccall WEBVIEW.webview_destroy(window::Ptr{Cvoid})::Cint
    println("Window closed")
end

main()
