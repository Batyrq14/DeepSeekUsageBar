import SwiftUI

struct MenuBarView: View {
    @ObservedObject var service: DeepSeekService
    @State private var showAPIKeyField = false
    @State private var apiKeyInput = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            balanceSection
            Divider()
            footer
        }
        .padding(14)
        .frame(width: 290)
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "chart.bar.fill")
                .foregroundStyle(.blue)
                .font(.system(size: 14, weight: .semibold))
            Text("DeepSeek Usage")
                .font(.system(size: 13, weight: .semibold))
            Spacer()
            if service.isLoading {
                ProgressView().scaleEffect(0.55)
            }
        }
        .padding(.bottom, 10)
    }

    // MARK: - Balance

    @ViewBuilder
    private var balanceSection: some View {
        if let balance = service.balance {
            VStack(alignment: .leading, spacing: 6) {
                balanceRow(
                    icon: "dollarsign.circle.fill",
                    iconColor: .primary,
                    label: "Total Balance",
                    value: balance.totalDouble,
                    currency: balance.currency,
                    bold: true
                )
                balanceRow(
                    icon: "gift.fill",
                    iconColor: .green,
                    label: "Free Credits",
                    value: balance.grantedDouble,
                    currency: balance.currency
                )
                balanceRow(
                    icon: "creditcard.fill",
                    iconColor: .blue,
                    label: "Topped Up",
                    value: balance.toppedUpDouble,
                    currency: balance.currency
                )

                Spacer().frame(height: 4)

                HStack(spacing: 4) {
                    Circle()
                        .fill(service.isAvailable ? Color.green : Color.red)
                        .frame(width: 7, height: 7)
                    Text(service.isAvailable ? "API Available" : "Insufficient Balance")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    if let updated = service.lastUpdated {
                        Text("Updated \(updated, style: .relative) ago")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            .padding(.vertical, 10)
        } else if let error = service.errorMessage {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .font(.caption)
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 10)
        } else {
            Text("Loading…")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.vertical, 10)
        }
    }

    private func balanceRow(
        icon: String,
        iconColor: Color,
        label: String,
        value: Double,
        currency: String,
        bold: Bool = false
    ) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(iconColor)
                .font(.caption)
                .frame(width: 14)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Text(formatted(value, currency: currency))
                .font(.system(.caption, design: .monospaced))
                .fontWeight(bold ? .bold : .regular)
        }
    }

    private func formatted(_ value: Double, currency: String) -> String {
        let symbol = currency.uppercased() == "USD" ? "$" : "\(currency) "
        return String(format: "\(symbol)%.4f", value)
    }

    // MARK: - Footer

    @ViewBuilder
    private var footer: some View {
        if showAPIKeyField {
            VStack(alignment: .leading, spacing: 6) {
                Text("DeepSeek API Key")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
                SecureField("sk-...", text: $apiKeyInput)
                    .textFieldStyle(.roundedBorder)
                    .font(.caption)
                HStack {
                    Button("Cancel") {
                        showAPIKeyField = false
                        apiKeyInput = ""
                    }
                    .buttonStyle(.plain)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    Spacer()
                    Button("Save") {
                        service.saveAPIKey(apiKeyInput)
                        showAPIKeyField = false
                        apiKeyInput = ""
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    .font(.caption)
                    .disabled(apiKeyInput.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(.bottom, 2)
            }
        } else {
            HStack {
                Button(service.hasAPIKey ? "Change Key" : "Set API Key") {
                    showAPIKeyField = true
                }
                .buttonStyle(.plain)
                .font(.caption)

                Spacer()

                Button("Refresh") {
                    service.fetchBalance()
                }
                .buttonStyle(.plain)
                .font(.caption)
                .disabled(service.isLoading || !service.hasAPIKey)

                Divider().frame(height: 12)

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(.red)
            }
            .padding(.top, 8)
        }
    }
}
