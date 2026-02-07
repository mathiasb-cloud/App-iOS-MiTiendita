import SwiftUI

struct WelcomeView: View {

    @State private var offsetX: CGFloat = 0
    @State private var goNext = false

    var body: some View {
        ZStack {

            // FONDO GENERAL
            Color(red: 0.60, green: 0.60, blue: 0.55)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // 🔥 CONTENEDOR DE LA IMAGEN + FADE
                ZStack(alignment: .bottom) {

                    // IMAGEN
                    Image("tienda2")
                        .resizable()
                        .scaledToFill()
                        .frame(height: UIScreen.main.bounds.height * 1.3)
                        

                    // FADE ELEGANTE (EN LA PARTE INFERIOR)
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 28/255, green: 35/255, blue: 0/255).opacity(0.00),
                            Color(red: 28/255, green: 35/255, blue: 0/255).opacity(0.10),
                            Color(red: 28/255, green: 35/255, blue: 0/255).opacity(1),
                            Color(red: 28/255, green: 35/255, blue: 0/255).opacity(1.90),
                            Color(red: 28/255, green: 35/255, blue: 0/255).opacity(3.00)
                        ])


,
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 550)
                }
                .frame(height: UIScreen.main.bounds.height * 0.63)


                
                VStack(spacing: 6) {

                    Text("Revoluciona tu Venta")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)

                    (
                        Text("Tienda ")
                            .foregroundColor(.white) +
                        Text("Inteligente").foregroundColor(Color(hex: "D9F24D")) +
                        Text("\na un Solo Escaneo.")
                            .foregroundColor(.white)
                    )
                    .font(.system(size: 34, weight: .bold))
                    .multilineTextAlignment(.center)
                }

                .padding(.top, -80 )
                

                Spacer(minLength:50)


                
                ZStack(alignment: .leading) {

                    
                    RoundedRectangle(cornerRadius: 40)
                        .fill(Color(red: 215/255, green: 254/255, blue: 85/255))   

                        .frame(width: 260, height: 80)

                    
                    Circle()
                        .fill(Color(red: 28/255, green: 35/255, blue: 0/255).opacity(3.00))
                        .frame(width: 75, height: 75)
                        .overlay(
                            Image("carrito-logo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 75, height: 75)
                        )
                        .offset(x: offsetX + 5)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    if value.translation.width > 0 && value.translation.width < 130 {
                                        offsetX = value.translation.width
                                    }
                                }
                                .onEnded { value in
                                    if value.translation.width > 110 {
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                            offsetX = 130
                                            goNext = true
                                        }
                                    } else {
                                        withAnimation(.spring(response: 0.4)) {
                                            offsetX = 0
                                        }
                                    }
                                }
                        )


                    
                    Text("Comenzar")
                        .foregroundColor(.black.opacity(0.8))
                        .font(.system(size: 19, weight: .bold))
                        .frame(width: 260, height: 80)
                        .offset(x: 14 + 6)

                    
                }
                .padding(.bottom, 20)
                

                
            }

            
            .fullScreenCover(isPresented: $goNext) {
                        LoginView()
                    }
            
        }
    }
}

struct WelcomeView_Previews: PreviewProvider {
    static var previews: some View {
        WelcomeView()
    }
}
