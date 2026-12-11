import SwiftUI

struct TransportLabel: View {
  let transport: AudioInputDevice.Transport

  var text: Text {
    switch transport {
    case .builtIn: Text("audio.transport.built_in")
    case .usb: Text("audio.transport.usb")
    case .bluetooth: Text("audio.transport.bluetooth")
    case .hdmi: Text("audio.transport.hdmi")
    case .airPlay: Text("audio.transport.air_play")
    case .virtual: Text("audio.transport.virtual")
    case .aggregate: Text("audio.transport.aggregate")
    case .unknown: Text("audio.transport.unknown")
    }
  }

  var body: some View { text }
}
