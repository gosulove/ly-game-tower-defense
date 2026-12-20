import SwiftUI
import UIKit

/// 應用程式入口（鎖定僅支援豎屏 Portrait）
@main
struct LYTowerDefenseApp: App {
    @UIApplicationDelegateAdaptor(PortraitAppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            RootCoordinatorView()
                .preferredColorScheme(.light)
                .statusBarHidden(true)
        }
    }
}

/// 確保 iPhone 與 iPad 均強制鎖定豎屏方向
final class PortraitAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        .portrait
    }
}
