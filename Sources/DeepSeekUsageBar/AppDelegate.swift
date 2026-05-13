import Cocoa
import SwiftUI
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private let service = DeepSeekService()
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        setupStatusItem()
        setupPopover()
        observeBalance()
        service.startPolling()
    }

    // MARK: - Setup

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        guard let button = statusItem.button else { return }
        button.image = NSImage(systemSymbolName: "chart.bar.fill", accessibilityDescription: "DeepSeek Usage")
        button.imagePosition = .imageLeft
        button.action = #selector(togglePopover)
        button.target = self
    }

    private func setupPopover() {
        popover = NSPopover()
        popover.behavior = .transient
        popover.animates = true
        popover.contentViewController = NSHostingController(
            rootView: MenuBarView(service: service)
        )
    }

    private func observeBalance() {
        service.$balance
            .receive(on: DispatchQueue.main)
            .sink { [weak self] balance in
                self?.updateStatusLabel(balance: balance)
            }
            .store(in: &cancellables)

        service.$isAvailable
            .receive(on: DispatchQueue.main)
            .sink { [weak self] available in
                self?.statusItem.button?.image = NSImage(
                    systemSymbolName: available ? "chart.bar.fill" : "exclamationmark.triangle.fill",
                    accessibilityDescription: "DeepSeek Usage"
                )
            }
            .store(in: &cancellables)
    }

    private func updateStatusLabel(balance: BalanceInfo?) {
        guard let balance else {
            statusItem.button?.title = ""
            return
        }
        let total = balance.totalDouble
        let symbol = balance.currency.uppercased() == "USD" ? "$" : "\(balance.currency) "
        statusItem.button?.title = " \(symbol)\(String(format: "%.2f", total))"
    }

    // MARK: - Toggle

    @objc private func togglePopover(_ sender: NSStatusBarButton) {
        if popover.isShown {
            popover.performClose(sender)
        } else {
            guard let button = statusItem.button else { return }
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
