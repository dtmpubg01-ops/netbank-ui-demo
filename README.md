# ドコモの銀行 — UI Demo (SwiftUI)

Bản dựng lại **giao diện + chức năng** của app Docomo ネット銀行 21.15.1, chạy hoàn toàn offline:

- Không gọi API, không cần server, không login thật.
- Toàn bộ dữ liệu là mock trong bộ nhớ; mọi thao tác (chuyển khoản, ATM, phê duyệt…) đều cập nhật state và có kết quả ngay.
- Icon theme là 74 icon thật trích từ `Assets.car` của IPA gốc.

## Chạy

```bash
open NetBankUI.xcodeproj      # Xcode 16 trở lên (project dùng synchronized folders)
# chọn simulator iPhone → ⌘R
```

Nếu Xcode cũ hơn 16 (không mở được project):

```bash
brew install xcodegen
xcodegen generate
open NetBankUI.xcodeproj
```

Yêu cầu: iOS 16.0+, Swift 5.9+ (Xcode 15/16/26 đều được với project.yml).

## Màn hình đã có

| Nhóm | Màn / chức năng |
|---|---|
| Khởi động | Splash (logo đỏ) → Onboarding → **Touch ID** hoặc link `PINコードでログイン` → màn chờ `スマート認証NEOシステムと通信しています。` → Home |
| Tab | ホーム · 送金・支払 · キャンペーン · 使いかた · メニュー (5 tab, tab chọn màu đỏ) |
| Trang chủ | Thanh `銀行からのお知らせ`, card số dư teal (スマート認証NEO / 代表口座 / 4 chỉ số), lưới 12 quick action + `すべてのサービス`, dアカウント, デビット (11月のご利用 / 還元率 / Apple Pay), 証券連携, 目的別口座, ご利用中の商品, 最近の入出金 |
| Chuyển khoản | 4 bước: chọn/nhập người nhận → số tiền → xác nhận → hoàn tất (có mã giao dịch), trừ số dư thật trong app |
| ATM | 出金 / 入金 / 残高照会 → PIN 4 số → số tiền → kết quả, cập nhật số dư + lịch sử |
| Sao kê | Danh sách giao dịch, lọc すべて/入金/出金, tổng thu/chi |
| Thông báo | Danh sách + chi tiết, đánh dấu đã đọc, badge số chưa đọc |
| Tìm kiếm | Tìm dịch vụ / thông báo / FAQ |
| Cài đặt | Bảo mật (生体認証, Smart認証NEO), thông báo, **アイコン設定 (74 icon)**, about, điều khoản, liên hệ, logout |
| Khác | Card loan (slider + trả góp), Debit card (khoá thẻ, lịch sử), 積立 (3 quỹ), 口座開設 (3 bước + eKYC mock), 取引承認 (duyệt/từ chối, trừ tiền), お客さま情報照会・変更 |

## Cấu trúc

```
NetBankUI/
  App/NetBankApp.swift      entry + RootView
  App/Theme.swift           màu, component (SectionCard, PrimaryButton, Keypad…)
  Model/Models.swift        model + Mock data + AppStore (state)
  Views/LoginViews.swift    Splash, Onboarding, Login
  Views/MainViews.swift     TabView, Home, Menu
  Views/TransferFlow.swift  振込 4 bước
  Views/AtmFlow.swift       アプリでATM
  Views/StatementViews.swift 明細, お知らせ, 検索
  Views/SettingsViews.swift 設定, アイコン設定, About, 規約
  Views/ExtrasViews.swift   Loan, Debit, 積立, 口座開設, 取引承認
  Assets.xcassets/          74 theme icon + AppIcon + AccentColor
```

## Đăng nhập (giống app gốc)

Màn đầu là logo đỏ + nút `Touch ID` (như screenshot thật). Có thêm link `PINコードでログイン` cho yêu cầu PIN-only, và `認証ができない場合`.

- PIN mặc định: `1234` (không có tài khoản/mật khẩu).
- Sai 5 lần → khoá (demo), mở bằng Touch ID nếu bật 生体認証.
- Đổi PIN: 設定 → セキュリティ → 暗証番号の変更, lưu bằng `UserDefaults`.
- Đăng nhập xong hiện màn chờ `スマート認証NEOシステムと通信しています。` rồi vào Home.

## Icon

AppIcon là icon chính thức tải từ App Store (`artworkUrl512`) — nền trắng, chữ đỏ **ドコモの銀行** + **ドコモSMTBネット銀行**. Màn アイコン設定 vẫn giữ 74 icon theme trích từ `Assets.car` (icon_00 = icon chính thức).

## Build IPA bằng GitHub Actions

Mỗi lần push lên `main` (hoặc Actions → **build-ipa** → Run workflow) runner `macos-15` sẽ:

1. `xcodebuild -sdk iphoneos -configuration Release ARCHS=arm64` (không ký)
2. đóng gói `Payload/NetBankUI.app` → `NetBankUI-unsigned.ipa`
3. upload thành artifact **NetBankUI-unsigned-ipa**

Tải: tab **Actions** → chọn run → **Artifacts**.
Cài: TrollStore (iOS ≤ 17.0) mở `.ipa`, hoặc Sideloadly/AltStore ký bằng Apple ID, hoặc kéo vào máy qua Xcode → Devices.

## Ghi chú

- Đây là **bản mô phỏng UI**, không phải app thật; không kết nối `netbk.co.jp`, không có dữ liệu tài khoản thật.
- Muốn đổi dữ liệu mẫu: sửa `Mock` trong `Model/Models.swift`.
- Muốn thêm màn: tạo View mới, thêm route vào `ServiceRoute` + `Mock.services`.
- App gốc dùng WebView cho nghiệp vụ; bản demo thay bằng view native để chạy offline được.
