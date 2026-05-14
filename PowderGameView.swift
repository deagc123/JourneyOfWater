import SwiftUI
import SpriteKit

struct PowderGameView: View {
    let onFinished: () -> Void

    private let scene: PowderScene

    init(onFinished: @escaping () -> Void) {
        let scene = PowderScene(size: CGSize(width: 1600, height: 900))
        scene.scaleMode = .resizeFill
        scene.onFinished = onFinished
        self.scene = scene
        self.onFinished = onFinished
    }

    var body: some View {
        SpriteView(scene: scene)
    }
}

