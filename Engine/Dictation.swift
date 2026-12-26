import AVFoundation
import Speech

/// Turns speech into text. Uses on-device recognition when the phone supports it for the current language.
final class Dictation: ObservableObject {
    @Published var text = ""
    @Published var listening = false
    @Published var problem: String?

    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    /// Identifies the current recording, so late results from an older one are ignored.
    private var session: UUID?

    func toggle() { listening ? stop() : start() }

    func stop() {
        guard listening else { return }
        listening = false
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        request = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// Stops and discards anything still being recognized, once the text has been used.
    func finish() {
        session = nil
        stop()
        task?.cancel()
        task = nil
    }

    private func start() {
        problem = nil
        SFSpeechRecognizer.requestAuthorization { status in
            guard status == .authorized else { return self.fail("Allow speech recognition in Settings to describe shots by voice.") }
            AVAudioApplication.requestRecordPermission { allowed in
                guard allowed else { return self.fail("Allow the microphone in Settings to describe shots by voice.") }
                DispatchQueue.main.async { self.listen() }
            }
        }
    }

    private func fail(_ message: String) {
        DispatchQueue.main.async { self.stop(); self.problem = message }
    }

    private func listen() {
        guard !listening else { return }
        guard let recognizer = SFSpeechRecognizer() ?? SFSpeechRecognizer(locale: Locale(identifier: "en-US")), recognizer.isAvailable else {
            return fail("Speech recognition isn’t available right now. Type the shot instead.")
        }
        finish()
        text = ""
        let session = UUID()
        self.session = session
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        // Periods show where one shot ends and the next one can start.
        request.addsPunctuation = true
        request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        self.request = request
        do {
            let audio = AVAudioSession.sharedInstance()
            try audio.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audio.setActive(true, options: .notifyOthersOnDeactivation)
            let input = engine.inputNode, format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else { return fail("No microphone was found.") }
            input.removeTap(onBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in request.append(buffer) }
            engine.prepare()
            try engine.start()
            listening = true
        } catch {
            engine.inputNode.removeTap(onBus: 0)
            return fail("The microphone couldn’t start. Type the shot instead.")
        }
        task = recognizer.recognitionTask(with: request) { result, error in
            DispatchQueue.main.async {
                guard self.session == session else { return }
                if let result { self.text = result.bestTranscription.formattedString }
                if error != nil || result?.isFinal == true {
                    if self.listening, self.text.isEmpty { self.problem = "I didn’t catch that. Try again." }
                    self.stop()
                }
            }
        }
    }
}
