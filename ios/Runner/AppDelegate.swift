import UIKit
import Flutter
import Speech
import AVFoundation

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  private let audioEngine = AVAudioEngine()
  private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
  private var recognitionTask: SFSpeechRecognitionTask?
  private var silenceTimer: Timer?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "bachat_app/speech",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard call.method == "listenOnce" else {
          result(FlutterMethodNotImplemented)
          return
        }
        let args = call.arguments as? [String: Any]
        let localeId = (args?["locale"] as? String) ?? "en-US"
        self?.startSingleUtterance(localeId: localeId, result: result)
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func startSingleUtterance(localeId: String, result: @escaping FlutterResult) {
    SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
      DispatchQueue.main.async {
        guard authStatus == .authorized else {
          result(FlutterError(code: "UNAVAILABLE", message: "Speech permission denied", details: nil))
          return
        }
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
          DispatchQueue.main.async {
            guard granted else {
              result(FlutterError(code: "UNAVAILABLE", message: "Mic permission denied", details: nil))
              return
            }
            self?.beginAudioRecognition(localeId: localeId, result: result)
          }
        }
      }
    }
  }

  private func beginAudioRecognition(localeId: String, result: @escaping FlutterResult) {
    stopActiveRecognition()

    guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeId)),
          recognizer.isAvailable else {
      result(FlutterError(code: "UNAVAILABLE", message: "Recognizer unavailable", details: nil))
      return
    }

    var settled = false
    var latestTranscript: String = ""

    func finish(_ value: String?) {
      guard !settled else { return }
      settled = true
      stopActiveRecognition()
      result(value)
    }

    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.record, mode: .measurement, options: .duckOthers)
      try session.setActive(true, options: .notifyOthersOnDeactivation)

      let request = SFSpeechAudioBufferRecognitionRequest()
      request.shouldReportPartialResults = true
      recognitionRequest = request

      let inputNode = audioEngine.inputNode
      let recordingFormat = inputNode.outputFormat(forBus: 0)
      inputNode.removeTap(onBus: 0)
      inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
        request.append(buffer)
      }

      audioEngine.prepare()
      try audioEngine.start()

      recognitionTask = recognizer.recognitionTask(with: request) { [weak self] res, error in
        if let res = res {
          latestTranscript = res.bestTranscription.formattedString
          self?.silenceTimer?.invalidate()
          self?.silenceTimer = Timer.scheduledTimer(withTimeInterval: 1.6, repeats: false) { _ in
            finish(latestTranscript.isEmpty ? nil : latestTranscript)
          }
          if res.isFinal {
            finish(latestTranscript.isEmpty ? nil : latestTranscript)
          }
        } else if error != nil {
          finish(latestTranscript.isEmpty ? nil : latestTranscript)
        }
      }

      DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) {
        finish(latestTranscript.isEmpty ? nil : latestTranscript)
      }
    } catch {
      finish(nil)
    }
  }

  private func stopActiveRecognition() {
    silenceTimer?.invalidate()
    silenceTimer = nil
    if audioEngine.isRunning {
      audioEngine.stop()
      audioEngine.inputNode.removeTap(onBus: 0)
    }
    recognitionRequest?.endAudio()
    recognitionRequest = nil
    recognitionTask?.cancel()
    recognitionTask = nil
  }
}
