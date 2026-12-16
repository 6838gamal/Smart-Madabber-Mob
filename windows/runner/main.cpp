#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include <shlobj.h>
#include <string>
#include <fstream>

#include "flutter_window.h"
#include "utils.h"

// ============================================================
// Native logging to %LOCALAPPDATA%\SmartMudabber\startup.log
// ============================================================
static std::wstring GetLogPath() {
  wchar_t* localAppData = nullptr;
  if (SUCCEEDED(SHGetKnownFolderPath(FOLDERID_LocalAppData, 0, nullptr, &localAppData))) {
    std::wstring dir = std::wstring(localAppData) + L"\\SmartMudabber";
    CoTaskMemFree(localAppData);
    CreateDirectoryW(dir.c_str(), nullptr);
    return dir + L"\\startup.log";
  }
  return L"";
}

static void NativeLog(const std::string& msg) {
  std::wstring path = GetLogPath();
  if (path.empty()) return;
  std::ofstream f(path, std::ios::app);
  if (f.is_open()) {
    SYSTEMTIME st;
    GetLocalTime(&st);
    char buf[64];
    snprintf(buf, sizeof(buf), "[%04d-%02d-%02d %02d:%02d:%02d] ",
             st.wYear, st.wMonth, st.wDay, st.wHour, st.wMinute, st.wSecond);
    f << buf << msg << std::endl;
  }
}

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  NativeLog("wWinMain() started");

  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
  NativeLog("CoInitializeEx done");

  flutter::DartProject project(L"data");
  NativeLog("DartProject created (data)");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();
  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));
  NativeLog("DartProject configured");

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  NativeLog("Calling window.Create()");
  if (!window.Create(L"smart_mudabber", origin, size)) {
    NativeLog("ERROR: window.Create() FAILED - exiting with EXIT_FAILURE");
    return EXIT_FAILURE;
  }
  NativeLog("window.Create() OK");
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  NativeLog("Message loop ended");
  ::CoUninitialize();
  return EXIT_SUCCESS;
}
