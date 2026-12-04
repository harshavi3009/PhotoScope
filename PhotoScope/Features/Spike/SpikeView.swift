import SwiftUI

/// Stage 0 test screen. Replaced by the real screens in Stage 1.
struct SpikeView: View {
    @State private var model = SpikeModel()

    var body: some View {
        NavigationStack {
            List {
                Section("Photos access") {
                    LabeledContent("Status", value: model.accessText)
                    if let count = model.itemCount {
                        LabeledContent("Items in library", value: "\(count)")
                    }
                    if model.access == .notDetermined {
                        Button("Allow Photos access") { Task { await model.requestAccess() } }
                    } else if !model.canRead {
                        Text("Access is off. Turn it on in Settings → PhotoScope → Photos.")
                            .foregroundStyle(.secondary)
                    }
                }

                if model.canRead {
                    Section {
                        Button(model.isMeasuring
                               ? "Measuring \(model.progress) of \(SpikeModel.sampleSize)…"
                               : "Measure \(SpikeModel.sampleSize) newest items") {
                            Task { await model.measure() }
                        }
                        .disabled(model.isMeasuring)
                    } footer: {
                        Text("A streams the bytes (documented). B reads the fileSize key (undocumented). Nothing is downloaded from iCloud.")
                    }
                }

                if let saved = model.lastSaved {
                    Section {
                        Text("Measured \(saved.measured) · Not on device \(saved.notOnDevice) · Failed \(saved.failed)")
                        Text("Total (A): \(saved.totalBytesA.formatted(.byteCount(style: .file)))")
                        Button("Clear saved data", role: .destructive) { model.clearSaved() }
                    } header: {
                        Text("Saved from last test")
                    } footer: {
                        Text("This should still be here after you re-sign and reinstall. That proves saved data survives.")
                    }
                }

                if !model.rows.isEmpty {
                    Section("Summary") {
                        LabeledContent("Measured", value: "\(model.count(.measured))")
                        LabeledContent("Not on device", value: "\(model.count(.notOnDevice))")
                        LabeledContent("Failed", value: "\(model.count(.failed))")
                        LabeledContent("A and B agree", value: "\(model.sameSizeCount) of \(model.count(.measured))")
                        LabeledContent("Total time A", value: model.totalSecondsA.formatted(.number.precision(.fractionLength(2))) + " s")
                        LabeledContent("Total time B", value: model.totalSecondsB.formatted(.number.precision(.fractionLength(4))) + " s")
                    }
                    Section("Items (newest first)") {
                        ForEach(model.rows) { SpikeRowView(row: $0) }
                    }
                }
            }
            .navigationTitle("PhotoScope")
            .task { model.refreshCount() }
        }
    }
}

private struct SpikeRowView: View {
    let row: SpikeRow

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("#\(row.id) · \(row.kind) · \(row.resourceCount) file(s)").font(.headline)
            Text("A: \(row.bytesA.formatted(.byteCount(style: .file))) · \(row.statusA.rawValue) · \(row.secondsA.formatted(.number.precision(.fractionLength(2)))) s")
            Text("B: \(row.bytesB.map { $0.formatted(.byteCount(style: .file)) } ?? "no fileSize key")")
            if let error = row.errorA {
                Text("Error: \(error)").foregroundStyle(.red)
            }
        }
        .font(.subheadline)
    }
}

#Preview {
    SpikeView()
}
