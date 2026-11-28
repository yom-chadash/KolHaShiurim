#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include <algorithm>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  std::vector<std::string> command_line_arguments = GetCommandLineArguments();
  const bool is_admin = std::find(command_line_arguments.begin(),
                                  command_line_arguments.end(), "--admin") !=
                        command_line_arguments.end();
  const wchar_t* window_title = is_admin ? L"קול השיעורים - ניהול" : L"קול השיעורים";
  // Each entry point has one instance. Reopening an already hidden uploader
  // brings it back on every invocation, including the second and later ones.
  HANDLE hMutex = CreateMutex(NULL, TRUE, is_admin
      ? L"KolHaShiurim.admin.instance.mutex"
      : L"KolHaShiurim.upload.instance.mutex");
  if (hMutex != NULL && GetLastError() == ERROR_ALREADY_EXISTS) {
    HWND hWnd = FindWindow(L"FLUTTER_RUNNER_WIN32_WINDOW", window_title);
    if (hWnd != NULL) {
        ShowWindow(hWnd, SW_RESTORE);
        SetForegroundWindow(hWnd);
    }
    if (hMutex != NULL) CloseHandle(hMutex);
    return EXIT_SUCCESS;
  }

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(window_title, origin, size)) {
    if (hMutex != NULL) {
      ReleaseMutex(hMutex);
      CloseHandle(hMutex);
    }
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  if (hMutex != NULL) {
    ReleaseMutex(hMutex);
    CloseHandle(hMutex);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
