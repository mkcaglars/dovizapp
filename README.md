# Döviz — Menü Çubuğu Döviz Çevirici

macOS menü çubuğunda yaşayan, hafif bir döviz çevirici. Dock'ta simge açmaz; menü çubuğundaki simgeye (veya kura) tıklayınca küçük bir pencere açılır.

## Özellikler

- 160+ para birimi arasında anlık çeviri (Türkçe adlar ve bayraklarla)
- Sık kullanılanlar (TRY, USD, EUR, GBP…) listenin en üstünde
- Menü çubuğunda seçili kuru gösterme (ör. `$1 = 34,1234 ₺`), istenirse yalnızca simge
- Girilen tutarın diğer ana para birimlerindeki karşılığı (tıklayınca hedef olur)
- `1.234,56`, `1234.56`, `1.000` gibi biçimleri anlar
- Kurlar 30 dakikada bir kendiliğinden yenilenir; son kurlar saklanır, çevrimdışıyken de çalışır
- Oturum açılışında otomatik başlatma seçeneği
- Kısayollar: `⌘R` yenile · `⌘S` yer değiştir · `⇧⌘C` sonucu kopyala · `⌘Q` çıkış

Kur kaynakları (API anahtarı gerekmez): [ExchangeRate-API açık uç noktası](https://www.exchangerate-api.com/docs/free), yedek olarak [Frankfurter](https://frankfurter.dev) (Avrupa Merkez Bankası). Kurlar günlük güncellenir; bilgi amaçlıdır, alım-satım kuru değildir.

## Gereksinimler

- macOS 13 Ventura veya üstü
- Xcode 15+ ya da Xcode Command Line Tools (Swift 5.9+)

## Derleme ve kurulum

```bash
./scripts/build-app.sh --install
```

Bu komut uygulamayı derler, `dist/Döviz.app` paketini oluşturur, `/Applications` klasörüne kopyalar ve açar. Yalnızca paket oluşturmak için `--install` olmadan çalıştırın.

Geliştirme sırasında doğrudan çalıştırmak için:

```bash
swift run
```

Xcode ile açmak isterseniz `Package.swift` dosyasını Xcode'da açmanız yeterli.

## DMG olarak paylaşma

```bash
./scripts/make-dmg.sh
```

`dist/Doviz-1.0.0.dmg` oluşur (Apple Silicon + Intel). İçinde uygulama ve Uygulamalar kısayolu vardır; alıcı sürükleyip bırakır.

- **İmzasız (ücretsiz):** Alıcı ilk açılışta macOS uyarısı görür. Uygulamayı Uygulamalar'a taşıdıktan sonra *Sistem Ayarları → Gizlilik ve Güvenlik → Yine de Aç* demesi ya da `xattr -dr com.apple.quarantine "/Applications/Döviz.app"` çalıştırması gerekir.
- **İmzalı ve onaylı (Apple Developer Program, yıllık ücretli):** Uyarısız açılır.
  ```bash
  xcrun notarytool store-credentials doviz-notary --apple-id <apple-id> --team-id <TAKIMID> --password <uygulamaya-özel-parola>
  SIGN_IDENTITY="Developer ID Application: Ad Soyad (TAKIMID)" NOTARY_PROFILE=doviz-notary ./scripts/make-dmg.sh
  ```

DMG'yi GitHub'da *Releases → Draft a new release* sayfasından ekleyerek bağlantıyla paylaşabilirsiniz.

> `build-app.sh` ile oluşturulan uygulama varsayılan olarak ad-hoc imzalıdır. Başka bir Mac'e kopyalarsanız ilk açılışta Finder'da sağ tık → **Aç** demeniz gerekebilir.

## Proje yapısı

```
Sources/DovizApp/
  DovizApp.swift        Uygulama girişi, MenuBarExtra ve menü çubuğu etiketi
  ContentView.swift     Açılır pencere arayüzü
  ConverterModel.swift  Durum, çeviri hesapları, önbellek ve otomatik yenileme
  RateService.swift     Kur API istemcisi (birincil + yedek kaynak)
  Currency.swift        Para birimi adları, bayraklar, sayı biçimlendirme/ayrıştırma
scripts/build-app.sh    .app paketi oluşturma betiği
```
