#include "flutter_window.h"

#include <optional>
#include <fstream>
#include <string>
#include <shlobj.h>

#include "flutter/generated_plugin_registrant.h"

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

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  NativeLog("FlutterWindow::OnCreate() started");

  if (!Win32Window::OnCreate()) {
    NativeLog("ERROR: Win32Window::OnCreate() returned false");
    return false;
  }
  NativeLog("Win32Window::OnCreate() OK");

  RECT frame = GetClientArea();
  NativeLog("GetClientArea OK");

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  NativeLog("FlutterViewController created");

  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    NativeLog("ERROR: flutter_controller_->engine() or view() is null");
    return false;
  }
  NativeLog("engine() and view() OK");

  NativeLog("Calling RegisterPlugins...");
  RegisterPlugins(flutter_controller_->engine());
  NativeLog("RegisterPlugins done");

  NativeLog("Calling SetChildContent...");
  SetChildContent(flutter_controller_->view()->GetNativeWindow());
  NativeLog("SetChildContent done");

  NativeLog("Calling SetNextFrameCallback...");
  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    NativeLog("SetNextFrameCallback: showing window");
    this->Show();
    NativeLog("Show() done");
  });
  NativeLog("SetNextFrameCallback done");

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  NativeLog("Calling ForceRedraw...");
  flutter_controller_->ForceRedraw();
  NativeLog("ForceRedraw done - OnCreate returning true");

  return true;
}

void FlutterWindow::OnDestroy() {
  NativeLog("FlutterWindow::OnDestroy()");
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
