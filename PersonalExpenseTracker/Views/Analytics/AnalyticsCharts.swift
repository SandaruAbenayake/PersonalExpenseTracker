//
//  AnalyticsCharts.swift
//  PersonalExpenseTracker
//

import SwiftUI
import Charts

// MARK: - Helpers

private func compact(_ value: Double) -> String {
    value.formatted(.number.notation(.compactName))
}

struct EmptyChartMessage: View {

    let text: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.bar.xaxis")
                .font(.title2)
            Text(text)
                .font(.footnote)
        }
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Donut Chart (category split)

struct CategoryDonutChart: View {

    let summaries: [CategorySummary]
    let total: Double
    let title: String

    var body: some View {

        if summaries.isEmpty {

            EmptyChartMessage(text: "No data for this month")

        } else {

            Chart(summaries, id: \.category) { item in
                SectorMark(
                    angle: .value("Amount", item.total),
                    innerRadius: .ratio(0.62),
                    angularInset: 2
                )
                .cornerRadius(6)
                .foregroundStyle(Color(uiColor: item.category.color))
            }
            .chartLegend(.hidden)
            .overlay {
                VStack(spacing: 2) {
                    Text(title)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(total.asMoney)
                        .font(.headline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .frame(maxWidth: 110)
            }
            .padding(8)
        }
    }
}

// MARK: - Line Chart (running total)

struct TrendLineChart: View {

    let points: [TrendPoint]
    let color: Color

    var body: some View {

        if points.isEmpty || points.allSatisfy({ $0.amount == 0 }) {

            EmptyChartMessage(text: "No data for this month")

        } else {

            Chart(points) { point in

                AreaMark(
                    x: .value("Day", point.date, unit: .day),
                    y: .value("Total", point.amount)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [color.opacity(0.35), color.opacity(0.02)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                LineMark(
                    x: .value("Day", point.date, unit: .day),
                    y: .value("Total", point.amount)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(color)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.day())
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            Text(compact(amount))
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Bar Chart (income vs expenses, 6 months)

struct MonthlyBarChart: View {

    let entries: [MonthlyAmount]

    var body: some View {

        if entries.isEmpty || entries.allSatisfy({ $0.amount == 0 }) {

            EmptyChartMessage(text: "No data yet")

        } else {

            Chart(entries) { entry in
                BarMark(
                    x: .value("Month", entry.month, unit: .month),
                    y: .value("Amount", entry.amount)
                )
                .position(by: .value("Type", entry.kind))
                .foregroundStyle(by: .value("Type", entry.kind))
                .cornerRadius(4)
            }
            .chartForegroundStyleScale([
                "Income": Color.green,
                "Expenses": Color.red
            ])
            .chartXAxis {
                AxisMarks(values: .stride(by: .month)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated))
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            Text(compact(amount))
                        }
                    }
                }
            }
            .chartLegend(position: .bottom)
        }
    }
}
