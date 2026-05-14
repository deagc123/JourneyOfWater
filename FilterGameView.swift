import SwiftUI
import SpriteKit

struct FilterGameView: View {
    let onCleared: () -> Void

    private let scene: FilterScene

    init(onCleared: @escaping () -> Void) {
        // 使用 16:9 比例避免上下出现黑边
        let filterScene = FilterScene(size: CGSize(width: 1600, height: 900))
        filterScene.scaleMode = .resizeFill
        filterScene.onAllTrashCleared = onCleared
        self.scene = filterScene
        self.onCleared = onCleared
    }

    var body: some View {
        SpriteView(scene: scene)
    }
}

