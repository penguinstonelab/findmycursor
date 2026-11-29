// Drives DoubleControlDetector with synthetic events. Run: scripts/test.sh
import AppKit

var fired = 0
let d = DoubleControlDetector()
d.onDoubleTap = { fired += 1 }

func ctrl(_ down: Bool, right: Bool = false, extra: CGEventFlags = []) {
    let e = CGEvent(keyboardEventSource: nil, virtualKey: right ? 62 : 59, keyDown: down)!
    e.flags = (down ? CGEventFlags.maskControl : CGEventFlags()).union(extra)
    d.handle(type: .flagsChanged, event: e)
}
func key() { d.handle(type: .keyDown, event: CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: true)!) }
func wait(_ s: Double) { Thread.sleep(forTimeInterval: s) }
var failures = 0
func check(_ name: String, _ expected: Int, _ body: () -> Void) {
    fired = 0; d.reset(); body()
    let ok = fired == expected
    if !ok { failures += 1 }
    print(ok ? "PASS" : "FAIL", name, "(fired \(fired), expected \(expected))")
}

check("quick double tap fires", 1) { ctrl(true); ctrl(false); wait(0.1); ctrl(true); ctrl(false) }
check("right control works", 1) { ctrl(true, right: true); ctrl(false, right: true); ctrl(true, right: true); ctrl(false, right: true) }
check("single tap does not fire", 0) { ctrl(true); ctrl(false) }
check("slow gap does not fire", 0) { ctrl(true); ctrl(false); wait(0.45); ctrl(true); ctrl(false) }
check("long hold does not fire", 0) { ctrl(true); wait(0.45); ctrl(false); ctrl(true); ctrl(false) }
check("key in between cancels", 0) { ctrl(true); ctrl(false); key(); ctrl(true); ctrl(false) }
check("ctrl+key shortcut then tap does not fire", 0) { ctrl(true); key(); ctrl(false); ctrl(true); ctrl(false) }
check("shift held cancels", 0) { ctrl(true, extra: .maskShift); ctrl(false, extra: .maskShift); ctrl(true); ctrl(false) }
check("triple tap fires once", 1) { for _ in 0..<3 { ctrl(true); ctrl(false) } }
check("slow then quick pair fires", 1) { ctrl(true); ctrl(false); wait(0.45); ctrl(true); ctrl(false); wait(0.05); ctrl(true); ctrl(false) }

func checkBool(_ name: String, _ condition: Bool) {
    if !condition { failures += 1 }
    print(condition ? "PASS" : "FAIL", name)
}

let suiteName = "findmycursor.test.\(UUID().uuidString)"
let testDefaults = UserDefaults(suiteName: suiteName)!

checkBool("style defaults to standard when unset", Config.currentStyle(defaults: testDefaults) == .standard)
testDefaults.set("bogus", forKey: Config.styleDefaultsKey)
checkBool("invalid stored style falls back to standard", Config.currentStyle(defaults: testDefaults) == .standard)
Config.setCurrentStyle(.stupidExtraLarge, defaults: testDefaults)
checkBool("selected style persists in defaults", Config.currentStyle(defaults: testDefaults) == .stupidExtraLarge)
testDefaults.removePersistentDomain(forName: suiteName)

let specs = Config.PingStyle.allCases.map(\.spec)
checkBool("all styles have positive ring duration and growing diameter",
          specs.allSatisfy { $0.ringDuration > 0 && $0.ringCount >= 1 } &&
          zip(specs, specs.dropFirst()).allSatisfy { $0.ringDiameter < $1.ringDiameter })

exit(failures == 0 ? 0 : 1)
