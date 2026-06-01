import AudioToolbox

enum SoundManager {
    static func playSuccess() {
        AudioServicesPlaySystemSound(1057)
    }

    static func playComplete() {
        AudioServicesPlaySystemSound(1104)
    }

    static func playTick() {
        AudioServicesPlaySystemSound(1003)
    }
}
