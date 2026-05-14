import SpriteKit

final class CarbonBrushScene: SKScene {
    // 回调：刷完一次后通知 SwiftUI
    var onBrushed: (() -> Void)?

    private var waterBuddy: SKSpriteNode!
    private var carbonNode: SKSpriteNode!
    private var hasBrushed = false
    private var draggingCarbon = false

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = .clear

        setupBackground()
        setupWaterBuddy()
        setupCarbon()
    }

    private func setupBackground() {
        let background = SKSpriteNode(imageNamed: "factoryBackground")
        background.position = CGPoint(x: size.width / 2, y: size.height / 2)
        background.size = size
        background.zPosition = -1
        addChild(background)
    }

    private func setupWaterBuddy() {
        waterBuddy = SKSpriteNode(imageNamed: "dirty")
        waterBuddy.setScale(0.32)
        waterBuddy.position = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        waterBuddy.zPosition = 0.5
        addChild(waterBuddy)
    }

    private func setupCarbon() {
        carbonNode = SKSpriteNode(imageNamed: "carbon")
        // 再缩小 30%
        carbonNode.setScale(0.2)
        carbonNode.position = CGPoint(x: size.width * 0.75, y: size.height * 0.35)
        carbonNode.zPosition = 0.6
        addChild(carbonNode)
    }

    // MARK: - Touch handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        if carbonNode.contains(location) {
            draggingCarbon = true
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard draggingCarbon, let touch = touches.first else { return }
        let location = touch.location(in: self)
        carbonNode.position = location
        handleBrush()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        draggingCarbon = false
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        draggingCarbon = false
    }

    private func handleBrush() {
        guard !hasBrushed else { return }

        if carbonNode.frame.intersects(waterBuddy.frame.insetBy(dx: 10, dy: 10)) {
            hasBrushed = true

            // 切换为 clearButToxic 形态
            let newTexture = SKTexture(imageNamed: "cleanButToxic")
            waterBuddy.texture = newTexture

            // 从水宝中心向外的简易“烟花”粒子效果
            let emitter = SKEmitterNode()
            emitter.particleTexture = SKTexture(imageNamed: "carbon")
            emitter.particleColorBlendFactor = 0.0
            emitter.particleBirthRate = 280
            emitter.numParticlesToEmit = 90
            emitter.particleLifetime = 0.8
            emitter.particleLifetimeRange = 0.2
            emitter.particlePositionRange = CGVector(dx: 4, dy: 4)
            emitter.emissionAngleRange = .pi * 2
            emitter.particleSpeed = 220
            emitter.particleSpeedRange = 70
            emitter.particleAlpha = 0.9
            emitter.particleAlphaRange = 0.1
            emitter.particleAlphaSpeed = -1.5
            emitter.particleScale = 0.08
            emitter.particleScaleRange = 0.04
            emitter.particleScaleSpeed = -0.2
            emitter.particleBlendMode = .add

            emitter.position = waterBuddy.position
            emitter.zPosition = waterBuddy.zPosition + 0.1
            addChild(emitter)

            let wait = SKAction.wait(forDuration: 1.0)
            emitter.run(wait) { [weak emitter] in
                emitter?.removeFromParent()
            }

            Task { @MainActor in
                BackgroundMusicPlayer.shared.playEffect()
            }

            onBrushed?()
        }
    }
}

