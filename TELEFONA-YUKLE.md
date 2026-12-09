# Orsa’yı kendi iPhone’una yüklemek

Simülatör Mac’teki sahte telefondur. Kendi 13 Pro Max’ine gitmez.
Kendi telefonuna Xcode ile kablo üzerinden yüklenir. App Store gerekmez.

## Önce bir kez

1. iPhone’u **kabloyla** Mac’e tak. Ekranı aç, şifreyi gir.
2. Telefonda **Bu Bilgisayara Güven?** çıkarsa **Güven** + şifre.
3. iOS 16 ve üzeri ise:
   **Ayarlar → Gizlilik ve Güvenlik → Geliştirici Modu** → aç.
   Telefon yeniden başlar. Tekrar aç, kabloyu tak.

## Xcode’da

1. Masaüstü → **Orsa** → `Orsa.xcodeproj` çift tıkla.
2. Üst menü **Xcode → Settings → Accounts**.
   Sol altta **+** → **Apple ID** → kendi iCloud hesabın.
3. Solda mavi **Orsa** projesine tıkla.
   Ortada **Signing & Capabilities**.
   **Team** menüsünden kendi adını seç (Personal Team).
4. Xcode’un **en üst ortasında** cihaz listesini aç.
   Simülatörü değil, **kendi iPhone’unun adını** seç.
5. **▶ Play** veya **⌘R**.

İlk seferde Xcode “Signing” diye birkaç dakika düşünebilir. Normal.

## Telefonda ilk açılış

Uygulama yüklenir ama bazen açılmaz.

**Ayarlar → Genel → VPN ve Cihaz Yönetimi**
(bazı iOS’larda: **VPN ve Aygıt Yönetimi**)

Orada Apple Development / senin e-postan var.
**Güven** de. Sonra ana ekrandan **Orsa**’yı aç.

## Bilmen gerekenler

- Ücretsiz Apple kimliğiyle uygulama **7 gün** sonra düşer. Aynı adımlarla tekrar Play yeter.
- App Store’a koymak ayrı iştir (yıllık ücretli hesap). Şahsi kullanım için gerekmez.
- Kablo takılı değilse Xcode telefonu görmez. Wi-Fi ile de olur ama ilk kez kablo daha az bela.

Takıldığın yazıyı olduğu gibi yaz, birlikte bakarız.
