#ifndef RUNNER_TRAY_H_
#define RUNNER_TRAY_H_

#include <flutter/binary_messenger.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>
#include <shellapi.h>

#include <memory>
#include <vector>

class SigilboxTray {
 public:
  SigilboxTray(HWND hwnd, flutter::BinaryMessenger* messenger);
  ~SigilboxTray();

  bool Handle(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam);

 private:
  void Install(int width, int height, const std::vector<uint8_t>& rgba);
  void ShowMenu(HWND hwnd);
  void Present(HWND hwnd);
  void Lock();
  void Quit(HWND hwnd);
  HICON IconFromRgba(int width, int height, const std::vector<uint8_t>& rgba);

  HWND hwnd_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  NOTIFYICONDATAW nid_{};
  HICON icon_ = nullptr;
  bool ready_ = false;
  bool exiting_ = false;
};

#endif
