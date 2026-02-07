import SwiftUI

struct PieSliceData: Identifiable {
    let id = UUID()
    let category: String
    let value: Double
    let color: Color
    let startAngle: Angle
    let endAngle: Angle
}

