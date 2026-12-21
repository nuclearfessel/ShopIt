#include "flutter_window.h"

#include <optional>

#include "flutter/generated_plugin_registrant.h"
#include "desktop_multi_window/desktop_multi_window_plugin.h"

namespace {
constexpr int kHotKeyShopping = 0x5301;
constexpr int kHotKeyPantry = 0x5302;
constexpr int kHotKeyRecipes = 0x5303;
constexpr int kHotKeyShoppingPad = 0x5311;
constexpr int kHotKeyPantryPad = 0x5312;
constexpr int kHotKeyRecipesPad = 0x5313;
constexpr int kHotKeySettings = 0x53BC;
constexpr int kGuideHotKey = 0x5347;

void RegisterShoppedHotKeys(HWND hwnd) {
  RegisterHotKey(hwnd, kHotKeyShopping, MOD_CONTROL | MOD_NOREPEAT, '1');
  RegisterHotKey(hwnd, kHotKeyPantry, MOD_CONTROL | MOD_NOREPEAT, '2');
  RegisterHotKey(hwnd, kHotKeyRecipes, MOD_CONTROL | MOD_NOREPEAT, '3');
  RegisterHotKey(hwnd, kHotKeyShoppingPad, MOD_CONTROL | MOD_NOREPEAT, VK_NUMPAD1);
  RegisterHotKey(hwnd, kHotKeyPantryPad, MOD_CONTROL | MOD_NOREPEAT, VK_NUMPAD2);
  RegisterHotKey(hwnd, kHotKeyRecipesPad, MOD_CONTROL | MOD_NOREPEAT, VK_NUMPAD3);
  RegisterHotKey(hwnd, kHotKeySettings, MOD_CONTROL | MOD_NOREPEAT, VK_OEM_COMMA);
  RegisterHotKey(hwnd, kGuideHotKey, MOD_CONTROL | MOD_ALT | MOD_NOREPEAT, 'G');
}

void UnregisterShoppedHotKeys(HWND hwnd) {
  UnregisterHotKey(hwnd, kHotKeyShopping);
  UnregisterHotKey(hwnd, kHotKeyPantry);
  UnregisterHotKey(hwnd, kHotKeyRecipes);
  UnregisterHotKey(hwnd, kHotKeyShoppingPad);
  UnregisterHotKey(hwnd, kHotKeyPantryPad);
  UnregisterHotKey(hwnd, kHotKeyRecipesPad);
  UnregisterHotKey(hwnd, kHotKeySettings);
  UnregisterHotKey(hwnd, kGuideHotKey);
}
}

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  shortcut_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "shopped/desktop_shortcuts",
          &flutter::StandardMethodCodec::GetInstance());
  DesktopMultiWindowSetWindowCreatedCallback([](void *controller) {
    auto *flutter_view_controller =
        reinterpret_cast<flutter::FlutterViewController *>(controller);
    RegisterPlugins(flutter_view_controller->engine());
  });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  RegisterShoppedHotKeys(GetHandle());

  return true;
}

void FlutterWindow::OnDestroy() {
  if (GetHandle()) {
    UnregisterShoppedHotKeys(GetHandle());
  }
  shortcut_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Windows turns Alt into a window-menu chord. That swallows the next key,
  // so Ctrl+Alt+G never reaches Flutter shortcuts and later Ctrl shortcuts
  // can fail until the window is focused again.
  if (message == WM_SYSCOMMAND && (wparam & 0xFFF0) == SC_KEYMENU) {
    return 0;
  }

  const bool repeating = (lparam & (1 << 30)) != 0;
  if (!repeating && (message == WM_KEYDOWN || message == WM_SYSKEYDOWN) &&
      wparam == 'G' && (GetKeyState(VK_CONTROL) & 0x8000) &&
      (GetKeyState(VK_MENU) & 0x8000) && shortcut_channel_) {
    shortcut_channel_->InvokeMethod("openGuide", nullptr);
    return 0;
  }

  if (message == WM_HOTKEY && shortcut_channel_) {
    switch (wparam) {
      case kHotKeyShopping:
      case kHotKeyShoppingPad:
        shortcut_channel_->InvokeMethod(
            "goSection", std::make_unique<flutter::EncodableValue>(0));
        return 0;
      case kHotKeyPantry:
      case kHotKeyPantryPad:
        shortcut_channel_->InvokeMethod(
            "goSection", std::make_unique<flutter::EncodableValue>(1));
        return 0;
      case kHotKeyRecipes:
      case kHotKeyRecipesPad:
        shortcut_channel_->InvokeMethod(
            "goSection", std::make_unique<flutter::EncodableValue>(2));
        return 0;
      case kHotKeySettings:
        shortcut_channel_->InvokeMethod("openSettings", nullptr);
        return 0;
      case kGuideHotKey:
        shortcut_channel_->InvokeMethod("openGuide", nullptr);
        return 0;
    }
  }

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
    case WM_ACTIVATE:
      if (LOWORD(wparam) == WA_INACTIVE) {
        UnregisterShoppedHotKeys(hwnd);
      } else {
        RegisterShoppedHotKeys(hwnd);
      }
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
