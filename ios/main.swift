// CPF iOS 宿主：一个 UIKit 全屏 WKWebView，加载打进 App bundle 的同一份 HTML。
// 构建（模拟器，无签名）：见 build.sh；截图由 CI 用 `xcrun simctl io booted screenshot` 拍整屏。
// 页面固定读 bundle 里的 gallery-sm.html：iOS 沙盒里没有 Examples/dist 那条路径。

import UIKit
import WebKit

final class HostViewController: UIViewController, WKNavigationDelegate {
    var web: WKWebView!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        web = WKWebView(frame: view.bounds)
        web.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        web.navigationDelegate = self
        view.addSubview(web)

        guard let page = Bundle.main.url(forResource: "gallery-sm", withExtension: "html") else {
            FileHandle.standardError.write("ERR 页面不在 bundle 里: gallery-sm.html\n".data(using: .utf8)!)
            return
        }
        web.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        FileHandle.standardError.write("PAGE loaded\n".data(using: .utf8)!)
        webView.scrollView.setContentOffset(.zero, animated: false)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        FileHandle.standardError.write("ERR nav: \(error)\n".data(using: .utf8)!)
    }
}

final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = HostViewController()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

UIApplicationMain(
    CommandLine.argc,
    CommandLine.unsafeArgv,
    nil,
    NSStringFromClass(AppDelegate.self)
)
