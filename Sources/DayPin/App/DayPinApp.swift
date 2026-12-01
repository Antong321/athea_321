import AppKit
import SwiftUI

@main
struct DayPinApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    var body: some Scene {
        Window("DayPin · 时光钉", id: "main") {
            EventListView(store: appDelegate.store)
                .frame(minWidth: 520, minHeight: 420)
        }
        .defaultSize(width: 660, height: 520)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let store = EventStore()
    private var item: NSStatusItem!
    private var popover: NSPopover!

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.title = "📌 DayPin"
        item.button?.target = self
        item.button?.action = #selector(togglePopover)
        popover = NSPopover()
        popover.behavior = .transient
        popover.contentSize = NSSize(width: 340, height: 430)
        popover.contentViewController = NSHostingController(rootView: PopoverView(store: store))
    }

    @objc private func togglePopover() {
        guard let button = item.button else { return }
        if popover.isShown { popover.performClose(nil) }
        else { popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY) }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
}

struct EventListView: View {
    @ObservedObject var store: EventStore
    @State private var showingEditor = false
    @State private var editing: DayPinEvent?
    @State private var query = ""

    private var visibleEvents: [DayPinEvent] {
        store.events.filter { query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) }
            .sorted { $0.isPinned && !$1.isPinned }
    }

    var body: some View {
        NavigationSplitView {
            List { Label("全部事件", systemImage: "calendar"); Label("倒数与正数", systemImage: "arrow.left.arrow.right") }
                .navigationTitle("时光钉")
        } detail: {
            VStack(spacing: 0) {
                HStack {
                    TextField("搜索事件", text: $query).textFieldStyle(.roundedBorder)
                    Button { editing = nil; showingEditor = true } label: { Label("新建", systemImage: "plus") }
                        .buttonStyle(.borderedProminent)
                }.padding()
                if visibleEvents.isEmpty {
                    ContentUnavailableView("还没有事件", systemImage: "calendar.badge.plus",
                                           description: Text("把值得期待的日子钉在 Mac 上。"))
                } else {
                    List(visibleEvents) { event in
                        EventRow(event: event)
                            .contentShape(Rectangle())
                            .onTapGesture { editing = event; showingEditor = true }
                            .contextMenu {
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
            .sheet(isPresented: $showingEditor) {
                EventEditor(event: editing) { store.save($0) }
            }
        }
    }
}

struct PopoverView: View {
    @ObservedObject var store: EventStore
    @State private var showingEditor = false
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("DayPin · 时光钉").font(.headline)
                    Text("Pin your important days, beautifully.").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button { showingEditor = true } label: { Image(systemName: "plus.circle.fill").font(.title2) }
                    .buttonStyle(.plain).help("新增事件")
            }.padding()
            Divider()
            if store.events.isEmpty {
                ContentUnavailableView("还没有事件", systemImage: "pin", description: Text("新增一个重要日子开始吧。"))
                    .frame(maxHeight: .infinity)
            } else {
                List(store.events.sorted { $0.isPinned && !$1.isPinned }) { event in EventRow(event: event) }
                    .listStyle(.plain)
            }
            Divider()
            HStack {
                Button("打开主窗口") { NSApp.activate(ignoringOtherApps: true); NSApp.windows.first?.makeKeyAndOrderFront(nil) }
                Spacer()
                Button("退出") { NSApp.terminate(nil) }
            }.padding(.horizontal).padding(.vertical, 10)
        }
        .sheet(isPresented: $showingEditor) { EventEditor(event: nil) { store.save($0) } }
    }
}

struct EventRow: View {
    let event: DayPinEvent
    var body: some View {
        HStack(spacing: 12) {
            Text(event.symbol).font(.title2).frame(width: 34)
            VStack(alignment: .leading, spacing: 4) {
                HStack { Text(event.title).fontWeight(.medium); if event.isPinned { Image(systemName: "pin.fill").font(.caption2).foregroundStyle(.orange) } }
                Text(event.date.formatted(date: .long, time: .omitted)).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(DayPinDateEngine.label(for: event.date)).font(.subheadline.weight(.semibold)).monospacedDigit()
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
                TextField("图标", text: $symbol).frame(width: 70)
                TextField("事件名称", text: $title)
            }
            DatePicker("目标日期", selection: $date, displayedComponents: .date)
            Toggle("在状态栏列表中置顶", isOn: $isPinned)
            Spacer()
            HStack {
                Button("取消") { dismiss() }
                Spacer()
                Button("保存") {
                    let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !cleanTitle.isEmpty else { return }
                    onSave(DayPinEvent(id: event?.id ?? UUID(), title: cleanTitle,
                                       symbol: symbol.isEmpty ? "📌" : String(symbol.prefix(2)),
                                       date: date, isPinned: isPinned, createdAt: event?.createdAt ?? .now))
                    dismiss()
                }.buttonStyle(.borderedProminent).disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }.padding(24).frame(width: 420, height: 270)
    }
}
