import AppKit
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var model: ConverterModel
    @FocusState private var amountFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            converter
            if !model.quickTargets.isEmpty, model.amount != nil, model.snapshot != nil {
                Divider()
                quickList
            }
            Divider()
            footer
        }
        .padding(14)
        .frame(width: 330)
        .onAppear { amountFocused = true }
    }

    // MARK: Başlık

    private var header: some View {
        HStack {
            Text("Döviz Çevirici")
                .font(.headline)
            Spacer()
            if model.isLoading {
                ProgressView().controlSize(.small)
            } else {
                Button {
                    Task { await model.refresh() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.borderless)
                .help("Kurları yenile (⌘R)")
                .keyboardShortcut("r", modifiers: .command)
            }
        }
    }

    // MARK: Çevirici

    private var converter: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                TextField("Tutar", text: $model.amountText)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .focused($amountFocused)
                currencyPicker(selection: $model.from)
            }

            HStack {
                Rectangle().fill(.quaternary).frame(height: 1)
                Button(action: model.swap) {
                    Image(systemName: "arrow.up.arrow.down")
                }
                .buttonStyle(.borderless)
                .help("Para birimlerini değiştir (⌘S)")
                .keyboardShortcut("s", modifiers: .command)
                Rectangle().fill(.quaternary).frame(height: 1)
            }

            HStack(spacing: 8) {
                resultView
                currencyPicker(selection: $model.to)
            }

            if let rate = model.currentRate {
                Text("1 \(model.from) = \(Currency.formatRate(rate)) \(model.to)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var resultView: some View {
        HStack {
            if let result = model.result {
                Text(Currency.format(result))
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .textSelection(.enabled)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Spacer(minLength: 4)
                Button {
                    model.copyToClipboard(Currency.format(result))
                } label: {
                    Image(systemName: model.justCopied ? "checkmark" : "doc.on.doc")
                }
                .buttonStyle(.borderless)
                .help("Sonucu kopyala (⇧⌘C)")
                .keyboardShortcut("c", modifiers: [.command, .shift])
            } else {
                Text(model.amountText.isEmpty ? "—" : (model.amount == nil ? "Geçersiz tutar" : "Kur yok"))
                    .foregroundStyle(.secondary)
                Spacer()
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, minHeight: 30)
        .background(RoundedRectangle(cornerRadius: 6).fill(.quaternary.opacity(0.5)))
    }

    private func currencyPicker(selection: Binding<String>) -> some View {
        Picker("", selection: selection) {
            Section("Sık kullanılanlar") {
                ForEach(Currency.favorites.filter { model.currencies.contains($0) }, id: \.self) { code in
                    currencyRow(code).tag(code)
                }
            }
            Section("Tümü") {
                ForEach(model.otherCurrencies, id: \.self) { code in
                    currencyRow(code).tag(code)
                }
            }
        }
        .labelsHidden()
        .pickerStyle(.menu)
        .frame(width: 110)
    }

    private func currencyRow(_ code: String) -> Text {
        Text("\(Currency.flag(for: code)) \(code) — \(Currency.name(for: code))")
    }

    // MARK: Hızlı bakış

    private var quickList: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Diğer para birimlerinde")
                .font(.caption)
                .foregroundStyle(.secondary)
            ForEach(model.quickTargets, id: \.self) { code in
                if let amount = model.amount, let value = model.convert(amount, to: code) {
                    Button {
                        model.to = code
                    } label: {
                        HStack {
                            Text(Currency.flag(for: code))
                            Text(code).fontWeight(.medium)
                            Text(Currency.name(for: code))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                            Spacer()
                            Text(Currency.format(value))
                                .monospacedDigit()
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help("\(code) hedef olarak seç")
                }
            }
        }
        .font(.callout)
    }

    // MARK: Alt kısım

    private var footer: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let error = model.errorMessage {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
            if let snapshot = model.snapshot {
                Text("Kur tarihi: \(snapshot.date.formatted(.dateTime.day().month().hour().minute().locale(Currency.locale))) · \(snapshot.source)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Toggle("Kuru menü çubuğunda göster", isOn: $model.showRateInMenuBar)
            Toggle("Oturum açılışında başlat", isOn: Binding(
                get: { model.launchAtLogin },
                set: { model.setLaunchAtLogin($0) }
            ))
            if let error = model.launchAtLoginError {
                Text(error).font(.caption2).foregroundStyle(.red)
            }

            HStack {
                Spacer()
                Button("Çıkış") { NSApp.terminate(nil) }
                    .keyboardShortcut("q", modifiers: .command)
            }
        }
        .toggleStyle(.checkbox)
        .font(.callout)
    }
}
