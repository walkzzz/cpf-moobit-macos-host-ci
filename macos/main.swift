// CPF macOS 宿主：一个 WKWebView 窗口，加载 Examples/dist 里的同一份 HTML。
// 用法：./CpfHostMac --page dist/gallery-sm.html --shot dist/macos-gallery-412.png --width 412 --height 839
// 编译：swiftc -O main.swift -o CpfHostMac -framework AppKit -framework WebKit

import AppKit
import WebKit

struct Options {
    var page: String = ""
    var shot: String? = nil
    var width: Int = 412
    var height: Int = 839
}

func parseOptions(_ args: [String]) -> Options {
    var o = Options()
    var i = 1
    while i < args.count {
        switch args[i] {
        case "--page":
            i += 1
            if i < args.count { o.page = args[i] }
        case "--shot":
            i += 1
            if i < args.count { o.shot = args[i] }
        case "--width":
            i += 1
            if i < args.count, let v = Int(args[i]) { o.width = v }
        case "--height":
            i += 1
            if i < args.count, let v = Int(args[i]) { o.height = v }
        default:
            break
        }
        i += 1
    }
    return o
}

final class Host: NSObject, NSApplicationDelegate, WKNavigationDelegate {
    let options: Options
    var window: NSWindow!
    var web: WKWebView!
    var finished = false

    init(options: Options) {
        self.options = options
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let rect = NSRect(x: 0, y: 0, width: options.width, height: options.height)
        window = NSWindow(
            contentRect: rect,
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "CPF 宿主（macOS / WKWebView）"
        window.center()

        web = WKWebView(frame: rect)
        web.navigationDelegate = self
        window.contentView = web
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        let pageURL = URL(fileURLWithPath: options.page)
        guard FileManager.default.fileExists(atPath: pageURL.path) else {
            FileHandle.standardError.write("ERR page 不存在: \(options.page)\n".data(using: .utf8)!)
            NSApp.terminate(nil)
            return
        }
        web.loadFileURL(pageURL, allowingReadAccessTo: pageURL.deletingLastPathComponent())
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard let shotPath = options.shot else { return }
        if finished { return }
        finished = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            let config = WKSnapshotConfiguration()
            config.rect = NSRect(x: 0, y: 0, width: self.options.width, height: self.options.height)
            self.web.takeSnapshot(with: config) { image, error in
                guard let image = image,
                      let tiff = image.tiffRepresentation,
                      let rep = NSBitmapImageRep(data: tiff),
                      let png = rep.representation(using: .png, properties: [:]) else {
                    FileHandle.standardError.write("ERR snapshot: \(String(describing: error))\n".data(using: .utf8)!)
                    NSApp.terminate(nil)
                    return
                }
                do {
                    let url = URL(fileURLWithPath: shotPath)
                    try FileManager.default.createDirectory(
                        at: url.deletingLastPathComponent(),
                        withIntermediateDirectories: true
                    )
                    try png.write(to: url)
                    FileHandle.standardError.write(
                        "SHOT \(shotPath) \(rep.pixelsWide)x\(rep.pixelsHigh)\n".data(using: .utf8)!
                    )
                } catch {
                    FileHandle.standardError.write("ERR write: \(error)\n".data(using: .utf8)!)
                }
                NSApp.terminate(nil)
            }
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        FileHandle.standardError.write("ERR nav: \(error)\n".data(using: .utf8)!)
        NSApp.terminate(nil)
    }
}

let options = parseOptions(CommandLine.arguments)
guard !options.page.isEmpty else {
    FileHandle.standardError.write("用法: CpfHostMac --page <html> [--shot png] [--width N] [--height N]\n".data(using: .utf8)!)
    exit(2)
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let host = Host(options: options)
app.delegate = host
app.run()
