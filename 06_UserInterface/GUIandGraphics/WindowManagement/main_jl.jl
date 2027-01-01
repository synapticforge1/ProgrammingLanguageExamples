# Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
# Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
# The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
# verify.ts gives the path of the library it built; otherwise Julia looks for it by name.
const WEBVIEW = get(ENV, "EXAMPLE_LIBRARY", "libwebview")

# The window_ functions are in window.cc, which verify.ts builds into the library.
window_handle(window) = @ccall WEBVIEW.webview_get_window(window::Ptr{Cvoid})::Ptr{Cvoid}
maximized(handle) = (@ccall WEBVIEW.window_maximized(handle::Ptr{Cvoid})::Cint) != 0
minimized(handle) = (@ccall WEBVIEW.window_minimized(handle::Ptr{Cvoid})::Cint) != 0
visible(handle) = (@ccall WEBVIEW.window_visible(handle::Ptr{Cvoid})::Cint) != 0

# Does each thing once and prints what the system then reports.
function run_steps(id::Cstring, arguments::Cstring, window::Ptr{Cvoid})::Cvoid
    handle = window_handle(window)
    @ccall WEBVIEW.window_hide(handle::Ptr{Cvoid})::Cvoid
    println("Window hidden: visible=$(visible(handle))")
    @ccall WEBVIEW.window_show(handle::Ptr{Cvoid})::Cvoid
    println("Window shown: visible=$(visible(handle))")
    @ccall WEBVIEW.window_minimize(handle::Ptr{Cvoid})::Cvoid
    println("Window minimized: minimized=$(minimized(handle))")
    @ccall WEBVIEW.window_restore(handle::Ptr{Cvoid})::Cvoid
    println("Window restored: minimized=$(minimized(handle)) maximized=$(maximized(handle))")
    @ccall WEBVIEW.window_maximize(handle::Ptr{Cvoid})::Cvoid
    println("Window maximized: maximized=$(maximized(handle))")
    @ccall WEBVIEW.window_restore(handle::Ptr{Cvoid})::Cvoid
    println("Window restored: minimized=$(minimized(handle)) maximized=$(maximized(handle))")
    @ccall WEBVIEW.window_move(handle::Ptr{Cvoid}, 100::Cint, 80::Cint)::Cvoid
    println("Window moved: x=$(@ccall WEBVIEW.window_x(handle::Ptr{Cvoid})::Cint) y=$(@ccall WEBVIEW.window_y(handle::Ptr{Cvoid})::Cint)")
    @ccall WEBVIEW.window_resize(handle::Ptr{Cvoid}, 640::Cint, 480::Cint)::Cvoid
    println("Window resized: width=$(@ccall WEBVIEW.window_width(handle::Ptr{Cvoid})::Cint) height=$(@ccall WEBVIEW.window_height(handle::Ptr{Cvoid})::Cint)")
    @ccall WEBVIEW.webview_eval(window::Ptr{Cvoid}, "setTimeout(uiTerminate, 1000)"::Cstring)::Cint
    return
end

# The three buttons of the page.
function maximize(id::Cstring, arguments::Cstring, window::Ptr{Cvoid})::Cvoid
    handle = window_handle(window)
    if maximized(handle)
        @ccall WEBVIEW.window_restore(handle::Ptr{Cvoid})::Cvoid
    else
        @ccall WEBVIEW.window_maximize(handle::Ptr{Cvoid})::Cvoid
    end
    return
end

function minimize(id::Cstring, arguments::Cstring, window::Ptr{Cvoid})::Cvoid
    @ccall WEBVIEW.window_minimize(window_handle(window)::Ptr{Cvoid})::Cvoid
end

function terminate(id::Cstring, arguments::Cstring, window::Ptr{Cvoid})::Cvoid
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
    @ccall WEBVIEW.webview_set_title(window::Ptr{Cvoid}, "Universal Window Manager"::Cstring)::Cint
    @ccall WEBVIEW.webview_set_size(window::Ptr{Cvoid}, 800::Cint, 600::Cint, 0::Cint)::Cint
    for (name, callback) in (
        "runSteps" => @cfunction(run_steps, Cvoid, (Cstring, Cstring, Ptr{Cvoid})),
        "uiMaximize" => @cfunction(maximize, Cvoid, (Cstring, Cstring, Ptr{Cvoid})),
        "uiMinimize" => @cfunction(minimize, Cvoid, (Cstring, Cstring, Ptr{Cvoid})),
        "uiTerminate" => @cfunction(terminate, Cvoid, (Cstring, Cstring, Ptr{Cvoid})),
    )
        @ccall WEBVIEW.webview_bind(window::Ptr{Cvoid}, name::Cstring, callback::Ptr{Cvoid}, window::Ptr{Cvoid})::Cint
    end
    script = "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));"
    @ccall WEBVIEW.webview_init(window::Ptr{Cvoid}, script::Cstring)::Cint
    @ccall WEBVIEW.webview_set_html(window::Ptr{Cvoid}, html::Cstring)::Cint
    println("Window created: Universal Window Manager")
    handle = window_handle(window)
    @ccall WEBVIEW.webview_run(window::Ptr{Cvoid})::Cint # until terminate ends it
    @ccall WEBVIEW.webview_destroy(window::Ptr{Cvoid})::Cint
    println("Window closed: exists=", (@ccall WEBVIEW.window_exists(handle::Ptr{Cvoid})::Cint) != 0)
end

main()
