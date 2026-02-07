import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct RegisterView: View {
    
    @Environment(\.dismiss) var dismiss
    
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    @State private var goLogin = false
    
    @State private var showSuccessAlert = false
    @State private var successMessage = ""

    var body: some View {
        ZStack {
            
            Color(.systemGray6)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 25) {
                    
                    // BACK
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.black)
                            .font(.system(size: 18, weight: .medium))
                            .frame(width: 45, height: 45)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.07), radius: 5)
                    }
                    .padding(.top, 10)
                    
                    // TITLE
                    Text("Empezemos!\nRegistro en segundos")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.top, 5)
                    
                    // SOCIAL
                    HStack(spacing: 20) {
                        RoundedSocialIcon(image: "facebook")
                        RoundedSocialIcon(image: "google")
                        RoundedSocialIcon(image: "apple")
                    }
                    .padding(.top, 5)
                    
                    // DIVIDER
                    HStack {
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(.gray.opacity(0.3))
                        
                        Text("o registrate con")
                            .foregroundColor(.gray)
                            .font(.system(size: 14))
                        
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(.gray.opacity(0.3))
                    }
                    
                    // INPUTS
                    VStack(spacing: 18) {
                        RoundedInput(title: "Usuario", text: $username)
                        RoundedInput(title: "Correo", text: $email)
                        RoundedSecureInput(title: "Contraseña", text: $password)
                        RoundedSecureInput(title: "Confirmar contraseña", text: $confirmPassword)
                    }
                    .padding(.top, 5)
                    
                    // REGISTER
                    Button {
                        registerUser()
                    } label: {
                        Text("Register")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(Color(#colorLiteral(red: 0.78, green: 0.94, blue: 0.32, alpha: 1)))
                            .cornerRadius(30)
                            .shadow(color: .black.opacity(0.07), radius: 5)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    // LOGIN
                    HStack(spacing: 5) {
                        Text("Ya tienes cuenta?")
                            .foregroundColor(.gray)
                        
                        Button {
                            goLogin = true
                        } label: {
                            Text("Iniciar Sesión")
                                .foregroundColor(.black)
                                .fontWeight(.semibold)
                        }
                    }
                    .padding(.bottom, 10)
                }
                .padding(.horizontal, 35)
            }
        }
        // 👉 ALERTA CORRECTAMENTE COLOCADA
        .alert("¡Cuenta creada!", isPresented: $showSuccessAlert) {
            Button("Continuar") {
                goToMainApp()
            }
        } message: {
            Text(successMessage)
        }
        // 👉 LOGIN
        .fullScreenCover(isPresented: $goLogin) {
            LoginView()
        }
    }
    
    // ======================================================
    // MARK: - REGISTER USER
    // ======================================================
    func registerUser() {

        guard !username.isEmpty,
              !email.isEmpty,
              !password.isEmpty,
              password == confirmPassword else {
            print("Campos vacíos o contraseñas no coinciden")
            return
        }

        Auth.auth().createUser(withEmail: email, password: password) { result, error in

            if let error = error {
                print("❌ Error al registrar: \(error.localizedDescription)")
                return
            }

            guard let uid = result?.user.uid else { return }

            let userData: [String: Any] = [
                "uid": uid,
                "username": username,
                "email": email,
                "createdAt": Timestamp()
            ]

            Firestore.firestore()
                .collection("users")
                .document(uid)
                .setData(userData) { error in

                    if let error = error {
                        print("❌ Error guardando Firestore: \(error.localizedDescription)")
                        return
                    }

                    DispatchQueue.main.async {
                        successMessage = "Registro exitoso\nBienvenido, \(username)"
                        showSuccessAlert = true
                    }
                }
        }
    }

    // ======================================================
    // MARK: - IR A MAIN
    // ======================================================
    func goToMainApp() {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = scene.windows.first {

            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let tabBar = storyboard.instantiateViewController(withIdentifier: "MainTabBar")

            window.rootViewController = tabBar
            window.makeKeyAndVisible()
        }
    }
}

// ======================================================
// MARK: - COMPONENTES
// ======================================================

struct RoundedSocialIcon: View {
    var image: String
    
    var body: some View {
        RoundedRectangle(cornerRadius: 18)
            .fill(Color.white)
            .frame(width: 70, height: 70)
            .overlay(
                Image(image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32, height: 32)
            )
            .shadow(color: .black.opacity(0.06), radius: 5)
    }
}

struct RoundedInput: View {
    var title: String
    @Binding var text: String
    
    var body: some View {
        TextField(title, text: $text)
            .padding()
            .background(Color.white)
            .cornerRadius(30)
            .shadow(color: .black.opacity(0.05), radius: 3)
            .frame(height: 55)
    }
}

struct RoundedSecureInput: View {
    var title: String
    @Binding var text: String
    
    @State private var isSecure = true
    
    var body: some View {
        HStack {
            if isSecure {
                SecureField(title, text: $text)
            } else {
                TextField(title, text: $text)
            }
            
            Button {
                isSecure.toggle()
            } label: {
                Image(systemName: isSecure ? "eye.slash" : "eye")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(30)
        .shadow(color: .black.opacity(0.05), radius: 3)
        .frame(height: 55)
    }
}

// ======================================================
// MARK: - PREVIEW
// ======================================================

struct RegisterView_Previews: PreviewProvider {
    static var previews: some View {
        RegisterView()
    }
}
