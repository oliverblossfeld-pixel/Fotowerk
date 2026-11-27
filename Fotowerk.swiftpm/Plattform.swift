import SwiftUI

#if os(macOS)
import AppKit
typealias PlatformFont = NSFont
#else
import UIKit
typealias PlatformFont = UIFont
#endif

/// Akzentfarbe – dieselbe wie in Blattwerk.
let teal = Color(red: 0.08, green: 0.43, blue: 0.40)

/// Trefferflächen in Bildschirmpunkten: für Finger größer als für die Maus.
enum Touch {
    #if os(macOS)
    static let handle: CGFloat = 16
    static let cropCorner: CGFloat = 22
    static let knob: CGFloat = 7
    #else
    static let handle: CGFloat = 30
    static let cropCorner: CGFloat = 34
    static let knob: CGFloat = 11
    #endif
}
