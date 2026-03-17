import AppKit

final class SoundPlayer {
    private var volume: Float = 0.7
    private var violationSound: NSSound?

    func setVolume(_ v: Double) {
        volume = Float(v)
        violationSound?.volume = volume
    }

    func playViolation() {
        playBundledViolationSound()
    }

    func playCompletion() {
        // "Glass" is a gentle, positive system sound
        playSystemSound("Glass")
    }

    private func playSystemSound(_ name: String) {
        guard let sound = NSSound(named: NSSound.Name(name)) else {
            NSSound.beep()
            return
        }
        sound.volume = volume
        sound.stop()
        sound.play()
    }

    private func playBundledViolationSound() {
        if violationSound == nil,
           let url = Bundle.main.url(forResource: "violation-ah-ah", withExtension: "mp3") {
            violationSound = NSSound(contentsOf: url, byReference: true)
        }

        guard let violationSound else {
            playSystemSound("Sosumi")
            return
        }

        violationSound.volume = volume
        violationSound.stop()
        violationSound.play()
    }
}
