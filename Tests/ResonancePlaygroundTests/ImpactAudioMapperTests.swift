import XCTest
@testable import Engine

final class ImpactAudioMapperTests: XCTestCase {
    func testZeroVelocityProducesNoAmplitude() {
        let mapper = ImpactAudioMapper.default
        let parameters = mapper.parameters(forRelativeVelocity: 0,
                                           materialA: .metal,
                                           materialB: .wood)
        XCTAssertEqual(parameters.amplitude, 0)
        let expectedFrequency = (mapper.materialProfiles[.metal]!.minFrequency +
                                 mapper.materialProfiles[.wood]!.minFrequency) * 0.5
        XCTAssertEqual(parameters.frequency, expectedFrequency)
        let expectedDecay = (mapper.materialProfiles[.metal]!.minDecay +
                             mapper.materialProfiles[.wood]!.minDecay) * 0.5
        XCTAssertEqual(parameters.decay, expectedDecay)
    }

    func testHighVelocityClampsAmplitude() {
        let mapper = ImpactAudioMapper.default
        let parameters = mapper.parameters(forRelativeVelocity: mapper.maxVelocity * 2,
                                           materialA: .metal,
                                           materialB: .wood)
        XCTAssertLessThanOrEqual(parameters.amplitude, 1.0)
        XCTAssertGreaterThan(parameters.amplitude, 0.7)
        XCTAssertGreaterThan(parameters.frequency, 800)
        XCTAssertGreaterThan(parameters.decay, 0.9)
    }

    func testMaterialProfilesAffectFrequency() {
        let mapper = ImpactAudioMapper.default
        let metalWood = mapper.parameters(forRelativeVelocity: mapper.maxVelocity * 0.5,
                                          materialA: .metal,
                                          materialB: .wood)
        let woodRubber = mapper.parameters(forRelativeVelocity: mapper.maxVelocity * 0.5,
                                           materialA: .wood,
                                           materialB: .rubber)
        XCTAssertGreaterThan(metalWood.frequency, woodRubber.frequency)
        XCTAssertGreaterThan(metalWood.amplitude, woodRubber.amplitude)
    }
}
