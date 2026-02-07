import SwiftUI

struct DonutChartView: View {

    let data: [String: Double]

    @State private var selectedSlice: PieSliceData?

    private let colors: [Color] = [
        .green, .blue, .purple, .orange, .pink, .yellow, .red
    ]

    private var total: Double {
        data.values.reduce(0, +)
    }

    private var slices: [PieSliceData] {
        var startAngle = -90.0
        let ordered = data.sorted { $0.key < $1.key }

        return ordered.enumerated().map { index, element in
            let angle = element.value / total * 360
            let slice = PieSliceData(
                category: element.key,
                value: element.value,
                color: colors[index % colors.count],
                startAngle: .degrees(startAngle),
                endAngle: .degrees(startAngle + angle)
            )
            startAngle += angle
            return slice
        }
    }

    var body: some View {
        VStack(spacing: 16) {

            ZStack {
                ForEach(slices) { slice in
                    PieSlice(
                        startAngle: slice.startAngle,
                        endAngle: slice.endAngle
                    )
                    .fill(slice.color)
                }

                Circle()
                    .fill(Color(.systemBackground))
                    .frame(width: 140, height: 140)

                VStack {
                    Text("Total")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("S/ \(total, specifier: "%.2f")")
                        .font(.title2)
                        .bold()
                }
            }
            .frame(height: 260)

            // 🔹 LEYENDA
            VStack(spacing: 8) {
                ForEach(slices) { slice in
                    HStack {
                        Circle()
                            .fill(slice.color)
                            .frame(width: 10, height: 10)

                        Text(slice.category)
                        Spacer()

                        Text(
                            "\(slice.value / total * 100, specifier: "%.1f")%"
                        )
                    }
                }
            }
        }
        .padding()
    }
}
