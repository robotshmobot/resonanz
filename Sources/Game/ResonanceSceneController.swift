#if canImport(SceneKit) && canImport(UIKit)
import SceneKit
import UIKit
import Engine
import Data

public final class ResonanceSceneController: NSObject {
    private let configuration: SceneConfiguration
    private let physicsEngine: PhysicsEngine
    private(set) var scene: SCNScene
    private let sphereNode: SCNNode
    private let cameraNode: SCNNode

    public override init() {
        self.configuration = .default
        self.physicsEngine = PhysicsEngine()
        self.scene = SCNScene()
        self.sphereNode = SCNNode()
        self.cameraNode = SCNNode()
        super.init()
        setupScene()
    }

    private func setupScene() {
        scene.background.contents = UIColor.black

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
        scene.rootNode.addChildNode(planeNode)

        let sphereGeometry = SCNSphere(radius: configuration.sphereRadius)
        sphereGeometry.segmentCount = 48
        sphereGeometry.firstMaterial?.diffuse.contents = configuration.sphereColor
        sphereNode.geometry = sphereGeometry
        sphereNode.position = SCNVector3(0, Float(configuration.sphereRadius + 0.5), 0)
        physicsEngine.configurePhysics(for: sphereNode, mass: 1.2)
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
#endif
