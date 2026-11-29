#include "tray.h"

#include <flutter/encodable_value.h>
#include <flutter/standard_method_codec.h>

#include <memory>

namespace {

constexpr UINT kTrayMessage = WM_APP + 21;

const flutter::EncodableValue* MapValue(const flutter::EncodableMap& map,
                                        const char* key) {
  auto found = map.find(flutter::EncodableValue(key));
  if (found == map.end()) {
    return nullptr;
  }
  return &found->second;
}

}  // namespace

SigilboxTray::SigilboxTray(HWND hwnd, flutter::BinaryMessenger* messenger)
    : hwnd_(hwnd) {
  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "dev.quad4.sigilbox/tray",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() != "setIcon") {
          result->NotImplemented();
          return;
        }
        const auto* args = std::get_if<flutter::EncodableMap>(call.arguments());
        if (args == nullptr) {
          result->Error("icon", "Icon bytes were missing");
          return;
        }
        const auto* width = MapValue(*args, "width");
        const auto* height = MapValue(*args, "height");
        const auto* rgba = MapValue(*args, "rgba");
        const auto* width_value = width == nullptr
                                      ? nullptr
                                      : std::get_if<int32_t>(width);
        const auto* height_value = height == nullptr
                                       ? nullptr
                                       : std::get_if<int32_t>(height);
        const auto* pixels =
            rgba == nullptr ? nullptr : std::get_if<std::vector<uint8_t>>(rgba);
        if (width_value == nullptr || height_value == nullptr ||
            pixels == nullptr) {
          result->Error("icon", "Icon bytes were missing");
          return;
        }
        Install(*width_value, *height_value, *pixels);
        result->Success();
      });
}

SigilboxTray::~SigilboxTray() {
  if (channel_) {
    channel_->SetMethodCallHandler(nullptr);
  }
  if (ready_) {
    Shell_NotifyIconW(NIM_DELETE, &nid_);
    ready_ = false;
  }
  if (icon_ != nullptr) {
    DestroyIcon(icon_);
    icon_ = nullptr;
  }
}

HICON SigilboxTray::IconFromRgba(int width,
                                 int height,
                                 const std::vector<uint8_t>& rgba) {
  if (width <= 0 || height <= 0 ||
      rgba.size() < static_cast<size_t>(width) * static_cast<size_t>(height) * 4) {
    return nullptr;
  }
  BITMAPV5HEADER header = {};
  header.bV5Size = sizeof(header);
  header.bV5Width = width;
  header.bV5Height = -height;
  header.bV5Planes = 1;
  header.bV5BitCount = 32;
  header.bV5Compression = BI_BITFIELDS;
  header.bV5RedMask = 0x00ff0000;
  header.bV5GreenMask = 0x0000ff00;
  header.bV5BlueMask = 0x000000ff;
  header.bV5AlphaMask = 0xff000000;
  HDC screen = GetDC(nullptr);
  void* bits = nullptr;
  HBITMAP color = CreateDIBSection(screen, reinterpret_cast<BITMAPINFO*>(&header),
                                   DIB_RGB_COLORS, &bits, nullptr, 0);
  ReleaseDC(nullptr, screen);
  if (color == nullptr || bits == nullptr) {
    if (color != nullptr) {
      DeleteObject(color);
    }
    return nullptr;
  }
  auto* pixels = static_cast<uint8_t*>(bits);
  const int count = width * height;
  for (int i = 0; i < count; i++) {
    pixels[i * 4 + 0] = rgba[static_cast<size_t>(i) * 4 + 2];
    pixels[i * 4 + 1] = rgba[static_cast<size_t>(i) * 4 + 1];
    pixels[i * 4 + 2] = rgba[static_cast<size_t>(i) * 4 + 0];
    pixels[i * 4 + 3] = rgba[static_cast<size_t>(i) * 4 + 3];
  }
  HBITMAP mask = CreateBitmap(width, height, 1, 1, nullptr);
  ICONINFO info = {};
  info.fIcon = TRUE;
  info.hbmColor = color;
  info.hbmMask = mask;
  HICON icon = CreateIconIndirect(&info);
  DeleteObject(color);
  DeleteObject(mask);
  return icon;
}

void SigilboxTray::Install(int width,
                           int height,
                           const std::vector<uint8_t>& rgba) {
  HICON next = IconFromRgba(width, height, rgba);
  if (next == nullptr) {
    return;
  }
  if (icon_ != nullptr) {
    DestroyIcon(icon_);
  }
  icon_ = next;
  nid_.cbSize = sizeof(nid_);
  nid_.hWnd = hwnd_;
  nid_.uID = 1;
  nid_.uFlags = NIF_MESSAGE | NIF_ICON | NIF_TIP;
  nid_.uCallbackMessage = kTrayMessage;
  nid_.hIcon = icon_;
  wcsncpy_s(nid_.szTip, L"Sigilbox", _TRUNCATE);
  if (ready_) {
    Shell_NotifyIconW(NIM_MODIFY, &nid_);
    return;
  }
  ready_ = Shell_NotifyIconW(NIM_ADD, &nid_) == TRUE;
}

void SigilboxTray::Present(HWND hwnd) {
  ShowWindow(hwnd, SW_SHOWNORMAL);
  SetForegroundWindow(hwnd);
}

void SigilboxTray::Lock() {
  if (channel_) {
    channel_->InvokeMethod("lock", nullptr);
  }
}

void SigilboxTray::Quit(HWND hwnd) {
  exiting_ = true;
  if (ready_) {
    Shell_NotifyIconW(NIM_DELETE, &nid_);
    ready_ = false;
  }
  DestroyWindow(hwnd);
}

void SigilboxTray::ShowMenu(HWND hwnd) {
  HMENU menu = CreatePopupMenu();
  AppendMenuW(menu, MF_STRING, 1, L"Show");
  AppendMenuW(menu, MF_STRING, 2, L"Lock");
  AppendMenuW(menu, MF_STRING, 3, L"Quit");
  POINT point;
  GetCursorPos(&point);
  SetForegroundWindow(hwnd);
  TrackPopupMenu(menu, TPM_RIGHTALIGN | TPM_BOTTOMALIGN, point.x, point.y, 0,
                 hwnd, nullptr);
  PostMessage(hwnd, WM_NULL, 0, 0);
  DestroyMenu(menu);
}

bool SigilboxTray::Handle(HWND hwnd,
                          UINT message,
                          WPARAM wparam,
                          LPARAM lparam) {
  if (message == kTrayMessage) {
    if (lparam == WM_LBUTTONUP || lparam == WM_LBUTTONDBLCLK) {
      Present(hwnd);
    } else if (lparam == WM_RBUTTONUP) {
      ShowMenu(hwnd);
    }
    return true;
  }
  if (message == WM_COMMAND) {
    switch (LOWORD(wparam)) {
      case 1:
        Present(hwnd);
        return true;
      case 2:
        Lock();
        return true;
      case 3:
        Quit(hwnd);
        return true;
      default:
        break;
    }
  }
  if (message == WM_CLOSE && ready_ && !exiting_) {
    ShowWindow(hwnd, SW_HIDE);
    return true;
  }
  return false;
}
