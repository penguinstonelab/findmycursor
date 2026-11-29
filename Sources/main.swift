// FindMyCursor — double-tap Control to show sonar rings around the mouse cursor.
// Single-file menu bar app. Build with scripts/build.sh (no Xcode project).

import AppKit
import QuartzCore
import ServiceManagement

// MARK: - Tuning

enum Config {
    static let doubleTapWindow: TimeInterval = 0.35   // max gap between release #1 and press #2
    static let maxHold: TimeInterval = 0.35           // a longer hold is a shortcut, not a tap
    static let ringDiameter: CGFloat = 160
    static let totalDuration: CFTimeInterval = 0.65
    static let ringCount = 3
    static let ringStagger: CFTimeInterval = 0.1
    static let colors: [NSColor] = [
        NSColor(srgbRed: 0.22, green: 1.0, blue: 0.08, alpha: 1), // neon green
        NSColor(srgbRed: 0.0, green: 1.0, blue: 1.0, alpha: 1),   // cyan
        NSColor(srgbRed: 0.22, green: 1.0, blue: 0.08, alpha: 1),
    ]
}

// MARK: - Double-tap Control detector

/// Fires when Control (left or right) is tapped twice with nothing else in between:
/// Ctrl down -> up -> down -> up, each hold short, gap <= doubleTapWindow.
final class DoubleControlDetector {
    var onDoubleTap: () -> Void = {}

    private let leftControl: Int64 = 59
    private let rightControl: Int64 = 62
    private let otherModifiers: CGEventFlags = [.maskShift, .maskAlternate, .maskCommand, .maskSecondaryFn]

    private var completedTaps = 0
    private var pressTime: TimeInterval?
    private var lastReleaseTime: TimeInterval = 0

    func reset() {
        completedTaps = 0
        pressTime = nil
    }

    func handle(type: CGEventType, event: CGEvent) {
        let now = ProcessInfo.processInfo.systemUptime
        switch type {
        case .flagsChanged:
            let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
            let flags = event.flags
            guard keyCode == leftControl || keyCode == rightControl,
                  flags.intersection(otherModifiers).isEmpty else {
                reset()
                return
            }
            if flags.contains(.maskControl) {
                // Press. A second tap must start soon after the first one ended.
                if completedTaps == 1 && now - lastReleaseTime > Config.doubleTapWindow {
                    completedTaps = 0
                }
                pressTime = now
            } else {
                // Release.
                guard let pressed = pressTime, now - pressed <= Config.maxHold else {
                    reset()
                    return
                }
                pressTime = nil
                completedTaps += 1
                lastReleaseTime = now
                if completedTaps >= 2 {
                    reset()
                    onDoubleTap()
                }
            }
        default:
            // Any key or mouse button in between cancels the sequence.
            reset()
        }
    }
}

// MARK: - Sonar overlay

final class PingOverlay {
    private var windows: [NSWindow] = []

    func ping() {
        let mouse = NSEvent.mouseLocation
        let r = Config.ringDiameter / 2 + 8
        let ringRect = NSRect(x: mouse.x - r, y: mouse.y - r, width: r * 2, height: r * 2)

        // One window per display the rings touch, so pings near a screen edge still look right.
        for screen in NSScreen.screens where screen.frame.intersects(ringRect) {
            show(at: mouse, on: screen)
        }
    }

    private func show(at globalPoint: NSPoint, on screen: NSScreen) {
        let window = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.setFrame(screen.frame, display: false)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .screenSaver
        window.ignoresMouseEvents = true
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]

        let view = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
        view.wantsLayer = true
        window.contentView = view
        guard let root = view.layer else { return }

        let center = CGPoint(x: globalPoint.x - screen.frame.minX, y: globalPoint.y - screen.frame.minY)
        let ringDuration = Config.totalDuration - Config.ringStagger * Double(Config.ringCount - 1)
        let start = CACurrentMediaTime()

        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak self, weak window] in
            guard let window else { return }
            window.orderOut(nil)
            self?.windows.removeAll { $0 === window }
        }

        for i in 0..<Config.ringCount {
            let ring = CAShapeLayer()
            ring.frame = root.bounds
            ring.fillColor = nil
            ring.strokeColor = Config.colors[i % Config.colors.count].cgColor
            ring.lineWidth = 4
            ring.opacity = 0
            // Dark halo keeps the neon visible on white backgrounds.
            ring.shadowColor = NSColor.black.cgColor
            ring.shadowOpacity = 0.7
            ring.shadowRadius = 2
            ring.shadowOffset = .zero
            root.addSublayer(ring)

            let from = circle(center: center, diameter: 12)
            let to = circle(center: center, diameter: Config.ringDiameter)
            ring.path = to

            let grow = CABasicAnimation(keyPath: "path")
            grow.fromValue = from
            grow.toValue = to
            grow.timingFunction = CAMediaTimingFunction(name: .easeOut)

            let fade = CAKeyframeAnimation(keyPath: "opacity")
            fade.values = [1, 1, 0]
            fade.keyTimes = [0, 0.35, 1]

            let group = CAAnimationGroup()
            group.animations = [grow, fade]
            group.duration = ringDuration
            group.beginTime = start + Config.ringStagger * Double(i)
            group.isRemovedOnCompletion = true
            ring.add(group, forKey: "ping")
        }
        CATransaction.commit()

        windows.append(window)
        window.orderFrontRegardless()
    }

    private func circle(center: CGPoint, diameter: CGFloat) -> CGPath {
        CGPath(ellipseIn: CGRect(x: center.x - diameter / 2, y: center.y - diameter / 2,
                                 width: diameter, height: diameter), transform: nil)
    }
}

// MARK: - Keyboard event tap

let detector = DoubleControlDetector()
var eventTap: CFMachPort?

func eventTapCallback(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent, refcon: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? {
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
        detector.reset()
    } else {
        detector.handle(type: type, event: event)
    }
    return Unmanaged.passUnretained(event)
}

/// Listen-only tap: needs Input Monitoring permission, never modifies or blocks events.
func startEventTap() -> Bool {
    if eventTap != nil { return true }
    let types: [CGEventType] = [.flagsChanged, .keyDown, .leftMouseDown, .rightMouseDown, .otherMouseDown, .scrollWheel]
    let mask = types.reduce(CGEventMask(0)) { $0 | (CGEventMask(1) << $1.rawValue) }
    guard let tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .listenOnly,
                                      eventsOfInterest: mask, callback: eventTapCallback, userInfo: nil) else {
        return false
    }
    let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
    CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
    CGEvent.tapEnable(tap: tap, enable: true)
    eventTap = tap
    return true
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private let overlay = PingOverlay()
    private var permissionItem: NSMenuItem!
    private var loginItem: NSMenuItem!
    private var retryTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        detector.onDoubleTap = { [weak self] in self?.overlay.ping() }

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            let image = NSImage(systemSymbolName: "scope", accessibilityDescription: "FindMyCursor")
            image?.isTemplate = true
            button.image = image
        }

        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(withTitle: "Test Ping", action: #selector(testPing), keyEquivalent: "").target = self
        permissionItem = menu.addItem(withTitle: "Grant Keyboard Access…", action: #selector(openPermissionSettings), keyEquivalent: "")
        permissionItem.target = self
        menu.addItem(.separator())
        loginItem = menu.addItem(withTitle: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        loginItem.target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit FindMyCursor", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu

        if !startEventTap() {
            requestPermission()
        }
        refreshMenu()
    }

    // Ask for Input Monitoring, explain it, then poll until it is granted.
    private func requestPermission() {
        if !CGPreflightListenEventAccess() {
            CGRequestListenEventAccess()
        }
        let alert = NSAlert()
        alert.messageText = "FindMyCursor needs Input Monitoring"
        alert.informativeText = """
            To detect a double-tap of Control, turn on FindMyCursor in \
            System Settings → Privacy & Security → Input Monitoring.

            FindMyCursor only looks at the Control key's timing. It never records, stores or sends anything you type.

            If pings don't start within a few seconds of turning it on, quit and reopen FindMyCursor.
            """
        alert.addButton(withTitle: "Open System Settings")
        alert.addButton(withTitle: "Later")
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn {
            openPermissionSettings()
        }
        retryTimer?.invalidate()
        retryTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] timer in
            if startEventTap() {
                timer.invalidate()
                self?.refreshMenu()
            }
        }
    }

    private func refreshMenu() {
        permissionItem.isHidden = eventTap != nil
        loginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
    }

    func menuWillOpen(_ menu: NSMenu) { refreshMenu() }

    @objc private func testPing() {
        // Let the menu close first so the rings aren't drawn under it.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in self?.overlay.ping() }
    }

    @objc private func openPermissionSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!
        NSWorkspace.shared.open(url)
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            let alert = NSAlert(error: error)
            alert.informativeText = "Move FindMyCursor to your Applications folder and try again.\n\n\(error.localizedDescription)"
            alert.runModal()
        }
        refreshMenu()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
