import SpriteKit

final class PowderScene: SKScene {
    // 回调：拖动累计达到目标时间时通知 SwiftUI
    var onFinished: (() -> Void)?

    private var waterBuddy: SKSpriteNode!
    private var powderNode: SKSpriteNode!
    private var isDragging = false
    private var totalDragTime: TimeInterval = 0
    private var lastDragUpdate: TimeInterval?
    private var didFinish = false

    private var dustEmitter: SKEmitterNode?
    private var lastDustSpawnTime: TimeInterval?

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = .clear

        setupBackground()
        setupWaterBuddy()
        setupPowder()
    }

    private func setupBackground() {
        let background = SKSpriteNode(imageNamed: "factoryBackground")
        background.position = CGPoint(x: size.width / 2, y: size.height / 2)
        background.size = size
        background.zPosition = -1
        addChild(background)
    }

    private func setupWaterBuddy() {
        // 活性炭后，水宝应为 clear-but-toxic 状态
        waterBuddy = SKSpriteNode(imageNamed: "cleanButToxic")
        waterBuddy.setScale(0.32)
        waterBuddy.position = CGPoint(x: size.width * 0.5, y: size.height * 0.55)
        waterBuddy.zPosition = 0.5
        addChild(waterBuddy)
    }

    private func setupPowder() {
        powderNode = SKSpriteNode(imageNamed: "powder")
        powderNode.setScale(0.22)
        powderNode.position = CGPoint(x: size.width * 0.78, y: size.height * 0.35)
        powderNode.zPosition = 0.6
        addChild(powderNode)
    }

    // MARK: - Touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        if powderNode.contains(location) {
            isDragging = true
            lastDragUpdate = touch.timestamp
            // 按住时向左旋转 45 度
            let angle = CGFloat(-Double.pi / 4)
            powderNode.run(SKAction.rotate(toAngle: angle, duration: 0.12, shortestUnitArc: true))
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isDragging, let touch = touches.first else { return }
        let location = touch.location(in: self)
        powderNode.position = location
        updateDragTime(currentTimestamp: touch.timestamp)
        spawnDust(at: location, timestamp: touch.timestamp)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        stopDragging()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        stopDragging()
    }

    private func stopDragging() {
        isDragging = false
        lastDragUpdate = nil
        lastDustSpawnTime = nil
        // 恢复角度
        powderNode.run(SKAction.rotate(toAngle: 0, duration: 0.12, shortestUnitArc: true))
    }

    // MARK: - Drag timing

    private func updateDragTime(currentTimestamp: TimeInterval) {
        guard !didFinish else { return }
        guard let last = lastDragUpdate else {
            lastDragUpdate = currentTimestamp
            return
        }
        let delta = currentTimestamp - last
        totalDragTime += delta
        lastDragUpdate = currentTimestamp

        if totalDragTime >= 1.5 {
            didFinish = true
            Task { @MainActor in
                BackgroundMusicPlayer.shared.playEffect()
            }
            onFinished?()
        }
    }

    // MARK: - Dust particles (手写简易粒子)

    private func spawnDust(at position: CGPoint, timestamp: TimeInterval) {
        let interval: TimeInterval = 0.03
        if let last = lastDustSpawnTime, timestamp - last < interval {
            return
        }
        lastDustSpawnTime = timestamp

        // 在粉末下方生成几颗大白点，缓慢下落后消失
        for _ in 0..<5 {
            let radius: CGFloat = 6
            let dot = SKShapeNode(circleOfRadius: radius)
            dot.fillColor = .white
            dot.strokeColor = .white
            dot.lineWidth = 0
            dot.zPosition = powderNode.zPosition + 0.1

            let dx = CGFloat.random(in: -30...30)
            let start = CGPoint(x: position.x + dx,
                                y: position.y - powderNode.size.height * 0.4)
            dot.position = start
            addChild(dot)

            let moveDown = SKAction.moveBy(x: 0, y: -120, duration: 1.0)
            let fadeOut = SKAction.fadeOut(withDuration: 1.0)
            let group = SKAction.group([moveDown, fadeOut])
            dot.run(group) { [weak dot] in
                dot?.removeFromParent()
            }
        }
    }
}

