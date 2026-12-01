import AppKit
import SwiftUI

@main
enum DayPinMain {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        // NSApplication does not retain its delegate.
        withExtendedLifetime(delegate) { app.run() }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let store = EventStore()
    private let editor = EventEditorPresentation()
    private var item: NSStatusItem!
    private var popover: NSPopover!
    private var mainWindow: NSWindow!
    private var dateFormat = CountdownFormat.saved
    private var statusDateText = ""

    func applicationDidFinishLaunching(_ notification: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.autosaveName = "DayPinCountdown"
        item.isVisible = true
        item.button?.image = NSImage(systemSymbolName: "pin.fill", accessibilityDescription: "DayPin")
        item.button?.imagePosition = .imageLeading
        item.button?.toolTip = "DayPin · 点击查看重要日子"
        item.button?.target = self
        item.button?.action = #selector(statusButtonClicked)
        popover = NSPopover()
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: PopoverView(store: store, edit: { [weak self] event in
            guard let self else { return }
            self.popover.performClose(nil)
            self.showMainWindow()
            self.editor.request = .init(event: event)
        }, openMainWindow: { [weak self] in
            self?.popover.performClose(nil)
            self?.showMainWindow()
        }))
        mainWindow = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 660, height: 520),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered, defer: false
        )
        mainWindow.title = "DayPin"
        mainWindow.isReleasedWhenClosed = false
        mainWindow.center()
        mainWindow.contentView = NSHostingView(rootView: EventListView(store: store, editor: editor))
        mainWindow.minSize = NSSize(width: 520, height: 420)
        mainWindow.makeKeyAndOrderFront(nil)
        store.onChange = { [weak self] in
            self?.refreshStatusTitle()
            self?.resizePopover()
        }
        resizePopover()
        refreshStatusTitle()
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func statusButtonClicked(_ button: NSStatusBarButton) {
        if let event = NSApp.currentEvent, event.type == .leftMouseUp,
           event.window === button.window, !statusDateText.isEmpty,
           let cell = button.cell as? NSButtonCell,
           dateHitArea(for: button, cell: cell).contains(button.convert(event.locationInWindow, from: nil)) {
            dateFormat = dateFormat.next
            UserDefaults.standard.set(dateFormat.rawValue, forKey: CountdownFormat.preferenceKey)
            refreshStatusTitle()
            return
        }
        if popover.isShown { popover.performClose(nil) }
        else {
            resizePopover()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }

    private func resizePopover() {
        let events = store.events
        let font = NSFont.systemFont(ofSize: NSFont.systemFontSize)
        let longestName = events.map {
            ($0.title as NSString).size(withAttributes: [.font: font]).width
        }.max() ?? 0
        // Allow for the icon, countdown, edit button and list padding.
        let width = min(340, max(260, ceil(longestName) + 170))
        let visibleRows = min(events.count, 6)
        let height = events.isEmpty ? 200 : 105 + visibleRows * 49
        popover.contentSize = NSSize(width: width, height: CGFloat(height))
    }

    private func dateHitArea(for button: NSStatusBarButton, cell: NSButtonCell) -> NSRect {
        let titleBounds = cell.titleRect(forBounds: button.bounds)
        let font = button.font ?? NSFont.menuBarFont(ofSize: 0)
        let width = min(titleBounds.width, ceil((statusDateText as NSString).size(withAttributes: [.font: font]).width))
        return NSRect(x: titleBounds.maxX - width, y: titleBounds.minY,
                      width: width, height: titleBounds.height)
    }

    private func refreshStatusTitle() {
        guard let button = item?.button else { return }
        guard let event = store.events.first(where: \.isPinned) ?? store.events.first else {
            button.image = NSImage(systemSymbolName: "pin.fill", accessibilityDescription: "DayPin")
            statusDateText = ""
            button.title = ""
            button.setAccessibilityLabel("DayPin")
            button.toolTip = "DayPin"
            return
        }
        let days = DayPinDateEngine.dayDistance(to: event.date)
        if dateFormat == .days {
            statusDateText = days > 0 ? "还剩 \(days) 天" : DayPinDateEngine.label(for: event.date)
        } else {
            statusDateText = dateFormat.text(for: event.date)
        }
        let name = event.title.count > 8 ? String(event.title.prefix(8)) + "…" : event.title
        button.image = nil
        button.title = "\(event.symbol) \(name) · \(statusDateText)"
        button.toolTip = "\(event.title) · \(event.date.formatted(date: .long, time: .omitted)) · 点击数字切换格式"
        button.setAccessibilityLabel(button.toolTip)
    }

    func showMainWindow() {
        NSApp.activate(ignoringOtherApps: true)
        mainWindow.makeKeyAndOrderFront(nil)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
}

@MainActor
final class EventEditorPresentation: ObservableObject {
    struct Request: Identifiable {
        let id = UUID()
        let event: DayPinEvent?
    }

    @Published var request: Request?
}

struct EventListView: View {
    @ObservedObject var store: EventStore
    @ObservedObject var editor: EventEditorPresentation
    @State private var query = ""

    private var visibleEvents: [DayPinEvent] {
        store.events.filter { query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) }
            .sorted { $0.isPinned && !$1.isPinned }
    }

    var body: some View {
        NavigationSplitView {
            List { Label("全部事件", systemImage: "calendar"); Label("倒数与正数", systemImage: "arrow.left.arrow.right") }
                .navigationTitle("DayPin")
        } detail: {
            VStack(spacing: 0) {
                HStack {
                    TextField("搜索事件", text: $query).textFieldStyle(.roundedBorder)
                    Button { editor.request = .init(event: nil) } label: { Label("新建", systemImage: "plus") }
                        .buttonStyle(.borderedProminent)
                }.padding()
                if visibleEvents.isEmpty {
                    ContentUnavailableView("还没有事件", systemImage: "calendar.badge.plus",
                                           description: Text("把值得期待的日子钉在 Mac 上。"))
                } else {
                    List(visibleEvents) { event in
                        EditableEventRow(event: event) { editor.request = .init(event: event) }
                            .contextMenu {
                                Button("编辑") { editor.request = .init(event: event) }
                                Button(event.isPinned ? "取消置顶" : "置顶") { store.togglePin(event) }
                                Button("删除", role: .destructive) { store.delete(event) }
                            }
                    }.listStyle(.inset)
                }
                Spacer(minLength: 0)
                HStack {
                    Text("把每一个值得期待的日子，钉在你的 Mac 上。")
                        .font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Button("退出 DayPin") { NSApp.terminate(nil) }
                        .buttonStyle(.plain).font(.caption)
                }.padding()
            }
            .navigationTitle("事件")
            .sheet(item: $editor.request) { request in
                EventEditor(event: request.event) { store.save($0) }
            }
        }
    }
}

struct PopoverView: View {
    @ObservedObject var store: EventStore
    let edit: (DayPinEvent?) -> Void
    let openMainWindow: () -> Void
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("DayPin").font(.headline)
                }
                Spacer()
                Button { edit(nil) } label: { Image(systemName: "plus.circle.fill").font(.title2) }
                    .buttonStyle(.plain).help("新增事件")
            }.padding()
            Divider()
            if store.events.isEmpty {
                ContentUnavailableView("还没有事件", systemImage: "pin", description: Text("新增一个重要日子开始吧。"))
                    .frame(maxHeight: .infinity)
            } else {
                List(store.events.sorted { $0.isPinned && !$1.isPinned }) { event in
                    EditableEventRow(event: event) { edit(event) }
                }
                    .listStyle(.plain)
            }
            Divider()
            HStack {
                Button("打开主窗口", action: openMainWindow)
                Spacer()
                Button("退出") { NSApp.terminate(nil) }
            }.padding(.horizontal).padding(.vertical, 10)
        }
    }
}

private struct EditableEventRow: View {
    let event: DayPinEvent
    let edit: () -> Void

    var body: some View {
        HStack {
            EventRow(event: event)
                .contentShape(Rectangle())
                .onTapGesture(perform: edit)
            Button(action: edit) {
                Image(systemName: "pencil")
            }
            .buttonStyle(.borderless)
            .help("编辑事件")
            .accessibilityLabel("编辑事件")
        }
    }
}

struct EventRow: View {
    let event: DayPinEvent
    var body: some View {
        HStack(spacing: 12) {
            Text(event.symbol).font(.title2).frame(width: 34)
            VStack(alignment: .leading, spacing: 4) {
                HStack { Text(event.title).fontWeight(.medium).lineLimit(1); if event.isPinned { Image(systemName: "pin.fill").font(.caption2).foregroundStyle(.orange) } }
                Text(event.date.formatted(date: .long, time: .omitted)).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(DayPinDateEngine.label(for: event.date)).font(.subheadline.weight(.semibold)).monospacedDigit().fixedSize()
        }.padding(.vertical, 5)
    }
}

struct EventEditor: View {
    @Environment(\.dismiss) private var dismiss
    let event: DayPinEvent?
    let onSave: (DayPinEvent) -> Void
    @State private var title: String
    @State private var symbol: String
    @State private var date: Date
    @State private var isPinned: Bool

    init(event: DayPinEvent?, onSave: @escaping (DayPinEvent) -> Void) {
        self.event = event
        self.onSave = onSave
        _title = State(initialValue: event?.title ?? "")
        _symbol = State(initialValue: event?.symbol ?? "📌")
        _date = State(initialValue: event?.date ?? Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now)
        _isPinned = State(initialValue: event?.isPinned ?? false)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(event == nil ? "新建事件" : "编辑事件").font(.title2.bold())
            HStack {
                TextField("图标", text: $symbol)
                    .frame(width: 65)
                    .accessibilityLabel("事件图标")
                Menu {
                    ForEach(["📌", "✈️", "🎂", "🎓", "❤️", "🎉", "📅", "⭐"], id: \.self) { icon in
                        Button(icon) { symbol = icon }
                    }
                } label: {
                    Image(systemName: "face.smiling")
                }
                .fixedSize()
                .accessibilityLabel("选择图标")
                TextField("事件名称", text: $title)
            }
            EventDateFields(date: $date)
            Toggle("在状态栏列表中置顶", isOn: $isPinned)
            Spacer()
            HStack {
                Button("取消") { dismiss() }
                Spacer()
                Button("保存") {
                    let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !cleanTitle.isEmpty else { return }
                    let cleanSymbol = symbol.trimmingCharacters(in: .whitespacesAndNewlines)
                    onSave(DayPinEvent(id: event?.id ?? UUID(), title: cleanTitle,
                                       symbol: cleanSymbol.isEmpty ? "📌" : String(cleanSymbol.prefix(2)),
                                       date: date, isPinned: isPinned, createdAt: event?.createdAt ?? .now))
                    dismiss()
                }.buttonStyle(.borderedProminent).disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }.padding(24).frame(width: 420, height: 270)
    }
}

private struct EventDateFields: View {
    @Binding var date: Date

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .autoupdatingCurrent
        return calendar
    }

    private var year: Int { calendar.component(.year, from: date) }
    private var month: Int { calendar.component(.month, from: date) }
    private var day: Int { calendar.component(.day, from: date) }

    var body: some View {
        HStack {
            Text("目标日期")
            field("年", values: min(1900, year)...max(2100, year), selection: Binding(
                get: { year }, set: { update(year: $0, month: month, day: day) }
            ))
            field("月", values: 1...12, selection: Binding(
                get: { month }, set: { update(year: year, month: $0, day: day) }
            ))
            field("日", values: 1...(calendar.range(of: .day, in: .month, for: date)?.count ?? 31),
                  selection: Binding(
                    get: { day }, set: { update(year: year, month: month, day: $0) }
                  ))
        }
    }

    private func field(_ unit: String, values: ClosedRange<Int>, selection: Binding<Int>) -> some View {
        Picker(unit, selection: selection) {
            ForEach(values, id: \.self) { value in
                Text("\(value) \(unit)").tag(value)
            }
        }
        .pickerStyle(.menu)
        .labelsHidden()
        .accessibilityLabel(unit)
    }

    private func update(year: Int, month: Int, day: Int) {
        var parts = DateComponents(year: year, month: month, day: 1, hour: 12)
        guard let first = calendar.date(from: parts),
              let days = calendar.range(of: .day, in: .month, for: first) else { return }
        parts.day = min(day, days.count)
        if let updated = calendar.date(from: parts) {
            date = updated
        }
    }
}
