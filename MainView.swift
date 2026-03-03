import SwiftUI

struct MainView: View {
    @ObservedObject var viewModel: HomeViewModel
    
    var body: some View {
        ZStack {
            VStack(spacing: 20) {
                if viewModel.isLoading {
                    ProgressView("接続中...")
                } else if viewModel.isAuthenticated {
                    VStack(spacing: 24) {
                        // Status Header
                        VStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(.green)
                            
                            Text("見守り開始：アクティブ")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        
                        // Step Count Display
                        VStack(spacing: 12) {
                            Text("今日の歩数")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            
                            Text("\(viewModel.stepCount)歩")
                                .font(.system(size: 48, weight: .heavy, design: .rounded))
                                .foregroundStyle(.primary)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.secondarySystemBackground))
                        )
                        
                        // User Info
                        if let userID = viewModel.currentUserID {
                            Text("ID: \(userID)")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                                .monospaced()
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .padding(.horizontal)
                        }
                    }
                } else {
                    VStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.orange)
                        Text("未接続")
                            .font(.headline)
                    }
                }
                
                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
            .padding()
            
            // Toast Overlay
            if viewModel.isSurvivalConfirmationSent {
                VStack {
                    Spacer()
                    Text("生存確認送信済み ✅")
                        .font(.callout)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(Color.black.opacity(0.8))
                                .shadow(radius: 4)
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 40)
                }
                .animation(.spring(), value: viewModel.isSurvivalConfirmationSent)
            }
        }
    }
}
