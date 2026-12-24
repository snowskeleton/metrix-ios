import SwiftUI

struct SignInView: View {
    @Environment(AccountStore.self) private var account
    @AppStorage("lastServer") private var lastServer = ""
    @State private var server: String
    @State private var email: String
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isSigningIn = false
    @FocusState private var focus: SignInField?

    init(expired: Credentials?) {
        _server = State(initialValue: expired?.server.absoluteString ?? "")
        _email = State(initialValue: expired?.email ?? "")
        _errorMessage = State(initialValue: expired == nil ? nil : "Your session on the server has ended. Please sign in again.")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Server", text: $server, prompt: Text("metrics.example.com"))
                        .textContentType(.URL)
                        .keyboardType(.URL)
                        .focused($focus, equals: .server)
                        .submitLabel(.next)
                        .accessibilityIdentifier("server")
                } header: {
                    Text("Server")
                }
                Section {
                    TextField("Email", text: $email)
                        .textContentType(.username)
                        .keyboardType(.emailAddress)
                        .focused($focus, equals: .email)
                        .submitLabel(.next)
                        .accessibilityIdentifier("email")
                    SecureField("Password", text: $password)
                        .textContentType(.password)
                        .focused($focus, equals: .password)
                        .submitLabel(.go)
                        .accessibilityIdentifier("password")
                } header: {
                    Text("Account")
                } footer: {
                    Text("You only do this once. Your password isn't kept: the app stores a session token in the Keychain and renews it as you use the app.")
                }
                if let errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                    }
                }
                Section {
                    Button(action: signIn) {
                        HStack {
                            Text("Sign In")
                            Spacer()
                            if isSigningIn { ProgressView() }
                        }
                    }
                    .disabled(!canSubmit)
                    .accessibilityIdentifier("signIn")
                }
            }
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .onSubmit(advance)
            .navigationTitle("Metrix")
            .onAppear(perform: prefillServer)
        }
    }

    private var canSubmit: Bool {
        !server.isEmpty && !email.isEmpty && !password.isEmpty && !isSigningIn
    }

    private func prefillServer() {
        if server.isEmpty { server = lastServer }
    }

    private func advance() {
        switch focus {
        case .server: focus = .email
        case .email: focus = .password
        case .password, nil: signIn()
        }
    }

    private func signIn() {
        guard canSubmit else { return }
        guard let url = ServerAddress.parse(server) else {
            errorMessage = "That doesn't look like a server address."
            return
        }
        isSigningIn = true
        errorMessage = nil
        Task {
            do {
                try await account.signIn(server: url, email: email.trimmingCharacters(in: .whitespacesAndNewlines), password: password)
                lastServer = url.absoluteString
            } catch {
                errorMessage = error.localizedDescription
            }
            isSigningIn = false
        }
    }
}
