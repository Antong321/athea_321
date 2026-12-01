import Foundation

@MainActor
final class EventStore: ObservableObject {
    @Published private(set) var events: [DayPinEvent] = []
    var onChange: (() -> Void)?
    private let fileURL: URL

    init(fileURL: URL? = nil) {
        let support = FileManager.default.urls(for: .applicationSupportDirectory,
                                                in: .userDomainMask)[0]
            .appendingPathComponent("DayPin", isDirectory: true)
        self.fileURL = fileURL ?? support.appendingPathComponent("events.json")
        load()
    }

    func save(_ event: DayPinEvent) {
        if let index = events.firstIndex(where: { $0.id == event.id }) {
            events[index] = event
        } else {
            guard events.count < 50 else { return }
            events.append(event)
        }
        persist()
        onChange?()
    }

    func delete(_ event: DayPinEvent) {
        events.removeAll { $0.id == event.id }
        persist()
        onChange?()
    }

    func togglePin(_ event: DayPinEvent) {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
        events[index].isPinned.toggle()
        persist()
        onChange?()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([DayPinEvent].self, from: data) else { return }
        events = decoded
    }

    private func persist() {
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(events)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            NSLog("DayPin could not save events: %@", String(describing: error))
        }
    }
}
