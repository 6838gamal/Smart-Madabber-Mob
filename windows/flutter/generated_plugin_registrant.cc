#include "generated_plugin_registrant.h"

#include <windows.h>
#include <shlobj.h>
#include <fstream>
#include <string>

static void PLog(const std::string& msg) {
  wchar_t* p = nullptr;
  if (SUCCEEDED(SHGetKnownFolderPath(FOLDERID_LocalAppData, 0, nullptr, &p))) {
    std::wstring path = std::wstring(p) + L"\\SmartMudabber\\startup.log";
    CoTaskMemFree(p);
    std::ofstream f(path, std::ios::app);
    if (f.is_open()) {
      SYSTEMTIME st; GetLocalTime(&st);
      char buf[64];
      snprintf(buf, sizeof(buf), "[%04d-%02d-%02d %02d:%02d:%02d] [PLUGIN] ",
               st.wYear, st.wMonth, st.wDay, st.wHour, st.wMinute, st.wSecond);
      f << buf << msg << std::endl;
    }
  }
}

#include <audioplayers_windows/audioplayers_windows_plugin.h>
#include <battery_plus/battery_plus_windows_plugin.h>
#include <connectivity_plus/connectivity_plus_windows_plugin.h>
#include <firebase_core/firebase_core_plugin_c_api.h>
#include <flutter_secure_storage_windows/flutter_secure_storage_windows_plugin.h>
#include <flutter_timezone/flutter_timezone_plugin_c_api.h>
#include <url_launcher_windows/url_launcher_windows.h>

void RegisterPlugins(flutter::PluginRegistry* registry) {
  PLog(">>> 1 AudioplayersWindows");
  AudioplayersWindowsPluginRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("AudioplayersWindowsPlugin"));
  PLog("<<< 1 AudioplayersWindows OK");

  PLog(">>> 2 BatteryPlusWindows");
  BatteryPlusWindowsPluginRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("BatteryPlusWindowsPlugin"));
  PLog("<<< 2 BatteryPlusWindows OK");

  PLog(">>> 3 ConnectivityPlusWindows");
  ConnectivityPlusWindowsPluginRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("ConnectivityPlusWindowsPlugin"));
  PLog("<<< 3 ConnectivityPlusWindows OK");

  PLog(">>> 4 FirebaseCorePluginCApi");
  FirebaseCorePluginCApiRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("FirebaseCorePluginCApi"));
  PLog("<<< 4 FirebaseCorePluginCApi OK");

  PLog(">>> 5 FlutterSecureStorageWindows");
  FlutterSecureStorageWindowsPluginRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("FlutterSecureStorageWindowsPlugin"));
  PLog("<<< 5 FlutterSecureStorageWindows OK");

  PLog(">>> 6 FlutterTimezonePluginCApi");
  FlutterTimezonePluginCApiRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("FlutterTimezonePluginCApi"));
  PLog("<<< 6 FlutterTimezonePluginCApi OK");

  PLog(">>> 7 UrlLauncherWindows");
  UrlLauncherWindowsRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("UrlLauncherWindows"));
  PLog("<<< 7 UrlLauncherWindows OK");

  PLog("=== ALL PLUGINS REGISTERED ===");
}
