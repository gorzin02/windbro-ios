import NetworkExtension
import Foundation

class PacketTunnelProvider: NEPacketTunnelProvider {
    private var tunnelSettings: NEPacketTunnelNetworkSettings?

    override func startTunnel(options: [String : NSObject]?, completionHandler: @escaping (Error?) -> Void) {
        guard let sharedURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.windbro.app") else {
            completionHandler(NSError(domain: "WindBro", code: 1, userInfo: [NSLocalizedDescriptionKey: "App Group not found"]))
            return
        }

        let configURL = sharedURL.appendingPathComponent("config.json")
        guard FileManager.default.fileExists(atPath: configURL.path) else {
            completionHandler(NSError(domain: "WindBro", code: 2, userInfo: [NSLocalizedDescriptionKey: "Config file missing"]))
            return
        }

        let settings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "127.0.0.1")
        let ipv4 = NEIPv4Settings(addresses: ["172.19.0.1"], subnetMasks: ["255.255.255.252"])
        ipv4.includedRoutes = [NEIPv4Route.default()]
        settings.ipv4Settings = ipv4

        let dns = NEDNSSettings(servers: ["1.1.1.1", "8.8.8.8"])
        settings.dnsSettings = dns
        settings.mtu = 1400

        setTunnelNetworkSettings(settings) { error in
            if let error = error {
                completionHandler(error)
                return
            }
            // Start sing-box (Libbox) engine with configURL here once Libbox.xcframework is linked
            completionHandler(nil)
        }
    }

    override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}
