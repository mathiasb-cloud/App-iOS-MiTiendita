import SwiftUI

struct PieChart: View {

    let data: [String: Double]

    private let colors: [Color] = [
        .green, .purple, .blue, .orange, .pink, .yellow, .red
    ]

    private var total: Double {
        data.values.reduce(0, +)
    }

    private var slices: [Slice] {
        var startAngle: Double = -90   // empieza arriba
        let ordered = data.sorted { $0.key < $1.key }

        return ordered.enumerated().map { index, element in
            let angle = element.value / total * 360

            let slice = Slice(
                startAngle: .degrees(startAngle),
                endAngle: .degrees(startAngle + angle),
                color: colors[index % colors.count]
            )

            startAngle += angle
            return slice
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(slices) { slice in
                    PieSlice(
                        startAngle: slice.startAngle,
                        endAngle: slice.endAngle
                    )
                    .fill(slice.color)
                }

                // Centro tipo DONUT
                Circle()
                    .fill(Color(.systemBackground))
                    .frame(
                        width: geo.size.width * 0.6,
                        height: geo.size.width * 0.6
                    )

                // Texto central
                VStack {
                    Text("Total")
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text("S/ \(total, specifier: "%.2f")")
                        .font(.headline)
                        .bold()
                }
            }
            .animation(.easeOut(duration: 0.8), value: data)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

// MARK: - Modelo interno
private struct Slice: Identifiable {
    let id = UUID()
    let startAngle: Angle
    let endAngle: Angle
    let color: Color
}
