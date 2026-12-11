import SwiftUI

struct SettingsView: View {
  @Bindable var preferences: Preferences
  let deviceCatalog: AudioDeviceCatalog

  var body: some View {
    Form {
      Section("settings.general.title") {
        Toggle("settings.general.show_dock_icon", isOn: $preferences.showDockIcon)
        Toggle("settings.general.show_overlay", isOn: $preferences.showOverlay)
      }

      Section("settings.microphone.title") {
        MicrophonePicker(
          preferences: preferences,
          deviceCatalog: deviceCatalog
        )
      }

      Section("settings.hotkey.title") {
        Picker("settings.hotkey.key", selection: $preferences.hotkeyPreset) {
          ForEach(HotkeyPreset.allCases, id: \.self) { preset in
            HotkeyPresetLabel(preset: preset).tag(preset)
          }
        }
        .pickerStyle(.menu)

        Picker("settings.hotkey.mode", selection: $preferences.hotkeyMode) {
          ForEach(HotkeyMode.allCases, id: \.self) { mode in
            HotkeyModeLabel(mode: mode).tag(mode)
          }
        }
        .pickerStyle(.radioGroup)
      }
    }
    .formStyle(.grouped)
  }
}

private struct MicrophonePicker: View {
  @Bindable var preferences: Preferences
  let deviceCatalog: AudioDeviceCatalog

  var body: some View {
    Picker("settings.microphone.input_device", selection: $preferences.microphoneUID) {
      Text("settings.microphone.system_default").tag(String?.none)
      ForEach(deviceCatalog.devices) { device in
        Text(
          "settings.microphone.device \(device.name) \(TransportLabel(transport: device.transport).text)"
        )
        .tag(String?.some(device.uid))
      }

      // If the stored UID doesn't match any present device, surface it
      // as a disabled "Unavailable" row so the picker has *something*
      // to display for the current selection — otherwise SwiftUI shows
      // an empty picker and the user can't tell what's happening.
      if let uid = preferences.microphoneUID,
        !deviceCatalog.devices.contains(where: { $0.uid == uid })
      {
        Text("settings.microphone.unavailable").tag(String?.some(uid))
      }
    }
    .pickerStyle(.menu)
  }
}
