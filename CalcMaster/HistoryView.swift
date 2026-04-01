import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Group {
                if calculator.history.isEmpty {
                    emptyState
                } else {
                    historyList
                }
            }
            .navigationTitle("历史记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
                ToolbarItem(placement: .destructiveAction) {
                    if !calculator.history.isEmpty {
                        Button("清除", role: .destructive) {
                            calculator.clearHistory()
                        }
                    }
                }
            }
        }
        .frame(minWidth: 350, minHeight: 400)
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("暂无历史记录")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("开始计算后，历史记录会显示在这里")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
        }
        .padding()
    }
    
    private var historyList: some View {
        ScrollView {
            LazyVStack(spacing: 1) {
                ForEach(calculator.history) { entry in
                    Button(action: {
                        calculator.useHistoryResult(entry.result)
                    }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.expression)
                                    .font(.system(.subheadline, design: .monospaced))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                Text("= \(entry.result)")
                                    .font(.system(.title3, design: .rounded, weight: .medium))
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            VStack {
                                Text(entry.timestamp, style: .time)
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                                Image(systemName: "chevron.left")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                                    .padding(.top, 2)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    
                    if entry.id != calculator.history.last?.id {
                        Divider()
                            .padding(.leading, 16)
                    }
                }
            }
            .padding(.top, 8)
        }
    }
}

#Preview {
    HistoryView()
        .environmentObject(CalculatorEngine())
}
