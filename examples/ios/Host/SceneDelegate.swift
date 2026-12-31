import ScoopApp
import UIKit

final class SceneDelegate: ScoopSceneHost<GallerySceneEvents> {
    override func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
                        options: UIScene.ConnectionOptions) {
        NotificationCenter.default.addObserver(self, selector: #selector(configureWindow),
                                               name: UIWindow.didBecomeKeyNotification, object: nil)
        super.scene(scene, willConnectTo: session, options: options)
    }

    @objc private func configureWindow(_ notification: Notification) {
        guard let window = notification.object as? UIWindow,
              window.windowScene?.delegate === self,
              let view = window.rootViewController?.view, view.layer is CAMetalLayer else { return }
        NotificationCenter.default.removeObserver(self, name: UIWindow.didBecomeKeyNotification, object: nil)
        // UiHost clips painting to the safe rect. Keep system chrome outside that
        // rect in sync with the dynamic background, including after rotation.
        let safe = view.safeAreaLayoutGuide
        func edge() -> UIView {
            let strip = UIView()
            strip.backgroundColor = .systemBackground
            strip.isUserInteractionEnabled = false
            strip.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(strip)
            return strip
        }
        let top = edge(), bottom = edge(), left = edge(), right = edge()
        NSLayoutConstraint.activate([
            top.topAnchor.constraint(equalTo: view.topAnchor),
            top.bottomAnchor.constraint(equalTo: safe.topAnchor),
            bottom.topAnchor.constraint(equalTo: safe.bottomAnchor),
            bottom.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            left.leftAnchor.constraint(equalTo: view.leftAnchor),
            left.rightAnchor.constraint(equalTo: safe.leftAnchor),
            right.leftAnchor.constraint(equalTo: safe.rightAnchor),
            right.rightAnchor.constraint(equalTo: view.rightAnchor)
        ] + [top, bottom].flatMap { [
            $0.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            $0.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ] } + [left, right].flatMap { [
            $0.topAnchor.constraint(equalTo: safe.topAnchor),
            $0.bottomAnchor.constraint(equalTo: safe.bottomAnchor)
        ] })
    }
}

enum GallerySceneEvents: ScoopSceneEventHandling {
    static func handle(_ event: ScoopSceneEvent, in scene: UIScene, payload: AnyObject?) {
        let operation: Int32
        switch event {
        case .connect: operation = Int32(ScoopGalleryConnect)
        case .disconnect: operation = Int32(ScoopGalleryDisconnect)
        case .openURL, .notificationResponse: return
        }
        let gallery = AppDelegate.gallery
        guard let callback = gallery.scene else { return }
        let result = withExtendedLifetime(scene) {
            callback(gallery.context, Unmanaged.passUnretained(scene).toOpaque(), operation)
        }
        if result == 0 {
            NSLog("Could not handle Scoop Gallery scene event %d", operation)
        }
    }
}
