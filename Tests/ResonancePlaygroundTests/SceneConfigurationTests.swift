import XCTest
@testable import Data

final class SceneConfigurationTests: XCTestCase {
    func testDefaultConfiguration() {
        let configuration = SceneConfiguration.default
        #if canImport(SceneKit)
        XCTAssertGreaterThan(configuration.planeSize, 0)
        XCTAssertGreaterThan(configuration.sphereRadius, 0)
        XCTAssertGreaterThan(configuration.impulseMagnitude, 0)
        #else
        XCTAssertNotNil(configuration as Any)
        #endif
    }
}
