import SwiftUI
import SpriteKit

struct CarbonBrushGameView: View {
    let onBrushed: () -> Void

    private let scene: CarbonBrushScene

    init(onBrushed: @escaping () -> Void) {
        let scene = CarbonBrushScene(size: CGSize(width: 1600, height: 900))
        scene.scaleMode = .resizeFill
        scene.onBrushed = onBrushed
        self.scene = scene
        self.onBrushed = onBrushed
    }

    var body: some View {
        SpriteView(scene: scene)
    }
}

