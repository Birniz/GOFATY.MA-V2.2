# Phase 69 Android QA checklist

- [ ] Android Studio Gradle sync on current stable channel
- [ ] Build both debug variants with SDK 35 / JDK 17
- [ ] Run on Pixel 10 physical device and emulator
- [ ] Verify TLS and DNS after API hostname is deployed
- [ ] Empty catalogue, network timeout and API 500 states
- [ ] Long product names, missing images, Arabic RTL and French labels
- [ ] Basket quantity updates and duplicate line prevention
- [ ] COD checkout: invalid Moroccan phone, missing address, inactive zone, insufficient stock
- [ ] Confirm order reference and totals match backend response
- [ ] Customer login, logout/session expiry, order history
- [ ] Admin wrong password, session expiry, role checks
- [ ] Admin order status transitions and audit trail
- [ ] Verify no API secrets or admin passwords in APK or source
- [ ] Accessibility labels, font scaling, TalkBack and contrast
- [ ] Privacy disclosures, opt-in and account deletion before Play submission
