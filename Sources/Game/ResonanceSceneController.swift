#if canImport(SceneKit) && canImport(UIKit)
import SceneKit
import UIKit
import Engine
import Data

public final class ResonanceSceneController: NSObject {
    private let configuration: SceneConfiguration
    private let physicsEngine: PhysicsEngine
    private let audioEngine: AudioEngine
    private let audioMapper: ImpactAudioMapper
    private(set) var scene: SCNScene
    private let sphereNode: SCNNode
    private let cameraNode: SCNNode

    public override init() {
        self.configuration = .default
        self.physicsEngine = PhysicsEngine()
        self.scene = SCNScene()
        self.audioEngine = AudioEngine()
        self.audioMapper = .default
        self.sphereNode = SCNNode()
        self.cameraNode = SCNNode()
        super.init()
        setupScene()
        audioEngine.start()
    }

    private func setupScene() {
        scene.background.contents = UIColor.black
        scene.physicsWorld.contactDelegate = self

        let camera = SCNCamera()
        camera.usesOrthographicProjection = false
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(x: 0, y: 2, z: 6)
        cameraNode.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(cameraNode)

        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light?.type = .ambient
        ambientLight.light?.intensity = 500
        scene.rootNode.addChildNode(ambientLight)

        let directionalLight = SCNNode()
        directionalLight.light = SCNLight()
        directionalLight.light?.type = .directional
        directionalLight.light?.intensity = 1200
        directionalLight.eulerAngles = SCNVector3(-Float.pi / 3, 0, 0)
        scene.rootNode.addChildNode(directionalLight)

        let planeGeometry = SCNPlane(width: configuration.planeSize, height: configuration.planeSize)
        planeGeometry.firstMaterial?.diffuse.contents = configuration.planeColor
        let planeNode = SCNNode(geometry: planeGeometry)
        planeNode.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0)
        planeNode.physicsBody = physicsEngine.makeStaticBody()
        planeNode.physicsBody?.categoryBitMask = PhysicsCategory.plane
        planeNode.physicsBody?.contactTestBitMask = PhysicsCategory.sphere
        planeNode.physicsBody?.collisionBitMask = PhysicsCategory.sphere
        scene.rootNode.addChildNode(planeNode)

        let sphereGeometry = SCNSphere(radius: configuration.sphereRadius)
        sphereGeometry.segmentCount = 48
        sphereGeometry.firstMaterial?.diffuse.contents = configuration.sphereColor
        sphereNode.geometry = sphereGeometry
        sphereNode.position = SCNVector3(0, Float(configuration.sphereRadius + 0.5), 0)
        physicsEngine.configurePhysics(for: sphereNode, mass: 1.2)
        sphereNode.physicsBody?.categoryBitMask = PhysicsCategory.sphere
        sphereNode.physicsBody?.contactTestBitMask = PhysicsCategory.plane
        sphereNode.physicsBody?.collisionBitMask = PhysicsCategory.plane
        scene.rootNode.addChildNode(sphereNode)
    }

    public func attach(to view: SCNView) {
        view.scene = scene
        view.autoenablesDefaultLighting = false
        view.allowsCameraControl = false
        view.backgroundColor = .black
        view.pointOfView = cameraNode
        view.isPlaying = true
    }

    public func handleTap(in view: SCNView, location: CGPoint) {
        let hitResults = view.hitTest(location, options: [.searchMode: SCNHitTestSearchMode.closest.rawValue])
        if hitResults.contains(where: { $0.node == sphereNode }) {
            let randomHorizontal = Float.random(in: -1.0...1.0)
            let impulse = SCNVector3(randomHorizontal * configuration.impulseMagnitude,
                                     configuration.impulseMagnitude,
                                     randomHorizontal * configuration.impulseMagnitude)
            physicsEngine.applyImpulse(impulse, to: sphereNode)
        }
    }
}

private enum PhysicsCategory {
    static let plane: Int = 1 << 0
    static let sphere: Int = 1 << 1
}

extension ResonanceSceneController: SCNPhysicsContactDelegate {
    public func physicsWorld(_ world: SCNPhysicsWorld, didBegin contact: SCNPhysicsContact) {
        let velocity = relativeImpactVelocity(from: contact)
        let materialA = material(for: contact.nodeA)
        let materialB = material(for: contact.nodeB)
        let parameters = audioMapper.parameters(forRelativeVelocity: velocity,
                                                materialA: materialA,
                                                materialB: materialB)
        if parameters.amplitude > 0.0001 {
            audioEngine.triggerImpact(frequency: parameters.frequency,
                                      amplitude: parameters.amplitude,
                                      decay: parameters.decay)
        }
    }
}

private extension ResonanceSceneController {
    func material(for node: SCNNode) -> ImpactMaterial {
        node === sphereNode ? .metal : .wood
    }

    func relativeImpactVelocity(from contact: SCNPhysicsContact) -> Double {
        let velocityA = contact.nodeA.physicsBody?.velocity ?? SCNVector3Zero
        let velocityB = contact.nodeB.physicsBody?.velocity ?? SCNVector3Zero
        let delta = SCNVector3(velocityA.x - velocityB.x,
                               velocityA.y - velocityB.y,
                               velocityA.z - velocityB.z)
        let dx = Double(delta.x)
        let dy = Double(delta.y)
        let dz = Double(delta.z)
        return sqrt(dx * dx + dy * dy + dz * dz)
    }
}
#endif
