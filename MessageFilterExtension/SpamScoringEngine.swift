import Foundation

enum SpamScoringEngine {
    static func calculateScore(sender: String, body: String) -> Int {
        var score = 0

        // 1. Web OTP & Verification Codes (-10)
        if matches(body, pattern: #"(@[a-zA-Z0-9.-]+\s+#\d{4,8}|(کد\s*(تایید|تأیید|ورود|احراز|فعالسازی|موقت)|رمز\s*(پویا|یکبار|یک‌بار|دوم|ورود)|OTP|Verification\s*Code|Code\s*:).*\b\d{4,8}\b|\b\d{4,8}\b.*(کد\s*(تایید|تأیید|ورود|احراز)|رمز\s*(پویا|یکبار|دوم)|OTP))"#) {
            score -= 10
        }

        // 2. Banking & Financial Transactions (-8)
        if matches(body, pattern: #"((برداشت|واریز|واريز|مانده|موجودی|صورتحساب|کارت\s*به\s*کارت|شبا|حساب\s*\d+|مبلغ\s*:).*(ریال|تومان|مانده|[\d,۰-۹]{4,})|(رمز\s*پویا|پویا).*\d{4,8})"#) {
            score -= 8
        }

        // 3. Delivery, Ride-Hailing & Appointments (-6)
        if matches(body, pattern: #"(کد\s*تحویل|کد\s*پیگیری|مرسوله|تیپاکس|پست\s*پیشتاز|راننده|پلاک\s*\d+|نوبت\s*شما|قرار\s*ملاقات)"#) {
            score -= 6
        }

        // 4. Personal Mobile Sender (-3)
        if matches(sender, pattern: #"^(\+98|0098|98|0)?9\d{9}$"#) {
            score -= 3
        }

        // 5. Bulk Shortcode / Alphanumeric Sender (+2)
        if matches(sender, pattern: #"^(\+98|0098|98)?(1000|2000|3000|5000|9000|9999)\d*$|^[^0-9+]+$"#) {
            score += 2
        }

        // 6. Opt-Out Signature (+5)
        if matches(body, pattern: #"(لغو\s*(11|۱۱)|لغو\s*ارسال|عدم\s*دریافت\s*پیامک)"#) {
            score += 5
        }

        // 7. URLs & Shortlinks (+2)
        if matches(body, pattern: #"(https?:\/\/|www\.|[a-zA-Z0-9-]+\.(ir|com|io|org|net|me|co|link)(\/|\?|\s|$))"#) {
            score += 2
        }

        // 8. Marketing, Discount & Mass Notices (+2)
        if matches(body, pattern: #"(تخفیف|جشنواره|قرعه‌کشی|قرعه\s*کشی|بونس|سیگنال|VIP|مشاوره\s*رایگان|حراج|هدیه|امتیاز|جایزه|فروش\s*ویژه|فرصت\s*باقیست|تنها\s*تا|فقط\s*تا|حامی\s*گرامی|تامین\s*هزینه|سراسر\s*کشور|مراسم\s*وداع|[\d۰-۹]+\s*[%٪])"#) {
            score += 2
        }

        // 9. Emojis & Character Elongation (+1)
        if matches(body, pattern: #"(\p{Extended_Pictographic}|(.)\2{3,})"#) {
            score += 1
        }

        return score
    }

    private static func matches(_ text: String, pattern: String) -> Bool {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else {
            return false
        }
        let range = NSRange(text.startIndex..., in: text)
        return regex.firstMatch(in: text, options: [], range: range) != nil
    }
}
