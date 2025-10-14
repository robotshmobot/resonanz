#if canImport(SceneKit)
import SceneKit
#endif

public struct SceneConfiguration {
#if canImport(SceneKit)
    public let planeSize: CGFloat
    public let planeColor: NSColorCompatible
    public let sphereRadius: CGFloat
    public let sphereColor: NSColorCompatible
    public let impulseMagnitude: Float
#endif

    public init(
#if canImport(SceneKit)
        planeSize: CGFloat = 4.0,
        planeColor: NSColorCompatible = .systemTeal,
        sphereRadius: CGFloat = 0.3,
        sphereColor: NSColorCompatible = .systemPink,
        impulseMagnitude: Float = 4.0
#endif
    ) {
#if canImport(SceneKit)
        self.planeSize = planeSize
        self.planeColor = planeColor
        self.sphereRadius = sphereRadius
        self.sphereColor = sphereColor
        self.impulseMagnitude = impulseMagnitude
#endif
    }

    public static var `default`: SceneConfiguration { SceneConfiguration() }
}

#if canImport(SceneKit)
#if canImport(UIKit)
import UIKit
public typealias NSColorCompatible = UIColor
#elseif canImport(AppKit)
import AppKit
public typealias NSColorCompatible = NSColor
#endif
#endif
