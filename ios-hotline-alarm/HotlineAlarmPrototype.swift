import Foundation
import AVFoundation

struct MailMonitorConfig {
    let imapHost: String
    let username: String
    let password: String
    let senderAllowlist: Set<String>
    let subjectRegex: NSRegularExpression
    let pollIntervalSeconds: TimeInterval

    static func demo() throws -> MailMonitorConfig {
        MailMonitorConfig(
            imapHost: "imap.example.com",
            username: "hotline@example.com",
            password: "REPLACE_ME",
            senderAllowlist: ["alert@provider.com", "noreply@provider.com"],
            subjectRegex: try NSRegularExpression(pattern: "^HOTLINE\\s+#\\d+", options: [.caseInsensitive]),
            pollIntervalSeconds: 20
        )
    }
}

struct IncomingMail {
    let id: String
    let sender: String
    let subject: String
}

protocol IMAPClient {
    func fetchUnreadMessages() async throws -> [IncomingMail]
    func markAsSeen(messageID: String) async throws
}

final class AlarmPlayer {
    private var player: AVAudioPlayer?

    func playAlarm() {
        guard let url = Bundle.main.url(forResource: "alarm", withExtension: "mp3") else {
            print("[Alarm] alarm.mp3 nicht im Bundle gefunden")
            return
        }

        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = 2
            player?.play()
        } catch {
            print("[Alarm] Fehler beim Abspielen: \(error)")
        }
    }
}

final class MailMatchEngine {
    private let config: MailMonitorConfig

    init(config: MailMonitorConfig) {
        self.config = config
    }

    func isAlert(_ mail: IncomingMail) -> Bool {
        let normalizedSender = mail.sender.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard config.senderAllowlist.map({ $0.lowercased() }).contains(normalizedSender) else {
            return false
        }

        let range = NSRange(mail.subject.startIndex..<mail.subject.endIndex, in: mail.subject)
        return config.subjectRegex.firstMatch(in: mail.subject, options: [], range: range) != nil
    }
}

final class MailMonitorService {
    private let client: IMAPClient
    private let matcher: MailMatchEngine
    private let alarmPlayer: AlarmPlayer
    private let interval: TimeInterval
    private var isRunning = false

    init(client: IMAPClient, matcher: MailMatchEngine, alarmPlayer: AlarmPlayer, interval: TimeInterval) {
        self.client = client
        self.matcher = matcher
        self.alarmPlayer = alarmPlayer
        self.interval = interval
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true

        Task {
            while isRunning {
                do {
                    let unread = try await client.fetchUnreadMessages()

                    for mail in unread where matcher.isAlert(mail) {
                        alarmPlayer.playAlarm()
                        try await client.markAsSeen(messageID: mail.id)
                    }
                } catch {
                    print("[Monitor] Fehler: \(error)")
                }

                try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
            }
        }
    }

    func stop() {
        isRunning = false
    }
}

// Hinweis: Für echte IMAP-Kommunikation iOS-taugliche Bibliothek einbinden,
// z. B. MailCore2-Bridge oder eigener Backend-Service mit Push.
