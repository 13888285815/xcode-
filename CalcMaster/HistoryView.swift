import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            headerView
            Divider()
            if calculator.history.isEmpty {
                emptyState
            } else {
                historyList
            }
        }
    }

    private var headerView: some View {
        HStack {
            Text("历史记录")
                .font(.headline)
            Spacer()
            if !calculator.history.isEmpty {
                Button("清除", role: .destructive) {
                    calculator.clearHistory()
                }
                .buttonStyle(.plain)
            }
            Button("完成") { dismiss() }
                .buttonStyle(.plain)
        }
        .padding()
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("暂无历史记录")
                .font(.headline)
                .foregroundStyle(.secondary)
            Spacer()
        }
    }

    private var historyList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(calculator.history.enumerated()), id: \.offset) { index, entry in
                    historyRow(entry: entry, index: index)
                }
            }
            .padding(.top, 8)
        }
    }

    private func historyRow(entry: HistoryEntry, index: Int) -> some View {
        return Button(action: {
            calculator.useHistoryResult(entry.result)
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.expression)
                        .font(.system(.subheadline, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Text("= " + entry.result)
                        .font(.system(size: 20, weight: .medium, design: .rounded))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                }
                Spacer()
                Text(entry.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HistoryView()
        .environmentObject(CalculatorEngine())
}
