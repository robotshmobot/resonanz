import Foundation

public enum ImpactMaterial: Hashable {
    case metal
    case wood
    case rubber
}

public struct ImpactSoundParameters: Equatable {
    public let frequency: Double
    public let amplitude: Double
    public let decay: Double

    public init(frequency: Double, amplitude: Double, decay: Double) {
        self.frequency = frequency
        self.amplitude = amplitude
        self.decay = decay
    }
}

public struct ImpactAudioMapper {
    public struct MaterialProfile {
        public let minFrequency: Double
        public let maxFrequency: Double
        public let minDecay: Double
        public let maxDecay: Double
        public let gain: Double

        public init(minFrequency: Double,
                    maxFrequency: Double,
                    minDecay: Double,
                    maxDecay: Double,
                    gain: Double) {
            self.minFrequency = minFrequency
            self.maxFrequency = maxFrequency
            self.minDecay = minDecay
            self.maxDecay = maxDecay
            self.gain = gain
        }
    }

    public let materialProfiles: [ImpactMaterial: MaterialProfile]
    public let maxVelocity: Double

    public init(materialProfiles: [ImpactMaterial: MaterialProfile], maxVelocity: Double = 12.0) {
        self.materialProfiles = materialProfiles
        self.maxVelocity = maxVelocity
    }

    public func parameters(forRelativeVelocity velocity: Double,
                            materialA: ImpactMaterial,
                            materialB: ImpactMaterial) -> ImpactSoundParameters {
        let profileA = materialProfiles[materialA] ?? Self.defaultProfile
        let profileB = materialProfiles[materialB] ?? Self.defaultProfile
        let clampedVelocity = max(0, min(velocity, maxVelocity))
        let normalizedVelocity = maxVelocity > 0 ? clampedVelocity / maxVelocity : 0

        let minFrequency = (profileA.minFrequency + profileB.minFrequency) * 0.5
        let maxFrequency = (profileA.maxFrequency + profileB.maxFrequency) * 0.5
        let frequency = minFrequency + (maxFrequency - minFrequency) * normalizedVelocity

        let baseGain = (profileA.gain + profileB.gain) * 0.5
        let amplitude = min(baseGain * normalizedVelocity, 1.0)

        let minDecay = (profileA.minDecay + profileB.minDecay) * 0.5
        let maxDecay = (profileA.maxDecay + profileB.maxDecay) * 0.5
        let decay = minDecay + (maxDecay - minDecay) * normalizedVelocity

        return ImpactSoundParameters(frequency: frequency, amplitude: amplitude, decay: decay)
    }
}

public extension ImpactAudioMapper {
    static let `default` = ImpactAudioMapper(
        materialProfiles: [
            .metal: MaterialProfile(minFrequency: 480, maxFrequency: 1300, minDecay: 0.25, maxDecay: 1.4, gain: 0.95),
            .wood: MaterialProfile(minFrequency: 220, maxFrequency: 700, minDecay: 0.35, maxDecay: 1.1, gain: 0.75),
            .rubber: MaterialProfile(minFrequency: 160, maxFrequency: 420, minDecay: 0.5, maxDecay: 1.6, gain: 0.55)
        ],
        maxVelocity: 12.0
    )

    private static let defaultProfile = MaterialProfile(minFrequency: 220,
                                                         maxFrequency: 660,
                                                         minDecay: 0.3,
                                                         maxDecay: 1.0,
                                                         gain: 0.6)
}
