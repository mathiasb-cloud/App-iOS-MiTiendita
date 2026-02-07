import SwiftUI
import FirebaseAuth
import FirebaseFirestore


struct LoginView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var rememberMe: Bool = false
    @State private var goRegister = false
    

    var body: some View {

        VStack(alignment: .leading, spacing: 25) {

            // ATRÁS
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                    .frame(width: 45, height: 45)
                    .background(Color(.systemGray6))
                    .clipShape(Circle())
            }
            .padding(.top, 10)

            
            Text("Hola, casero\nUn gusto de verte!")
                .font(.system(size: 28, weight: .bold))
                .padding(.top, 10)

            
            HStack(spacing: 20) {
                socialButton("facebook")
                socialButton("google")
                socialButton("apple")
            }

            
            HStack {
                Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.4))
                Text("o entrar con")
                    .foregroundColor(.gray)
                Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.4))
            }
            .padding(.top, 10)

            
            // CORREO
            TextField("Correo", text: $email)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .padding()
                .background(RoundedRectangle(cornerRadius: 30).stroke(Color.gray, lineWidth: 1))

            
            // CONTRASEÑA
            HStack {
                SecureField("Contraseña", text: $password)
                Button {} label: {
                    Image(systemName: "eye.slash")
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 30).stroke(Color.gray, lineWidth: 1))

            
            // RECORDARME
            HStack {
                Button { rememberMe.toggle() } label: {
                    Image(systemName: rememberMe ? "checkmark.square.fill" : "square")
                        .foregroundColor(rememberMe ? .green : .gray)
                }

                Text("Recordarme")
                    .foregroundColor(.gray)

                Spacer()

                Button {} label: {
                    Text("Recuperar contraseña")
                        .foregroundColor(.gray)
                }
            }

            
            // BOTÓN LOGIN
            Button {
                loginUser()
            } label: {
                Text("Iniciar Sesion")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "D9F24D"))
                    .cornerRadius(40)
            }
            .padding(.top, 10)

            
            // IR A REGISTRO
            HStack {
                Text("No tienes cuenta?")
                    .foregroundColor(.gray)

                Button {
                    goRegister = true
                } label: {
                    Text("Registrarse")
                        .foregroundColor(.black)
                        .fontWeight(.bold)
                }
            }
            .padding(.top, 5)

            Spacer()

        }
        .padding(35)
        .fullScreenCover(isPresented: $goRegister) {
            RegisterView()
        }
    }

    
    func socialButton(_ image: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .frame(width: 70, height: 70)

            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
        }
        .shadow(color: .black.opacity(0.06), radius: 4)
    }


    // =====================================================
    // MARK: - LOGIN FIREBASE
    // =====================================================
    func loginUser() {
        
        guard !email.isEmpty, !password.isEmpty else {
            print("Campos vacíos")
            return
        }
        
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            
            if let error = error {
                print(" Error al iniciar sesión:", error.localizedDescription)
                return
            }
            
            print("Login exitoso")
            
            goToMainApp()
        }
    }
}



// =====================================================
// MARK: - IR A LA PANTALLA PRINCIPAL
// =====================================================
func goToMainApp() {
    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
       let window = scene.windows.first {

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let tabBar = storyboard.instantiateViewController(withIdentifier: "MainTabBar")

        UIView.transition(with: window,
                          duration: 0.4,
                          options: .transitionCrossDissolve,
                          animations: {
            window.rootViewController = tabBar
        })
        
        window.makeKeyAndVisible()
    }
}



// =====================================================
// MARK: - HEX COLOR
// =====================================================
extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}



// =====================================================
// MARK: - PREVIEW
// =====================================================
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
