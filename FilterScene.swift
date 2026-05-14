import SpriteKit

final class FilterScene: SKScene {
    // 回调：当两个垃圾都被清理出屏幕时调用
    var onAllTrashCleared: (() -> Void)?

    private var waterBuddy: SKSpriteNode?
    private var trash1: SKSpriteNode?
    private var trash2: SKSpriteNode?
    private var netNode: SKSpriteNode?

    private var trash1Cleared = false
    private var trash2Cleared = false
    private var didReportCleared = false
    private var draggingNet = false

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = .clear

        // 背景：净水厂内部（与 SwiftUI 背景一致）
        let background = SKSpriteNode(imageNamed: "factoryBackground")
        background.position = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
        background.size = size
        background.zPosition = -1
        addChild(background)

        // 水宝：依旧是污染状态，放在中间略偏下
        let waterBuddy = SKSpriteNode(imageNamed: "dirty")
        waterBuddy.position = CGPoint(x: size.width * 0.5, y: size.height * 0.45)
        waterBuddy.setScale(0.32)
        waterBuddy.zPosition = 0.6
        addChild(waterBuddy)
        self.waterBuddy = waterBuddy

        // 固体垃圾：左右分布，稍微靠近水宝
        let trash1 = SKSpriteNode(imageNamed: "rubbish1")
        trash1.position = CGPoint(x: size.width * 0.3, y: size.height * 0.5)
        trash1.setScale(0.3)
        trash1.zPosition = 0.5
        addChild(trash1)
        self.trash1 = trash1
        
        let trash2 = SKSpriteNode(imageNamed: "rubbish2")
        trash2.position = CGPoint(x: size.width * 0.7, y: size.height * 0.52)
        trash2.setScale(0.3)
        trash2.zPosition = 0.5
        addChild(trash2)
        self.trash2 = trash2

        // 抄网：放在右下角，初始根据 isNetEnabled 决定是否可见
        let net = SKSpriteNode(imageNamed: "net")
        net.position = CGPoint(x: size.width * 0.82, y: size.height * 0.45)
        net.setScale(0.4)
        net.zPosition = 0.7
        net.isHidden = false
        addChild(net)
        self.netNode = net
    }

    // MARK: - 触摸控制抄网移动

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let net = netNode else { return }
        let location = touch.location(in: self)

        if net.contains(location) {
            draggingNet = true
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard draggingNet, let touch = touches.first, let net = netNode else { return }
        let location = touch.location(in: self)
        net.position = location
        handleCollisions()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        draggingNet = false
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        draggingNet = false
    }

    // MARK: - 碰撞与清理逻辑

    private func handleCollisions() {
        guard let net = netNode else { return }

        if let t1 = trash1, !trash1Cleared, net.frame.intersects(t1.frame) {
            clear(trashNode: t1, isFirst: true)
        }

        if let t2 = trash2, !trash2Cleared, net.frame.intersects(t2.frame) {
            clear(trashNode: t2, isFirst: false)
        }
    }

    private func clear(trashNode: SKSpriteNode, isFirst: Bool) {
        let direction: CGFloat = trashNode.position.x < size.width / 2 ? -1 : 1
        let moveOut = SKAction.moveBy(x: direction * size.width, y: 0, duration: 0.4)
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let group = SKAction.group([moveOut, fadeOut])

        trashNode.run(group) { [weak self, weak trashNode] in
            guard let self = self else { return }
            trashNode?.removeFromParent()
            if isFirst {
                self.trash1Cleared = true
                self.trash1 = nil
            } else {
                self.trash2Cleared = true
                self.trash2 = nil
            }

            Task { @MainActor in
                BackgroundMusicPlayer.shared.playEffect()
            }

            self.checkIfAllCleared()
        }
    }

    private func checkIfAllCleared() {
        guard !didReportCleared, trash1Cleared, trash2Cleared else { return }
        didReportCleared = true
        onAllTrashCleared?()
    }
}
