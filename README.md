# ShweZay

Myanmar multi-seller online shop (Flutter, Android + web). Buyers pay sellers directly by KBZPay / WavePay (or COD / pay at shop). The platform never holds money; the 100 MMK per-listing fee is invoiced monthly outside the app.

Current version runs in **demo mode**: sample data, saved on the device. Real login (SMS / email) and a shared database come next.

## Demo logins (code / OTP: 123456, password: demo123)
- Buyer: 09 450 123 456 or aung@example.com
- Seller: 09 777 111 222 or hla@example.com
- Admin: from the Welcome screen, "Admin (demo)"

## Build
- APK: GitHub Actions "build-apk" on every push to main, download artifact `shwezay-apk`.
- Web: `flutter build web --release --no-web-resources-cdn`
- Tests: `flutter test`
