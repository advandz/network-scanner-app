//
//  SettingsView.swift
//  Network Scanner
//
//  Copyright © 2026 Advandz Technologies, LLC.
//

import SwiftUI

/// App settings, presented as a sheet on the main window (Network Scanner › Settings…, ⌘,). The pane
/// switcher mimics the icon toolbar of a macOS Settings window.
struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var pane: Pane = .scanning

    /// The settings panes, in toolbar order.
    enum Pane: CaseIterable, Identifiable {
        case scanning, vendors, updates
        var id: Self { self }

        var symbol: String {
            switch self {
            case .scanning: "dot.radiowaves.left.and.right"
            case .vendors: "building.2"
            case .updates: "arrow.triangle.2.circlepath"
            }
        }

        var title: LocalizedStringKey {
            switch self {
            // Named after the Scanner tab: "Scanning" is already the in-progress status, translated as such.
            case .scanning: "Scanner"
            case .vendors: "Vendors"
            case .updates: "Updates"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            paneSwitcher
                .padding(.top, 14)
                .padding(.bottom, 8)
            Divider()
            Group {
                switch pane {
                case .scanning: ScanningSettings()
                case .vendors: VendorSettings()
                case .updates: UpdateSettings()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .buttonStyle(.glassProminent)
                    .keyboardShortcut(.defaultAction)
            }
            .padding()
        }
        .frame(width: 520, height: 400)
        .onExitCommand { dismiss() }
    }

    /// A row of icon buttons, each an SF Symbol above a short title; the selected one is highlighted.
    private var paneSwitcher: some View {
        HStack(spacing: 4) {
            ForEach(Pane.allCases) { item in
                Button { pane = item } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 20))
                            .frame(height: 24)
                        Text(item.title).font(.caption)
                    }
                    .frame(minWidth: 72)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 4)
                    .foregroundStyle(pane == item ? Color.accentColor : Color.secondary)
                    .background(pane == item ? Color.primary.opacity(0.08) : .clear,
                                in: RoundedRectangle(cornerRadius: 8))
                    .contentShape(Rectangle())
                }
                // Plain buttons with our own selection highlight and no focus ring, to look like the
                // toolbar of a native Settings window.
                .buttonStyle(.plain)
                .focusEffectDisabled()
                .accessibilityAddTraits(pane == item ? .isSelected : [])
            }
        }
    }
}

// MARK: - Panes

/// Probe timeout and parallelism used by every scan.
private struct ScanningSettings: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                LabeledContent("Probe timeout") {
                    HStack {
                        Slider(value: $model.options.timeoutMilliseconds, in: 200...3000, step: 100)
                        Text("\(Int(model.options.timeoutMilliseconds)) ms")
                            .monospacedDigit()
                            .frame(width: 64, alignment: .trailing)
                    }
                }
                Picker("Parallel probes", selection: $model.options.parallelProbes) {
                    ForEach([64, 128, 256, 512], id: \.self) { Text($0, format: .number).tag($0) }
                }
                Button("Restore Default Options") { model.options = ScanOptions() }
            }
            Section {
                Text("Network Scanner sends ICMP, TCP, UDP and multicast DNS probes only to the addresses you choose. Scan networks you own or are authorized to test.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}

/// The MAC-prefix vendor database: what's loaded, and downloading the latest from the IEEE.
private struct VendorSettings: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Form {
            Section {
                LabeledContent("Prefixes", value: model.vendorStatus.entries.formatted())
                LabeledContent("Source", value: model.vendorStatus.source)
                if let modified = model.vendorStatus.modified {
                    LabeledContent("Updated", value: modified.formatted(date: .abbreviated, time: .omitted))
                }
            }
            Section {
                HStack {
                    Button {
                        model.updateVendorDatabase()
                    } label: {
                        Label("Download Latest from IEEE", systemImage: "arrow.down.circle")
                    }
                    if model.isUpdatingVendors { ProgressView().controlSize(.small) }
                    Spacer()
                    Button("Use Built-in") { model.resetVendorDatabase() }
                }
                // The demo never downloads or deletes anything.
                .disabled(model.isUpdatingVendors || model.isSample)
                if let message = model.vendorUpdateMessage {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }
}

/// Automatic update checks, the running version and when GitHub was last asked.
private struct UpdateSettings: View {
    @Environment(AppModel.self) private var model
    @AppStorage(Updater.Keys.checkAutomatically) private var checksForUpdates = true
    @AppStorage(Updater.Keys.lastCheck) private var lastUpdateCheck = 0.0

    var body: some View {
        Form {
            Section {
                Toggle("Check for updates automatically", isOn: $checksForUpdates)
                LabeledContent {
                    Button("Check Now") { Updater.shared.check(userInitiated: true) }
                } label: {
                    Text(verbatim: "Network Scanner \(AppVersion.current)")
                    Text(lastCheckedDescription)
                }
            }
            // The demo never goes online or saves settings; `swift run` can't update in place.
            .disabled(model.isSample || Bundle.main.bundleIdentifier == nil)
        }
        .formStyle(.grouped)
    }

    private var lastCheckedDescription: String {
        guard lastUpdateCheck > 0 else { return String(localized: "Not checked yet") }
        let date = Date(timeIntervalSince1970: lastUpdateCheck)
        return String(localized: "Last checked \(date.formatted(.relative(presentation: .named)))")
    }
}
