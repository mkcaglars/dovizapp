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

> Uygulama ad-hoc imzalıdır. Başka bir Mac'e kopyalarsanız ilk açılışta Finder'da sağ tık → **Aç** demeniz gerekebilir.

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
