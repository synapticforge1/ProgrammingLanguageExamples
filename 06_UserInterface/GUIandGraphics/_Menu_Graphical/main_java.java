// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through the java.lang.foreign API; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.lang.foreign.*;
import java.lang.invoke.MethodHandle;
import java.nio.charset.StandardCharsets;

public class Main {
    static final Linker LINKER = Linker.nativeLinker();
    static SymbolLookup user32, kernel32;
    static final ValueLayout.OfInt I = ValueLayout.JAVA_INT;
    static final ValueLayout.OfLong L = ValueLayout.JAVA_LONG;
    static final AddressLayout P = ValueLayout.ADDRESS;

    static MethodHandle fn(SymbolLookup lib, String name, FunctionDescriptor d) {
        return LINKER.downcallHandle(lib.find(name).orElseThrow(), d);
    }

    public static void main(String[] args) throws Throwable {
        Arena arena = Arena.ofConfined();
        user32 = SymbolLookup.libraryLookup("user32", arena);
        kernel32 = SymbolLookup.libraryLookup("kernel32", arena);
        var createWindowEx = fn(user32, "CreateWindowExW", FunctionDescriptor.of(P, I, P, P, I, I, I, I, I, P, P, P, P));
        var createMenu = fn(user32, "CreateMenu", FunctionDescriptor.of(P));
        var createPopupMenu = fn(user32, "CreatePopupMenu", FunctionDescriptor.of(P));
        var appendMenu = fn(user32, "AppendMenuW", FunctionDescriptor.of(I, P, I, L, P));
        var setMenu = fn(user32, "SetMenu", FunctionDescriptor.of(I, P, P));
        var getMenuItemCount = fn(user32, "GetMenuItemCount", FunctionDescriptor.of(I, P));
        var getMenuString = fn(user32, "GetMenuStringW", FunctionDescriptor.of(I, P, I, P, I, I));
        var showWindow = fn(user32, "ShowWindow", FunctionDescriptor.of(I, P, I));
        var postMessage = fn(user32, "PostMessageW", FunctionDescriptor.of(I, P, I, L, L));
        var peekMessage = fn(user32, "PeekMessageW", FunctionDescriptor.of(I, P, P, I, I, I));
        var destroyWindow = fn(user32, "DestroyWindow", FunctionDescriptor.of(I, P));
        var isWindow = fn(user32, "IsWindow", FunctionDescriptor.of(I, P));
        var sleep = fn(kernel32, "Sleep", FunctionDescriptor.ofVoid(I));

        String[] labels = { "1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit" };
        MemorySegment title = arena.allocateFrom("M E N U", StandardCharsets.UTF_16LE);
        MemorySegment hwnd = (MemorySegment) createWindowEx.invoke(0, arena.allocateFrom("STATIC", StandardCharsets.UTF_16LE), title,
                0x10CF0000, 100, 100, 500, 450, MemorySegment.NULL, MemorySegment.NULL, MemorySegment.NULL, MemorySegment.NULL);
        MemorySegment bar = (MemorySegment) createMenu.invoke();
        MemorySegment popup = (MemorySegment) createPopupMenu.invoke();
        for (int i = 0; i < 5; i++) {
            int r = (int) appendMenu.invoke(popup, 0, (long) (i + 1), arena.allocateFrom(labels[i], StandardCharsets.UTF_16LE));
        }
        int r = (int) appendMenu.invoke(bar, 0x10, popup.address(), title);
        r = (int) setMenu.invoke(hwnd, bar);
        r = (int) showWindow.invoke(hwnd, 5);
        System.out.println("Window created: M E N U");

        System.out.println("Menu items: " + (int) getMenuItemCount.invoke(popup));
        MemorySegment buf = arena.allocate(128);
        for (int i = 1; i <= 5; i++) {
            int n = (int) getMenuString.invoke(popup, i, buf, 64, 0);
            System.out.println(new String(buf.asSlice(0, n * 2L).toArray(ValueLayout.JAVA_BYTE), StandardCharsets.UTF_16LE));
        }

        // choose item 3 as the user would: the menu sends WM_COMMAND with the item id
        r = (int) postMessage.invoke(hwnd, 0x0111, 3L, 0L);
        MemorySegment msg = arena.allocate(48);
        while (true) {
            if ((int) peekMessage.invoke(msg, MemorySegment.NULL, 0, 0, 1) != 0 && msg.get(I, 8) == 0x0111) break;
        }
        long id = msg.get(L, 16);
        int n = (int) getMenuString.invoke(popup, (int) id, buf, 64, 0);
        String text = new String(buf.asSlice(0, n * 2L).toArray(ValueLayout.JAVA_BYTE), StandardCharsets.UTF_16LE);
        System.out.println("Menu item invoked: " + id);
        System.out.println("You chose : " + text.substring(3));

        sleep.invoke(1000);
        r = (int) destroyWindow.invoke(hwnd);
        System.out.println((int) isWindow.invoke(hwnd) != 0 ? "Window open" : "Window closed");
    }
}
