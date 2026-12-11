import AppKit
import SwiftUI

struct WelcomeStep: View {
  var body: some View {
    OnboardingStepChrome(
      icon: {
        Image(nsImage: NSApplication.shared.applicationIconImage)
          .resizable()
          .frame(width: 72, height: 72)
      },
      title: Text("onboarding.welcome.title"),
      description: Text("onboarding.welcome.description"),
      content: { EmptyView() }
    )
  }
}
