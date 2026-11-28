#include <windows.h>

#include <cstdlib>
#include <string>
#include <vector>

// A distinct entry point can be excluded from the kiosk's allowlist. It never
// grants administration: the Dart application still requires its password.
int APIENTRY wWinMain(HINSTANCE, HINSTANCE, wchar_t*, int) {
  std::vector<wchar_t> buffer(32768);
  const DWORD length = GetModuleFileNameW(nullptr, buffer.data(),
                                          static_cast<DWORD>(buffer.size()));
  if (length == 0 || length >= buffer.size()) return EXIT_FAILURE;
  const std::wstring own_path(buffer.data(), length);
  const auto separator = own_path.find_last_of(L"\\/");
  if (separator == std::wstring::npos) return EXIT_FAILURE;
  const std::wstring directory = own_path.substr(0, separator);
  const std::wstring application = directory + L"\\kol_hashiurim.exe";
  std::wstring command = L"\"" + application + L"\" --admin";
  STARTUPINFOW startup{};
  startup.cb = sizeof(startup);
  PROCESS_INFORMATION process{};
  if (!CreateProcessW(application.c_str(), command.data(), nullptr, nullptr,
                      FALSE, 0, nullptr, directory.c_str(), &startup, &process)) {
    MessageBoxW(nullptr, L"לא ניתן להפעיל את קול השיעורים. יש לחלץ את כל קובצי התוכנה לאותה תיקייה.",
                L"קול השיעורים - ניהול", MB_OK | MB_ICONERROR);
    return EXIT_FAILURE;
  }
  CloseHandle(process.hThread);
  CloseHandle(process.hProcess);
  return EXIT_SUCCESS;
}
