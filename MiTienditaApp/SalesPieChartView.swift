import SwiftUI

struct SalesPieChartView: View {

    @ObservedObject var viewModel: SalesStatsViewModel

    var body: some View {
        if viewModel.salesByCategory.isEmpty {
            Text("Sin ventas")
                .foregroundColor(.gray)
                .padding()
        } else {
            DonutChartView(data: viewModel.salesByCategory)
        }
    }
}


