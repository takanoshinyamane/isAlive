import SwiftUI

struct OnboardingView: View {
    @ObservedObject var viewModel: HomeViewModel
    @State private var email: String = ""
    @State private var isSaving: Bool = false
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 16) {
                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .font(.system(size: 80))
                    .foregroundStyle(.blue)
                
                Text("緊急連絡先の設定")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("万が一の時、連絡してほしい相手の\nメールアドレスを入力してください")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 16) {
                TextField("メールアドレス", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(10)
                
                Button(action: {
                    Task {
                        isSaving = true
                        await viewModel.saveEmergencyEmail(email: email)
                        isSaving = false
                    }
                }) {
                    HStack {
                        if isSaving {
                            ProgressView()
                                .tint(.white)
                                .padding(.trailing, 5)
                        }
                        Text("設定を保存して開始")
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isValidEmail(email) ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(!isValidEmail(email) || isSaving)
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding()
        .interactiveDismissDisabled()
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        // Simple basic validation
        return email.contains("@") && email.count > 3
    }
}
