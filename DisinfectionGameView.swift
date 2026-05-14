import SwiftUI

struct DisinfectionGameView: View {
    let onResult: (Bool) -> Void

    @State private var level: Double = 0.2   // 0.0 ~ 1.0
    @State private var isRunning: Bool = false
    @State private var timeRemaining: Double = 10.0
    @State private var hasFinished: Bool = false
    @State private var valveAngle: Angle = .zero
    @State private var tapPulse: Bool = false

    // 安全氯量区间（略窄，居中）
    private let safeRange: ClosedRange<Double> = 0.45...0.65

    var body: some View {
        VStack(spacing: 12) {
            HStack(alignment: .center, spacing: 16) {
                VStack(spacing: 8) {
                    // 倒计时
                    Text("\(Int(ceil(timeRemaining))) s")
                        .font(.subheadline.monospacedDigit())
                        .foregroundColor(.white)

                    // 水宝
                    Image("cleanButToxic")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 110)
                        .shadow(radius: 6)

                    // 氯量条
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.15))

                        GeometryReader { geo in
                            let width = geo.size.width
                            let barHeight = geo.size.height * 0.5

                            // 安全区
                            let safeStart = width * safeRange.lowerBound
                            let safeEnd = width * safeRange.upperBound
                            let safeWidth = safeEnd - safeStart

                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.green.opacity(0.7))
                                .frame(width: safeWidth, height: barHeight)
                                .position(x: safeStart + safeWidth / 2,
                                          y: geo.size.height / 2)

                            // 当前氯量填充
                            let clampedLevel = max(0, min(1, level))
                            let currentWidth = clampedLevel * width

                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.cyan)
                                .frame(width: currentWidth, height: barHeight)
                                .position(x: currentWidth / 2,
                                          y: geo.size.height / 2)
                        }
                    }
                    .frame(height: 26)
                }

                Spacer()

                // 右侧阀门按钮
                VStack(spacing: 4) {
                    Text("TAP")
                        .font(.caption2.bold())
                        .foregroundColor(.white.opacity(0.9))
                        .scaleEffect(tapPulse ? 1.3 : 0.85)

                    Button(action: tapValve) {
                        Image("valve")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80)
                            .rotationEffect(valveAngle)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .onAppear(perform: startIfNeeded)
        .onChange(of: level) { _ in
            // 限制范围在 0...1
            level = max(0, min(1, level))
        }
        .onReceive(Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()) { _ in
            tick()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                tapPulse = true
            }
        }
    }

    private func startIfNeeded() {
        if !isRunning && !hasFinished {
            isRunning = true
            timeRemaining = 10.0
            level = 0.2
        }
    }

    private func tapValve() {
        guard !hasFinished else {
            // 重置以便重玩
            isRunning = false
            hasFinished = false
            startIfNeeded()
            onResult(false)
            return
        }

        // 每次点击阀门，氯量增加一小块
        level += 0.08

        // 阀门旋转一圈动画
        withAnimation(.easeInOut(duration: 0.4)) {
            valveAngle += .degrees(360)
        }
    }

    private func tick() {
        guard isRunning, !hasFinished else { return }

        let dt: Double = 0.05
        timeRemaining -= dt

        // 氯量缓慢衰减
        level -= 0.01 * dt * 10   // 约每秒下降 0.01

        if timeRemaining <= 0 {
            timeRemaining = 0
            isRunning = false
            hasFinished = true

            let success = safeRange.contains(level)
            if success {
                Task { @MainActor in
                    BackgroundMusicPlayer.shared.playEffect()
                }
            }
            onResult(success)
        }
    }
}

