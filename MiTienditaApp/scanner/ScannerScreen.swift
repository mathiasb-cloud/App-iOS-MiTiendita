import SwiftUI

struct ScannerScreen: View {

    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm = ScannerView()

    @State private var showClearAlert = false
    @State private var showConfirmAlert = false
    @State private var showSuccessAlert = false

    var body: some View {
        ZStack {
            CameraPreviewView(layer: vm.cameraPreview())
                .ignoresSafeArea()

            topBar
            cartPanel
            bottomButtons
        }
        .onAppear {
            vm.setupCamera()
            vm.startSession()
        }
        .onDisappear {
            vm.stopSession()
        }
        .alert("¿Borrar carrito?", isPresented: $showClearAlert) {
            Button("Cancelar", role: .cancel) {}
            Button("Borrar", role: .destructive) { vm.clearCart() }
        }
        .alert("¿Confirmar venta?", isPresented: $showConfirmAlert) {
            Button("Cancelar", role: .cancel) {}
            Button("Confirmar") {
                vm.confirmSale {
                    showSuccessAlert = true
                }
            }
        }
        .alert("✅ Venta realizada", isPresented: $showSuccessAlert) {
            Button("OK") { dismiss() }
        } message: {
            Text("La venta se registró correctamente")
        }
    }

    private var topBar: some View {
        VStack {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .bold))
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
                Spacer()
            }
            .padding()
            Spacer()
        }
    }

    private var cartPanel: some View {
        VStack {
            Spacer()
            VStack(alignment: .leading, spacing: 8) {
                Text("Carrito")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .center)

                if vm.cart.isEmpty {
                    Text("Escanea productos…")
                        .foregroundColor(.gray)
                } else {
                    VStack(spacing: 8) {

                        ForEach(vm.cart) { item in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(item.product.name)
                                    Text("x\(item.quantity)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                Spacer()
                                Text(String(format: "S/ %.2f", item.product.price * Double(item.quantity)))
                                    .bold()
                            }
                        }


                        Divider()

                        HStack {
                            Text("Total:")
                                .font(.system(size: 15, weight: .bold))

                            Spacer()

                            Text(String(format: "S/ %.2f", vm.totalAmount()))
                                .font(.system(size: 16, weight: .bold))
                        }
                    }
                }

            }
            .padding()
            .frame(maxWidth: 260)
            .background(.ultraThinMaterial)
            .cornerRadius(22)
            .shadow(radius: 6)
            .padding(.bottom, 25)
        }
    }

    private var bottomButtons: some View {
        VStack {
            Spacer()
            HStack {
                Button {
                    if !vm.cart.isEmpty { showClearAlert = true }
                } label: { floatingButton(icon: "xmark") }
                .padding(.leading, 20)

                Spacer()

                Button {
                    if !vm.cart.isEmpty { showConfirmAlert = true }
                } label: { floatingButton(icon: "checkmark") }
                .padding(.trailing, 20)
            }
            .padding(.bottom, 20)
        }
    }

    private func floatingButton(icon: String) -> some View {
        Image(systemName: icon)
            .font(.system(size: 22, weight: .bold))
            .padding(18)
            .background(.ultraThinMaterial)
            .clipShape(Circle())
            .shadow(radius: 5)
    }
}
