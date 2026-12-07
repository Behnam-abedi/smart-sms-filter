import SwiftUI

struct ContentView: View {
    @AppStorage("hasTappedActivate") private var hasTappedActivate: Bool = false
    @State private var testSender: String = "9830007700"
    @State private var testBody: String = "تخفیف ۵۰٪ ویژه فقط تا امشب! لغو11"
    @State private var testResultText: String = ""
    @State private var testScore: Int = 0

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 18) {
                    // Quick One-Tap Activation Hero Card
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 12) {
                            Image(systemName: hasTappedActivate ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                                .font(.system(size: 34))
                                .foregroundColor(hasTappedActivate ? .green : .orange)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(hasTappedActivate ? "آماده استفاده" : "فقط یک قدم تا فعال‌سازی")
                                    .font(.headline)
                                Text("برای شروع فیلتر خودکار پیامک‌ها، دسترسی را در تنظیمات آیفون روشن کنید.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }

                        Button(action: openiOSSettings) {
                            HStack {
                                Image(systemName: "arrow.up.forward.app.fill")
                                Text("بزنید اینجا: فعال‌سازی در تنظیمات")
                                    .fontWeight(.bold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("مسیر داخل تنظیمات آیفون:")
                                .font(.caption.bold())
                                .foregroundColor(.secondary)
                            Text("Apps ➔ Messages ➔ Unknown & Spam ➔ روشن کردن Smart SMS Filter")
                                .font(.caption)
                                .foregroundColor(.primary)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemBackground))
                        .cornerRadius(10)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(hasTappedActivate ? Color.green.opacity(0.4) : Color.blue.opacity(0.6), lineWidth: 1.5)
                    )

                    // Live Simulator Card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("تست زنده موتور امتیازدهی")
                            .font(.headline)

                        TextField("شماره یا سرشماره فرستنده", text: $testSender)
                            .textFieldStyle(.roundedBorder)
                            .multilineTextAlignment(.leading)

                        TextEditor(text: $testBody)
                            .frame(height: 95)
                            .padding(6)
                            .background(Color(.systemBackground))
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )

                        Button(action: runSimulation) {
                            HStack {
                                Image(systemName: "play.fill")
                                Text("بررسی پیام نمونه")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }

                        if !testResultText.isEmpty {
                            HStack {
                                Text(testResultText)
                                    .font(.subheadline.bold())
                                Spacer()
                                Text("امتیاز: \(testScore)")
                                    .font(.caption.monospacedDigit())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.gray.opacity(0.2))
                                    .cornerRadius(6)
                            }
                            .padding(.top, 4)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
                }
                .padding()
            }
            .navigationTitle("Smart SMS Filter")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func openiOSSettings() {
        hasTappedActivate = true
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    private func runSimulation() {
        let score = SpamScoringEngine.calculateScore(sender: testSender, body: testBody)
        testScore = score
        if score <= 0 {
            testResultText = "✅ پیام مهم (زنگ می‌خورد و بنر نشان داده می‌شود)"
        } else if score >= 4 {
            testResultText = "🚫 تبلیغاتی قطعی (بی‌صدا به پوشه Junk می‌رود)"
        } else {
            testResultText = "⚠️ مشکوک / اطلاع‌رسانی (بی‌صدا به Promotions می‌رود)"
        }
    }
}
