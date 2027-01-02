import AppKit
import ApplicationServices
import XCTest

/// One element of the accessibility tree of hosted content, as VoiceOver reads it: for the render
/// tests that check what a control is called, what it hints and what a list row says.
///
/// SwiftUI's own elements answer the informal accessibility protocol and do not cast to
/// `NSAccessibilityProtocol`, so every attribute is read through key-value coding. The tree is only
/// as complete as offscreen hosting makes it: the rows of a list hang off their cells, and the
/// content of a `ScrollView` exposes only its AppKit controls, so a test hosts a page directly when
/// it needs the page's own elements.
@MainActor
struct AccessibilityElement {
  let object: NSObject

  var role: String { string("accessibilityRole") }
  var label: String { string("accessibilityLabel") }
  var value: String { string("accessibilityValue") }
  var help: String { string("accessibilityHelp") }
  var identifier: String { string("accessibilityIdentifier") }
  /// What it says: its label, or, for a text, its value.
  var text: String { label.isEmpty ? value : label }
  /// Where it is on the screen, in AppKit's coordinates (y grows upwards); zero without a frame.
  var frame: CGRect { (attribute("accessibilityFrame") as? NSValue)?.rectValue ?? .zero }

  var children: [AccessibilityElement] {
    ((attribute("accessibilityChildren") as? [Any]) ?? []).compactMap {
      ($0 as? NSObject).map(AccessibilityElement.init)
    }
  }

  /// The element and everything under it, each once and at most `limit` of them: the tree can
  /// lead back to an element already visited.
  func all(limit: Int = 4_000) -> [AccessibilityElement] {
    var seen = Set<ObjectIdentifier>()
    var found: [AccessibilityElement] = []
    func visit(_ element: AccessibilityElement, depth: Int) {
      guard depth < 40, found.count < limit, seen.insert(ObjectIdentifier(element.object)).inserted
      else { return }
      found.append(element)
      for child in element.children { visit(child, depth: depth + 1) }
    }
    visit(self, depth: 0)
    return found
  }

  /// The first element at or under this one with `identifier`.
  func first(identifier: String) -> AccessibilityElement? {
    all().first { $0.identifier == identifier }
  }

  /// The first element at or under this one with `role` ("AXCheckBox", "AXSlider").
  func first(role: String) -> AccessibilityElement? {
    all().first { $0.role == role }
  }

  /// Every element reachable from `view` or from any view inside it, each once. A list's rows are
  /// reached through their cells, which the root of the tree does not list.
  static func everything(in view: NSView) -> [AccessibilityElement] {
    var seen = Set<ObjectIdentifier>()
    var found: [AccessibilityElement] = []
    func walk(_ view: NSView) {
      for element in AccessibilityElement(object: view).all()
      where seen.insert(ObjectIdentifier(element.object)).inserted {
        found.append(element)
      }
      view.subviews.forEach(walk)
    }
    walk(view)
    return found
  }

  /// The system's own progress indicators drawn under `view`, found as AppKit views or as
  /// accessibility elements, each named by its class or role. They spin on in a hidden window and
  /// with Reduce Motion; the panel's `ProgressRing` and its `ProgressBar` without an amount stop
  /// then and carry neither role, so they are never among them.
  static func systemProgressIndicators(in view: NSView) -> [String] {
    var found: [String] = []
    func walk(_ view: NSView) {
      if view is NSProgressIndicator, !view.isHidden { found.append(String(describing: type(of: view))) }
      view.subviews.forEach(walk)
    }
    walk(view)
    let roles: Set<String> = [
      NSAccessibility.Role.progressIndicator.rawValue, NSAccessibility.Role.busyIndicator.rawValue,
    ]
    found += everything(in: view).map(\.role).filter(roles.contains)
    return found
  }

  private func attribute(_ key: String) -> Any? {
    guard object.responds(to: NSSelectorFromString(key)) else { return nil }
    return object.value(forKey: key)
  }

  private func string(_ key: String) -> String {
    switch attribute(key) {
    case let text as String: text
    case let text as NSAttributedString: text.string
    case let number as NSNumber: number.stringValue
    default: ""
    }
  }
}

/// Makes the test host look, to SwiftUI, like an app an accessibility client is talking to.
///
/// SwiftUI may build no accessibility elements for hosted content until a client such as VoiceOver
/// has asked the app something: macOS 26 never does, and macOS 27 not always (a test run alone on
/// 27.0.1 found an empty tree). The render tests read that tree, so on a Mac with no client running
/// (a hosted CI runner) every page looked empty; every test that reads it connects first.
/// One request to this app's own element, sent the way a client sends it, is enough; it is made
/// off the main thread because the app answers it there.
enum AccessibilityClient {
  @MainActor private static var isConnected = false

  /// Runs the main run loop until the request is answered. It is not `async`: XCTest looks only
  /// every tenth of a second whether an async `setUp` has ended, and every panel test would wait.
  @MainActor static func connect() {
    guard !isConnected else { return }
    isConnected = true
    let pid = getpid()
    let answered = DispatchSemaphore(value: 0)
    DispatchQueue.global().async {
      let app = AXUIElementCreateApplication(pid)
      AXUIElementSetMessagingTimeout(app, 5)
      // Both answer "unsupported" from AppKit; the requests themselves are what count.
      _ = AXUIElementSetAttributeValue(app, "AXManualAccessibility" as CFString, kCFBooleanTrue)
      _ = AXUIElementSetAttributeValue(app, "AXEnhancedUserInterface" as CFString, kCFBooleanTrue)
      answered.signal()
    }
    while answered.wait(timeout: .now()) == .timedOut {
      _ = RunLoop.main.run(mode: .default, before: Date().addingTimeInterval(0.01))
    }
  }
}

enum PanelTestSupport {
  /// The layouts of a fit test worth drawing in `language`; `sizes` starts with the smallest.
  /// Words run out of room in the smallest window, so every language is drawn there. The other
  /// sizes are drawn in English and Brazilian Portuguese, the longest translation, and dark, which
  /// changes colors and not metrics, in English.
  static func layouts(_ language: String, sizes: [NSSize], dark: Bool = true) -> [(size: NSSize, dark: Bool)] {
    let drawn = ["en", "pt-BR"].contains(language) ? sizes : Array(sizes.prefix(1))
    return (dark && language == "en" ? [false, true] : [false]).flatMap { dark in drawn.map { ($0, dark) } }
  }

  /// Waits until the views below `root` hold still, or for `limit` at the longest: until no view came,
  /// went, moved or asked for layout for 100 ms in which the main thread kept its time. On a busy
  /// machine it runs late, and the wait goes on. It never lays out: doing so on every turn sends
  /// AppKit round the window's constraints until it gives up. Only for a check of the layout; a test
  /// that needs a picture, a reply or an animation waits for that.
  static func still(_ root: NSView, atMost limit: Duration) async throws {
    func layout() -> Int {
      var hasher = Hasher()
      func add(_ view: NSView) {
        hasher.combine(ObjectIdentifier(view))
        hasher.combine(view.isHidden)
        hasher.combine(view.needsLayout)
        hasher.combine(NSStringFromRect(view.frame))
        view.subviews.forEach(add)
      }
      add(root)
      return hasher.finalize()
    }
    let clock = ContinuousClock()
    let end = clock.now + limit
    var last = layout()
    var turns = 0
    while turns < 5, clock.now < end {
      let start = clock.now
      try await Task.sleep(for: .milliseconds(20), tolerance: .zero)
      let late = clock.now - start > .milliseconds(35)
      let now = layout()
      turns = now == last && !late ? turns + 1 : 0
      last = now
    }
  }

  /// Skips a test of how the system draws or drives an unshown window where macOS 26 does it
  /// differently from macOS 27 and the difference cannot be observed without a desktop. The
  /// behaviour on macOS 26 is then unverified, not passed: check it there by hand.
  static func skipBeforeMacOS27(_ reason: String) throws {
    let current = ProcessInfo.processInfo.operatingSystemVersion
    if current.majorVersion < 27 { throw XCTSkip("\(reason) (macOS \(current.majorVersion))") }
  }
}
