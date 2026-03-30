import SwiftUI

// MARK: - Models

struct ScreeningRule: Identifiable {
    let id = UUID()
    let category: String
    let filter: String
    let target: String
    let isPassing: Bool
}

enum StockRating: String {
    case buy = "The creator of this App would buy this Stock"
    case moderate = "I wouldn't chase this, the ship as sailed, the returns maybe positive but maybe mediocre"
    case avoid = "I wouldn't spend time on this"

    var color: Color {
        switch self {
        case .buy: return .green
        case .moderate: return .orange
        case .avoid: return .red
        }
    }
}

struct StockScreenResult {
    let symbol: String
    let lastUpdated: Date
    let rules: [ScreeningRule]

    var passedCount: Int { rules.filter(\.isPassing).count }

    var rating: StockRating {
        switch passedCount {
        case 12...: return .buy
        case 8...11: return .moderate
        default: return .avoid
        }
    }
}

// MARK: - ViewModel (Mock)

@MainActor
final class StockScreeningViewModel: ObservableObject {
    @Published var ticker: String = "NVDA"
    @Published var isLoading: Bool = false
    @Published var result: StockScreenResult?

    func validateTicker() {
        isLoading = true

        // Mocked data for stage-1 UX preview.
        let mockRules = [
            ScreeningRule(category: "Price", filter: "Price > $10", target: "Pass", isPassing: true),
            ScreeningRule(category: "Volume", filter: "Avg Volume > 500K", target: "Pass", isPassing: true),
            ScreeningRule(category: "Trend", filter: "Price above SMA50", target: "Yes", isPassing: true),
            ScreeningRule(category: "Trend", filter: "Price above SMA150", target: "Yes", isPassing: true),
            ScreeningRule(category: "Trend", filter: "Price above SMA200", target: "Yes", isPassing: true),
            ScreeningRule(category: "Trend", filter: "SMA50 > SMA150", target: "Yes", isPassing: true),
            ScreeningRule(category: "Trend", filter: "SMA150 > SMA200", target: "Yes", isPassing: true),
            ScreeningRule(category: "Strength", filter: "Performance (6M)", target: "Top 20–30%", isPassing: true),
            ScreeningRule(category: "Strength", filter: "Performance (1Y)", target: "Top 20–30%", isPassing: true),
            ScreeningRule(category: "Proximity", filter: "Distance from High", target: "< 20–25%", isPassing: false),
            ScreeningRule(category: "Growth", filter: "EPS growth (YoY)", target: "> 20–25%", isPassing: true),
            ScreeningRule(category: "Growth", filter: "Sales growth", target: "> 15–20%", isPassing: false),
            ScreeningRule(category: "Quality", filter: "ROE", target: "> 15%", isPassing: true),
            ScreeningRule(category: "Quality", filter: "Profit margin", target: "Positive / strong", isPassing: true)
        ]

        Task {
            try? await Task.sleep(for: .milliseconds(700))
            result = StockScreenResult(symbol: ticker.uppercased(), lastUpdated: .now, rules: mockRules)
            isLoading = false
        }
    }
}

// MARK: - View

struct StockScreenerMockupView: View {
    @StateObject private var vm = StockScreeningViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack {
                    TextField("Enter ticker (e.g. AAPL)", text: $vm.ticker)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .padding(12)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    Button("Validate") {
                        vm.validateTicker()
                    }
                    .buttonStyle(.borderedProminent)
                }

                if vm.isLoading {
                    ProgressView("Checking rules...")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if let result = vm.result {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("\(result.symbol) — \(result.passedCount)/14 checks passed")
                            .font(.headline)

                        Text(result.rating.rawValue)
                            .font(.subheadline)
                            .foregroundStyle(result.rating.color)

                        Text("Updated: \(result.lastUpdated.formatted(date: .abbreviated, time: .shortened))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    List(result.rules) { rule in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(rule.filter)
                                    .font(.subheadline)
                                Text(rule.category)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: rule.isPassing ? "checkmark.seal.fill" : "xmark.seal.fill")
                                .foregroundStyle(rule.isPassing ? .green : .red)
                        }
                    }
                    .listStyle(.plain)
                } else {
                    ContentUnavailableView("No analysis yet", systemImage: "chart.line.uptrend.xyaxis", description: Text("Type a ticker and tap Validate"))
                }
            }
            .padding()
            .navigationTitle("Stock Screener")
        }
    }
}

#Preview {
    StockScreenerMockupView()
}
