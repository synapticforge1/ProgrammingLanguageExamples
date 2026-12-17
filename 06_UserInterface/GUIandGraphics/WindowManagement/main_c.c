// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D67): the message boxes and the animation became check lines, and the window closes itself after a second.
#include<windows.h>
#include<stdio.h>

#pragma comment(lib, "user32")

const char g_szClassName[] = "weirdWindow";

LRESULT CALLBACK WndProc(HWND hwnd, UINT msg, WPARAM wParam, LPARAM lParam)
{
    switch(msg)
    {
        case WM_CLOSE:
            DestroyWindow(hwnd);
        break;
        case WM_DESTROY:
            PostQuitMessage(0);
        break;
        default:
            return DefWindowProc(hwnd, msg, wParam, lParam);
    }
    return 0;
}

static void pump(void)
{
    MSG Msg;
    while(PeekMessage(&Msg, NULL, 0, 0, PM_REMOVE))
    {
        TranslateMessage(&Msg);
        DispatchMessage(&Msg);
    }
}

int main(void)
{
    HINSTANCE hInstance = GetModuleHandle(NULL);
    WNDCLASSEX wc;
    HWND hwnd;
    RECT r;

    wc.cbSize        = sizeof(WNDCLASSEX);
    wc.style         = 0;
    wc.lpfnWndProc   = WndProc;
    wc.cbClsExtra    = 0;
    wc.cbWndExtra    = 0;
    wc.hInstance     = hInstance;
    wc.hIcon         = LoadIcon(NULL, IDI_APPLICATION);
    wc.hCursor       = LoadCursor(NULL, IDC_ARROW);
    wc.hbrBackground = (HBRUSH)(COLOR_WINDOW+1);
    wc.lpszMenuName  = NULL;
    wc.lpszClassName = g_szClassName;
    wc.hIconSm       = LoadIcon(NULL, IDI_APPLICATION);

    if(!RegisterClassEx(&wc))
    {
        printf("Window registration failed\n");
        return 0;
    }

    hwnd = CreateWindow(g_szClassName, "Universal Window Manager", WS_OVERLAPPEDWINDOW, 0, 0, 400, 300, NULL, NULL, hInstance, NULL);
    if(hwnd == NULL)
    {
        printf("Window creation failed\n");
        return 0;
    }
    ShowWindow(hwnd, SW_SHOW);
    UpdateWindow(hwnd);
    pump();
    printf("Window created: Universal Window Manager\n");

    ShowWindow(hwnd, SW_HIDE);
    printf("Window hidden: visible=%s\n", IsWindowVisible(hwnd) ? "true" : "false");

    ShowWindow(hwnd, SW_SHOW);
    printf("Window shown: visible=%s\n", IsWindowVisible(hwnd) ? "true" : "false");

    ShowWindow(hwnd, SW_MINIMIZE);
    printf("Window minimized: minimized=%s\n", IsIconic(hwnd) ? "true" : "false");

    ShowWindow(hwnd, SW_RESTORE);
    printf("Window restored: minimized=%s maximized=%s\n", IsIconic(hwnd) ? "true" : "false", IsZoomed(hwnd) ? "true" : "false");

    ShowWindow(hwnd, SW_MAXIMIZE);
    printf("Window maximized: maximized=%s\n", IsZoomed(hwnd) ? "true" : "false");

    ShowWindow(hwnd, SW_RESTORE);
    printf("Window restored: minimized=%s maximized=%s\n", IsIconic(hwnd) ? "true" : "false", IsZoomed(hwnd) ? "true" : "false");

    MoveWindow(hwnd, 100, 80, 400, 300, TRUE);
    GetWindowRect(hwnd, &r);
    printf("Window moved: x=%ld y=%ld\n", r.left, r.top);

    MoveWindow(hwnd, 100, 80, 640, 480, TRUE);
    GetWindowRect(hwnd, &r);
    printf("Window resized: width=%ld height=%ld\n", r.right - r.left, r.bottom - r.top);

    pump();
    Sleep(1000);

    SendMessage(hwnd, WM_CLOSE, 0, 0);
    pump();
    printf("Window closed: exists=%s\n", IsWindow(hwnd) ? "true" : "false");
    fflush(stdout);
    return 0;
}
