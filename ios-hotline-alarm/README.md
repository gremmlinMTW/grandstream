# Hotline Alarm iOS – MVP Konzept

Diese Beispiel-Implementierung zeigt den Kern für eine iOS-App, die:

1. ein Postfach per IMAP überwacht,
2. nur E-Mails von einem bestimmten Absender akzeptiert,
3. den Betreff per Regex prüft,
4. bei Treffer einen Alarmton abspielt.

## Wichtiger iOS-Hinweis

iOS erlaubt **kein dauerhaftes, ununterbrochenes IMAP-Polling im Hintergrund** wie auf einem Server.
Für eine zuverlässige Hotline-Alarmierung gibt es zwei praktikable Wege:

- **Empfohlen (produktionstauglich):** Ein kleiner Serverdienst überwacht das Postfach (IMAP IDLE/Polling) und schickt bei Treffer eine Push-Nachricht (APNs) an die App. Die App spielt dann den Alarmton ab.
- **Nur im Vordergrund brauchbar:** Direktes IMAP-Polling in der App, solange die App aktiv geöffnet ist.

Die Datei `HotlineAlarmPrototype.swift` enthält den Vordergrund-Prototypen.

## Konfiguration

In `MailMonitorConfig` setzen:

- `imapHost` (z. B. `imap.example.com`)
- `username`
- `password`
- `senderAllowlist` (erlaubte Absender)
- `subjectRegex` (z. B. `^HOTLINE\s+#\d+`)

## Nächste Schritte für echte App

- SwiftUI App-Projekt in Xcode erstellen.
- Credentials sicher in Keychain speichern.
- Lokale Notification + kritischer Alarm (falls Berechtigung vorhanden) integrieren.
- Für 24/7 Betrieb auf serverseitiges Monitoring + APNs umstellen.
