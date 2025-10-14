#if canImport(SceneKit)
import SceneKit
#endif

public struct PhysicsEngine {
    public init() {}

#if canImport(SceneKit)
    public func configurePhysics(for node: SCNNode, mass: CGFloat, isDynamic: Bool = true) {
        let physicsBody = SCNPhysicsBody.dynamic()
        physicsBody.mass = mass
        physicsBody.friction = 0.5
        physicsBody.restitution = 0.9
        physicsBody.damping = 0.1
        physicsBody.isAffectedByGravity = true
        node.physicsBody = physicsBody
        node.physicsBody?.isAffectedByGravity = isDynamic
    }

    public func applyImpulse(_ impulse: SCNVector3, to node: SCNNode) {
        node.physicsBody?.applyForce(impulse, asImpulse: true)
    }

    public func makeStaticBody() -> SCNPhysicsBody {
        let body = SCNPhysicsBody.static()
        body.restitution = 0.5
        body.friction = 1.0
        return body
    }
#endif
}
