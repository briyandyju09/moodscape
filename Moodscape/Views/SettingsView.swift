import SwiftUI
import UIKit
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject private var store: CheckInStore
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var reminders = ReminderManager.shared
    @AppStorage("hasOnboarded") private var hasOnboarded = true

    @State private var exportFile: ExportFile?
    @State private var confirmingDelete = false
    @State private var exportFailed = false

    var body: some View {
        NavigationView {
            Form {
                Section {
                    ForEach(ReminderSlot.allCases) { slot in
                        ReminderRow(slot: slot)
                    }
                    if reminders.authorization == .denied {
                        Button("Notifications are off. Open Settings to turn them on.") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                        .font(Theme.body(.footnote))
                    }
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("Gentle nudges to check in during the day.")
                }
                .listRowBackground(Theme.card)

                Section {
                    Button {
                        if let url = store.exportCSV() {
                            exportFile = ExportFile(url: url)
                        } else {
                            exportFailed = true
                        }
                    } label: {
                        Label("Export check-ins (CSV)", systemImage: "square.and.arrow.up")
                    }
                    .disabled(store.checkIns.isEmpty)

                    Button(role: .destructive) {
                        confirmingDelete = true
                    } label: {
                        Label("Delete all check-ins", systemImage: "trash")
                    }
                    .disabled(store.checkIns.isEmpty)
                } header: {
                    Text("Your data")
                } footer: {
                    Text("\(store.checkIns.count) check-ins, stored only on this iPhone. Nothing is uploaded anywhere.")
                }
                .listRowBackground(Theme.card)

                Section {
                    Button {
                        dismiss()
                        hasOnboarded = false
                    } label: {
                        Label("Replay the intro", systemImage: "sparkles")
                    }
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundColor(Theme.secondaryText)
                    }
                } header: {
                    Text("About")
                }
                .listRowBackground(Theme.card)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .confirmationDialog(
                "Delete all \(store.checkIns.count) check-ins? This can't be undone.",
                isPresented: $confirmingDelete,
                titleVisibility: .visible
            ) {
                Button("Delete everything", role: .destructive) {
                    store.deleteAll()
                }
            }
            .alert("Couldn't create the export file.", isPresented: $exportFailed) {
                Button("OK", role: .cancel) {}
            }
            .sheet(item: $exportFile) { file in
                ShareSheet(items: [file.url])
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { reminders.refreshStatus() }
    }
}

struct ReminderRow: View {
    let slot: ReminderSlot
    @ObservedObject private var manager = ReminderManager.shared

    var body: some View {
        let isOn = Binding<Bool>(
            get: { manager.isOn(slot) },
            set: { manager.setOn($0, for: slot) }
        )
        let time = Binding<Date>(
            get: {
                let minutes = manager.minutes(slot)
                return Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date()) ?? Date()
            },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                manager.setMinutes((parts.hour ?? 0) * 60 + (parts.minute ?? 0), for: slot)
            }
        )

        Toggle(slot.title, isOn: isOn)
            .tint(Quadrant.green.color)
        if isOn.wrappedValue {
            DatePicker("Time", selection: time, displayedComponents: .hourAndMinute)
                .foregroundColor(Theme.secondaryText)
        }
    }
}
