#if canImport(SwiftUI) && canImport(SceneKit) && canImport(UIKit)
import SwiftUI
import SceneKit
import Game

public struct ContentView: View {
    private let controller: ResonanceSceneController

    public init(controller: ResonanceSceneController = ResonanceSceneController()) {
        self.controller = controller
    }

    public var body: some View {
        SceneKitContainer(controller: controller)
            .ignoresSafeArea()
            .background(Color.black)
    }
}

struct SceneKitContainer: UIViewRepresentable {
    typealias UIViewType = SCNView

    let controller: ResonanceSceneController

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller)
    }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        controller.attach(to: view)

        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        view.addGestureRecognizer(tapGesture)

        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}

    final class Coordinator: NSObject {
        private let controller: ResonanceSceneController

        init(controller: ResonanceSceneController) {
            self.controller = controller
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = gesture.view as? SCNView else { return }
            let location = gesture.location(in: view)
            controller.handleTap(in: view, location: location)
        }
    }
}
#endif
