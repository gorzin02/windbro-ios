import SwiftUI
import NetworkExtension

struct ContentView: View {
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var statusText: String = "قطع شده"
    @State private var isConnected: Bool = false
    @State private var manager: NETunnelProviderManager?

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("WindBro iOS")
                    .font(.largeTitle)
                    .bold()

                Text("وضعیت: \(statusText)")
                    .foregroundColor(isConnected ? .green : .red)
                    .font(.headline)

                Form {
                    Section(header: Text("اطلاعات اکانت Windscribe")) {
                        TextField("نام کاربری", text: $username)
                            .autocapitalization(.none)
                        SecureField("رمز عبور", text: $password)
                    }
                }
                .frame(height: 150)

                Button(action: {
                    if isConnected {
                        disconnectVPN()
                    } else {
                        connectVPN()
                    }
                }) {
                    Text(isConnected ? "قطع اتصال" : "اتصال")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isConnected ? Color.red : Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 30)
            .navigationBarHidden(true)
            .onAppear {
                loadVPNManager()
            }
        }
    }

    private func loadVPNManager() {
        NETunnelProviderManager.loadAllFromPreferences { managers, error in
            if let existing = managers?.first {
                self.manager = existing
            } else {
                let newManager = NETunnelProviderManager()
                let proto = NETunnelProviderProtocol()
                proto.providerBundleIdentifier = "com.windbro.app.tunnel"
                proto.serverAddress = "WindBro"
                newManager.protocolConfiguration = proto
                newManager.localizedDescription = "WindBro VPN"
                newManager.isEnabled = true
                self.manager = newManager
            }
        }
    }

    private func connectVPN() {
        guard let manager = manager else { return }
        statusText = "در حال اتصال..."
        manager.saveToPreferences { error in
            if let error = error {
                statusText = "خطا در ذخیره: \(error.localizedDescription)"
                return
            }
            manager.loadFromPreferences { _ in
                do {
                    try manager.connection.startVPNTunnel()
                    isConnected = true
                    statusText = "متصل (موتور شروع به کار کرد)"
                } catch {
                    statusText = "خطا در اتصال: \(error.localizedDescription)"
                }
            }
        }
    }

    private func disconnectVPN() {
        manager?.connection.stopVPNTunnel()
        isConnected = false
        statusText = "قطع شده"
    }
}
