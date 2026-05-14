import SwiftUI

struct ContentView: View {
    @State private var stage: StoryStage = .title
    @State private var dialogueIndex: Int = 0
    @State private var filterCleared: Bool = false
    @State private var carbonBrushed: Bool = false
    @State private var powderFinished: Bool = false
    @State private var disinfectionSuccess: Bool? = nil
    @State private var showDisinfectionIntro: Bool = false
    @State private var disinfectionMessage: String? = nil

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            contentForStage

            // 文本提示层
            if stage == .disinfection {
                if showDisinfectionIntro, let line = currentDialogueLine {
                    DialogueBar(text: line)
                } else if let msg = disinfectionMessage {
                    DialogueBar(text: msg)
                }
            } else if let line = currentDialogueLine {
                DialogueBar(text: line)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            handleTap()
        }
        .animation(.easeInOut, value: stage)
    }

    @ViewBuilder
    private var contentForStage: some View {
        switch stage {
        case .title:
            ZStack {
                Image("riverBackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    Spacer()

                    Image("title")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 480)
                        .shadow(radius: 8)

                    Text("Tap anywhere to begin")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .shadow(radius: 4)
                        .padding(.bottom, 40)
                }
                .padding(.horizontal, 32)
            }

        case .introEarth:
            ZStack {
                VStack {
                    Spacer()

                    Image("earth")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 320)
                        .shadow(radius: 10)

                    Spacer()
                }
            }

        case .freshwaterPie:
            ZStack {
                VStack {
                    Spacer()

                    ZStack {
                        Image("earth")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 320)

                        // 简单的淡水饼图叠加在地球上方，稍微透明
                        PieSliceShape(startAngle: .degrees(-90), endAngle: .degrees(-50))
                            .fill(Color.cyan.opacity(0.7))
                            .frame(maxWidth: 260, maxHeight: 260)

                        PieSliceShape(startAngle: .degrees(-50), endAngle: .degrees(270))
                            .fill(Color.blue.opacity(0.4))
                            .frame(maxWidth: 260, maxHeight: 260)

                        // 在饼图上标注文字（与饼图同一坐标系）
                        Text("Fresh water")
                            .font(.caption.bold())
                            .foregroundColor(.white)
                            .shadow(radius: 2)
                            .offset(x: 50, y: -70)

                        Text("Water we\ncannot drink")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .shadow(radius: 2)
                            .offset(x: -60, y: 50)
                    }
                    .shadow(radius: 10)

                    Spacer()
                }
            }

        case .dirtyRiver:
            GeometryReader { geo in
                ZStack {
                    Image("riverBackground")
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()

                    // 水宝（初始为污染状态），位于画面中下部
                    Image("dirty")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 140)
                        .shadow(radius: 6)
                        .position(x: geo.size.width * 0.5,
                                  y: geo.size.height * 0.68)

                    // 垃圾靠近水宝，两侧分布
                    HStack {
                        Image("rubbish1")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 90)
                            .shadow(radius: 4)

                        Spacer()

                        Image("rubbish2")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 90)
                            .shadow(radius: 4)
                    }
                    .padding(.horizontal, geo.size.width * 0.18)
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
                    .padding(.bottom, 40)
                }
            }

        case .filterSolids:
            ZStack {
                // 背景交给 SpriteKit 内部的场景绘制，这里只保留纯色底
                Color.black
                    .ignoresSafeArea()

                VStack {
                    Spacer()

                    FilterGameView(
                        onCleared: {
                            // 垃圾清理完成时，自动切换到该场景的最后一句对白
                            filterCleared = true
                            let lines = StoryDialogue.lines(for: .filterSolids)
                            if !lines.isEmpty {
                                dialogueIndex = max(dialogueIndex, lines.count - 1)
                            }
                        }
                    )
                        .frame(maxWidth: 700, maxHeight: 380)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(radius: 10)

                    Spacer()
                }
                .padding(.horizontal, 24)
            }

        case .carbonMaze:
            ZStack {
                VStack {
                    Spacer()

                    CarbonBrushGameView(
                        onBrushed: {
                            carbonBrushed = true
                        }
                    )
                    .frame(maxWidth: 700, maxHeight: 380)
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                    Spacer()
                }
                .padding(.horizontal, 24)
            }

        case .sedimentation:
            ZStack {
                VStack {
                    Spacer()

                    PowderGameView(
                        onFinished: {
                            powderFinished = true
                        }
                    )
                    .frame(maxWidth: 700, maxHeight: 380)
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                    Spacer()
                }
                .padding(.horizontal, 24)
            }

        case .disinfection:
            ZStack {
                Image("factoryBackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                VStack {
                    Spacer()

                    ZStack {
                        VStack(spacing: 16) {
                            DisinfectionGameView { success in
                                disinfectionSuccess = success
                                if success {
                                    disinfectionMessage = "The chlorine dose is safe. Now the water is ready to drink."
                                } else {
                                    disinfectionMessage = "The chlorine dose was not safe. Tap the valve again to try a new dose."
                                }
                            }
                        }
                        .padding()
                    }
                    .frame(maxWidth: 700, maxHeight: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                    Spacer()
                }
                .padding(.horizontal, 24)
            }

        case .homeCup:
            ZStack {
                Image("home")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }

        case .ending:
            ZStack {
                Image("home")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
        }
    }

    private var currentDialogueLine: String? {
        let lines = StoryDialogue.lines(for: stage)
        guard !lines.isEmpty else { return nil }
        let index = min(dialogueIndex, lines.count - 1)
        return lines[index]
    }

    private func handleTap() {
        let lines = StoryDialogue.lines(for: stage)

        // 过滤场景有额外交互逻辑
        // 过滤场景：允许在任意对白阶段操作抄网，但进度仍按对白控制
        if stage == .filterSolids {
            let lastIndex = max(lines.count - 1, 0)

            if !filterCleared {
                // 垃圾未清理完成时，只在不是最后一句时推进对白
                if dialogueIndex < lastIndex {
                    dialogueIndex += 1
                }
                // 如果已经是最后一句但仍未清理完成，则点击无效
                return
            } else {
                // 已经清理完成：最后一句展示完后再进入下一场景
                if dialogueIndex < lastIndex {
                    dialogueIndex = lastIndex
                } else {
                    goNext()
                }
                return
            }
        }

        // 活性炭场景：必须先刷过活性炭才能离开
        if stage == .carbonMaze {
            let lastIndex = max(lines.count - 1, 0)

            if !carbonBrushed {
                if dialogueIndex < lastIndex {
                    dialogueIndex += 1
                }
                return
            } else {
                if dialogueIndex < lastIndex {
                    dialogueIndex = lastIndex
                } else {
                    goNext()
                }
                return
            }
        }

        // 沉淀场景：必须完成粉末拖动时间后才能离开
        if stage == .sedimentation {
            let lastIndex = max(lines.count - 1, 0)

            if !powderFinished {
                if dialogueIndex < lastIndex {
                    dialogueIndex += 1
                }
                return
            } else {
                if dialogueIndex < lastIndex {
                    dialogueIndex = lastIndex
                } else {
                    goNext()
                }
                return
            }
        }

        // 消毒场景：先显示一句提示对白，点击后开始交互；结束后根据结果决定是否继续
        if stage == .disinfection {
            // 首次点击：仅隐藏提示对白，开始小游戏
            if showDisinfectionIntro {
                showDisinfectionIntro = false
                disinfectionMessage = nil
                return
            }

            // 小游戏结束且成功时，点击任意位置进入下一场景
            if disinfectionSuccess == true {
                goNext()
            }
            // 未成功或仍在进行中时，不响应点击
            return
        }

        // 消毒场景：必须成功调节到安全区才能离开
        if stage == .disinfection {
            if disinfectionSuccess == true {
                goNext()
            }
            return
        }

        // 其他场景：标题没有对话，直接进入下一场景
        if lines.isEmpty {
            goNext()
            return
        }

        if dialogueIndex + 1 < lines.count {
            dialogueIndex += 1
        } else {
            goNext()
        }
    }

    private func goNext() {
        dialogueIndex = 0
        if stage == .filterSolids {
            filterCleared = false
        }
        if stage == .carbonMaze {
            carbonBrushed = false
        }
        if stage == .sedimentation {
            powderFinished = false
        }
        if stage == .disinfection {
            disinfectionSuccess = nil
            disinfectionMessage = nil
            showDisinfectionIntro = false
        }
        if stage == .ending {
            stage = .title
        } else {
            stage = stage.next()
        }

        // 进入消毒场景时，先展示一次提示对白
        if stage == .disinfection {
            showDisinfectionIntro = true
        }
    }
}

private struct DialogueBar: View {
    let text: String

    var body: some View {
        VStack {
            Spacer()

            Text(text)
                .font(.body)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    Rectangle()
                        .fill(Color.black.opacity(0.55))
                        .ignoresSafeArea(edges: .bottom)
                )
        }
        .animation(nil, value: text)
    }
}

