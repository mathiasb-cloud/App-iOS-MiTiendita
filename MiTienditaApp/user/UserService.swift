import FirebaseAuth
import FirebaseFirestore

class UserService {

    static let shared = UserService()
    private init() {}

    // Obtiene el username del usuario logueado
    func getCurrentUserName(completion: @escaping (String) -> Void) {

        guard let uid = Auth.auth().currentUser?.uid else {
            completion("Usuario")
            return
        }

        Firestore.firestore()
            .collection("users")
            .document(uid)
            .getDocument { snapshot, error in

                if let error = error {
                    print("Error Firestore:", error.localizedDescription)
                    completion("Usuario")
                    return
                }

                if let data = snapshot?.data(),
                   let name = data["username"] as? String,
                   !name.trimmingCharacters(in: .whitespaces).isEmpty {
                    completion(name)
                } else {
                    completion("Usuario")
                }
            }
    }
}
