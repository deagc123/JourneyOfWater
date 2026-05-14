import AVFoundation
import SwiftUI

@MainActor
final class BackgroundMusicPlayer {
    static let shared = BackgroundMusicPlayer()

    private var player: AVAudioPlayer?
    private var effectPlayer: AVAudioPlayer?

    private init() {}

    func start() {
        guard player == nil else {
            if player?.isPlaying == false {
                player?.play()
            }
            return
        }

        // 配置音频会话，确保在静音开关下也能播放
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true, options: [])

        // 在 SwiftPM 的 executableTarget 中，资源打在模块 Bundle 里
        guard let url = Bundle.module.url(forResource: "bgm", withExtension: "mp3") else {
            return
        }

        do {
            let audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer.numberOfLoops = -1
            audioPlayer.volume = 0.6
            audioPlayer.prepareToPlay()
            audioPlayer.play()
            player = audioPlayer
        } catch {
            // 如果播放失败，则忽略，不影响主流程
        }
    }

    func stop() {
        player?.stop()
        player = nil
    }

    func playEffect() {
        // 简单的短音效播放，不打断背景音乐
        guard let url = Bundle.module.url(forResource: "sound", withExtension: "wav") else {
            return
        }

        do {
            let audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer.numberOfLoops = 0
            audioPlayer.volume = 1.0
            audioPlayer.prepareToPlay()
            audioPlayer.play()
            effectPlayer = audioPlayer
        } catch {
            // 播放失败忽略
        }
    }
}

