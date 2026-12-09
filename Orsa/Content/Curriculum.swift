import Foundation

struct UnitPath: Identifiable, Hashable {
    let id: String
    let index: Int
    let title: String
    let kicker: String
    let lessons: [Lesson]
}

struct Lesson: Identifiable, Hashable {
    let id: String
    let title: String
    let minutes: Int
    let xp: Int
    let pages: [TeachPage]
    let questions: [Question]
}

struct TeachPage: Hashable {
    let heading: String
    let body: String
    let aside: String
}

struct Question: Identifiable, Hashable {
    let id: String
    let prompt: String
    let choices: [String]
    let answer: Int
    let explain: String
}

enum Curriculum {
    static let units: [UnitPath] = [u1, u2, u3, u4, u5, u6, u7, u8, u9, u10]

    static func lesson(_ id: String) -> Lesson? {
        units.flatMap(\.lessons).first { $0.id == id }
    }

    static var nextOpen: Lesson? {
        units.flatMap(\.lessons).first
    }

    // MARK: - 1
    private static let u1 = UnitPath(id: "u1", index: 1, title: "Masaya oturmak", kicker: "Parite, pip, lot. Ezber değil, birim.", lessons: [
        Lesson(id: "u1l1", title: "Bu iş ne satar", minutes: 6, xp: 18, pages: [
            TeachPage(heading: "Döviz bir bahis değil",
                      body: "Forex’te bir para birimini diğerine karşı alırsın. EUR/USD aldığında aslında euro alıp dolar satıyorsun. Karşı tarafta her zaman biri vardır. Senin kazancın onun kaybı olabilir; tersi de.",
                      aside: "Kazanç vaat eden hesaplar zaten masanın öbür tarafındadır."),
            TeachPage(heading: "Parite nasıl okunur",
                      body: "EUR/USD = 1,0860 ise bir euro, bir dolar on sent altı pip eder. Soldaki baz, sağdaki karşıt. Fiyat her zaman bir birim bazın karşıt cinsinden değeridir.",
                      aside: "USD/TRY’de baz dolardır. Sayı büyürse dolar pahalılaşır, lira ucuzlar."),
            TeachPage(heading: "Kim oynar",
                      body: "Merkez bankaları, ihracatçı, fon, algoritma, sen. Hacmin ezici kısmı senden büyük oynar. Bu yüzden ‘piyasayı yenmek’ cümlesi boştur. Piyasadan pay almaya çalışırsın, o da disiplinle.",
                      aside: "Küçük hesapta avantajın hız değil, sabırdır.")
        ], questions: [
            Q("u1l1a", "EUR/USD aldığında aslında ne yaparsın?", ["Euro satıp dolar alırsın", "Euro alıp dolar satarsın", "İki para birimini de alırsın", "Sadece faiz alırsın"], 1, "Alış, baz para birimini almak ve karşıtı satmaktır."),
            Q("u1l1b", "USD/TRY 33,80’den 34,10’a gelirse ne olmuştur?", ["Lira değer kazandı", "Euro düştü", "Dolar, liraya karşı pahalılaştı", "Altın yükseldi"], 2, "Payda lira. Sayı büyüdükçe bir dolar daha çok lira eder."),
            Q("u1l1c", "Forex piyasasının çoğu hacmini kim üretir?", ["Bireysel telefonlar", "Merkez bankaları, fonlar, bankalar", "Sinyal kanalları", "Demo hesaplar"], 1, "Sen akıntıdasın. Akıntıyı yöneten büyük masalardır.")
        ]),
        Lesson(id: "u1l2", title: "Pip, spread, lot", minutes: 7, xp: 20, pages: [
            TeachPage(heading: "Pip",
                      body: "Çoğu paritede pip, dördüncü ondalıktır. 1,0860 → 1,0861 bir pip. Yen’de ikinci ondalık. Altında genelde 0,01 dolar bir pip kabul edilir. Puan değil, cetveldir.",
                      aside: "Hesabını pip ile tut. Yüzde ile değil — yüzde kaldıraçla yalan söyler."),
            TeachPage(heading: "Spread",
                      body: "Alış ve satış arasındaki fark, komisyonsuz hesapta ödediğin ilk bedeldir. 1,2 pip spread’li EUR/USD’de açar açmaz 1,2 pip geridesindir. Likidite düşünce spread açılır, haber anında şişer.",
                      aside: "Ucuz spread’li hesap, geniş stop’lu hesaptan pahalıya patlayabilir."),
            TeachPage(heading: "Lot",
                      body: "1.00 lot standarttır: çoğu paritede 100.000 birim baz. 0.10 mini, 0.01 mikro. Lot büyüdükçe her pip’in dolar değeri büyür. Küçük hesapta 0.01 ile başlamak utanç değil, zekâdır.",
                      aside: "İlk ayın kuralı: tek işlemde hesabın %1’inden fazlasını riske etme.")
        ], questions: [
            Q("u1l2a", "EUR/USD’de bir pip nerededir?", ["Birinci ondalık", "İkinci ondalık", "Dördüncü ondalık", "Tam sayı"], 2, "1,0860’tan 1,0861’e bir pip."),
            Q("u1l2b", "Spread neyin bedelidir?", ["Gece faizinin", "Alış ile satış fiyatı farkının", "Kaldıracın", "Grafik aboneliğinin"], 1, "Açar açmaz eksiye düşmen spread’dendir."),
            Q("u1l2c", "0.01 lot ne anlama gelir?", ["100.000 birim", "10.000 birim", "1.000 birim", "1 birim"], 2, "Mikro lot. Standart lotun yüzde biri.")
        ]),
        Lesson(id: "u1l3", title: "Uzun, kısa, yön", minutes: 5, xp: 16, pages: [
            TeachPage(heading: "İki kapı",
                      body: "Uzun (alış): fiyatın yükseleceğini düşünürsün. Kısa (satış): düşeceğini. Hisse senedinden farklı olarak dövizde düşüş de doğal bir işlemdir, ‘kötü kehanet’ değildir.",
                      aside: "Yön seçmek cesaret işi değil, plan işidir."),
            TeachPage(heading: "Fiyat her zaman iki taraflıdır",
                      body: "Alışta ask’ten girer, bid’den çıkarsın. Satışta bid’den girer, ask’ten çıkarsın. Grafikte gördüğün çizgi genelde orta fiyattır. Gerçek kâr, spread’den sonra başlar.",
                      aside: "Ekrandaki yeşil mum, senin kârın olmayabilir.")
        ], questions: [
            Q("u1l3a", "Kısa pozisyon ne bekler?", ["Fiyatın yükselmesini", "Fiyatın düşmesini", "Spread’in kapanmasını", "Faizin sıfırlanmasını"], 1, "Satış, ucuza geri almak içindir."),
            Q("u1l3b", "Alış pozisyonunu kapatırken hangi fiyattan çıkarsın?", ["Ask", "Bid", "Dünün kapanışı", "VWAP"], 1, "Alıştan çıkış, piyasanın senden aldığı fiyattır: bid.")
        ])
    ])

    // MARK: - 2
    private static let u2 = UnitPath(id: "u2", index: 2, title: "Saat ve nefes", kicker: "Piyasa 24 saat açık değildir aslında.", lessons: [
        Lesson(id: "u2l1", title: "Seanslar", minutes: 6, xp: 18, pages: [
            TeachPage(heading: "Dört pencere",
                      body: "Sidney, Tokyo, Londra, New York. Asıl likidite Londra ve Londra–New York örtüşmesinde. Sabah Tokyo’da USD/JPY konuşulur, öğleden sonra euro, akşam dolar.",
                      aside: "İnce piyasada grafik yalan söylemez, sadece az konuşur."),
            TeachPage(heading: "Örtüşme",
                      body: "Londra açılışı (TSİ 10:00 kış / 09:00 yaz) ve New York açılışı (TSİ 16:30 / 15:30) etrafında spread daralır, hareket büyür. Öğle arası Londra’da sık sık uykuya yatar.",
                      aside: "Her mum aynı ağırlıkta değildir. Saat, indikatörden önce gelir.")
        ], questions: [
            Q("u2l1a", "En likit pencere hangisidir?", ["Sidney tek başına", "Tokyo kapanışı", "Londra–New York örtüşmesi", "Pazar akşamı"], 2, "İki büyük merkez aynı anda masadayken derinlik artar."),
            Q("u2l1b", "İnce seansın tipik özelliği nedir?", ["Spread daralır", "Hareket sahte olabilir, spread açılır", "Haber yasaktır", "Altın durur"], 1, "Az emir, geniş fark, kolay iğne.")
        ]),
        Lesson(id: "u2l2", title: "Volatilite ve haber saati", minutes: 6, xp: 18, pages: [
            TeachPage(heading: "Takvim",
                      body: "Perşembe–cuma ABD verisi (tarım dışı istihdam, PCE, CPI) grafiği bir çırpıda taşır. O dakikada emir vermek kumarın kibar adıdır.",
                      aside: "Kaçan treni koşarak yakalamak, perona düşmektir."),
            TeachPage(heading: "Bekle, sonra oku",
                      body: "Haberin ilk 60–90 saniyesi spread’in açıldığı, kaymanın olduğu yerdir. Asıl okuma, toz çöktükten sonraki kapanıştadır. Demo’da bir kez haber anında gir, bir kez bekle. Farkı kendin gör.",
                      aside: "Disiplin, fırsatı kaçırmak gibi durur. Öyledir. İyi ki.")
        ], questions: [
            Q("u2l2a", "NFP dakikasında en doğru hareket hangisidir?", ["İlk iğneye atlamak", "Lotu ikiye katlamak", "Bekleyip tozu savurmak", "Stop’u kaldırmak"], 2, "İlk saniye fiyattır, bilgi değil."),
            Q("u2l2b", "Kayma (slippage) ne zaman şişer?", ["Pazar gecesi sakinlikte", "Likiditenin kaçtığı haber anında", "SMA 200 kesişince", "Hesap demo olunca"], 1, "Emrin, istediğin fiyattan değil, bulunan fiyattan işler.")
        ])
    ])

    // MARK: - 3
    private static let u3 = UnitPath(id: "u3", index: 3, title: "Emir ve masa", kicker: "Düğmeye basmak işin en kolay kısmı.", lessons: [
        Lesson(id: "u3l1", title: "Piyasa, limit, stop", minutes: 7, xp: 20, pages: [
            TeachPage(heading: "Piyasa emri",
                      body: "Şimdi, olan fiyattan. Hızlıdır, fiyatı seçemezsin. Çıkışta da girişte de kayma olabilir.",
                      aside: "Acelen varsa piyasa. Planın varsa limit."),
            TeachPage(heading: "Limit",
                      body: "Alış limiti, mevcut fiyatın altında bekler. Satış limiti üstünde. Gelmezse girmezsin. Girmemek de pozisyondur.",
                      aside: "Boşta kalan limit, kırılmış ego değil, korunmuş sermayedir."),
            TeachPage(heading: "Stop emri",
                      body: "Kırılma için kullanılır: fiyat 1,0900’ü geçerse al. Tersine de stop-loss: plan bozulursa çık. Stop-loss bir emirdir, dilek değil.",
                      aside: "Stopsuz hesap, emniyet kemersiz yolculuktur. Bir kez işe yarar.")
        ], questions: [
            Q("u3l1a", "Limit alış nereye konur?", ["Mevcut fiyatın üstüne", "Mevcut fiyatın altına", "Sadece cuma", "Sadece altına"], 1, "Daha ucuza almak istersin, o yüzden altta beklersin."),
            Q("u3l1b", "Stop-loss’un işi nedir?", ["Kârı büyütmek", "Spread’i kapatmak", "Plan bozulunca seni dışarı almak", "Lot artırmak"], 2, "Kaybı önceden fiyatlamaktır.")
        ]),
        Lesson(id: "u3l2", title: "Kaldıraç ve teminat", minutes: 8, xp: 22, pages: [
            TeachPage(heading: "Büyüteç",
                      body: "1:30 kaldıraç, 10.000 dolarla 300.000’lik sözleşme açabileceğin anlamına gelir. Bu hediye değil, ödünç büyüteçtir. Büyüteç hem kârı hem zararı büyütür.",
                      aside: "Avrupa’da bireysele 1:30 tavanı boşuna konmamıştır."),
            TeachPage(heading: "Teminat",
                      body: "Pozisyon için kenara konan paradır. Serbest teminat bitince broker pozisyonu senin yerin kapatır — margin call. Bu bir ceza değil, evin yanmadan kapının kapanmasıdır.",
                      aside: "Teminatın %50’sini tek işleme bağlama."),
            TeachPage(heading: "Swap",
                      body: "Geceye kalan pozisyon, iki para biriminin faiz farkını öder veya alır. Çarşambayı perşembeye bağlayan gece çoğu hesapta üç günlük swap işler. Uzun taşıyacaksan bunu fiyatla.",
                      aside: "‘Unuttum, açık kaldı’ bir strateji değildir.")
        ], questions: [
            Q("u3l2a", "Kaldıraç neyi büyütür?", ["Sadece kârı", "Sadece spreadi", "Hem kârı hem zararı", "Sadece altını"], 2, "Büyüteç seçici değildir."),
            Q("u3l2b", "Serbest teminat bitince ne olur?", ["Banka senin yerine para yatırır", "Pozisyon zorla kapanabilir", "Spread sıfırlanır", "Hesap altına döner"], 1, "Margin call / stop-out."),
            Q("u3l2c", "Neden 1:100 ilk günden gerekmez?", ["Çünkü yasa yasaklar", "Çünkü küçük hesapta tek yanlış geceyi bitirir", "Çünkü pip değişir", "Çünkü altın açılmaz"], 1, "Sermaye küçükse kaldıraç, öğretmen değil cellattır.")
        ])
    ])

    // MARK: - 4
    private static let u4 = UnitPath(id: "u4", index: 4, title: "Paranın bekçisi", kicker: "Risk yönetimi. Asıl meslek bu.", lessons: [
        Lesson(id: "u4l1", title: "Yüzde bir", minutes: 7, xp: 22, pages: [
            TeachPage(heading: "Tek işlem, tek yüzde",
                      body: "10.000’lik hesapta %1 risk = 100 dolar. Stop’un 20 pip ise lotunu o 100 dolara göre küçülttersin, tersi değil. Önce risk, sonra lot. Asla ‘güzel duruyor, 0.5 lot’.",
                      aside: "Lot, ego birimidir. Risk, meslek birimi."),
            TeachPage(heading: "Seri kayıp",
                      body: "Üst üste beş %1 kayıp, hesabı %5 eksiye götürür. Üst üste beş %10, hesabı yarıya indirir — ve toparlamak için %100 gerekir. Bu aritmetik acıtır, o yüzden yazıyorum.",
                      aside: "Kayıptan sonra lot artırmak intikamdır, plan değil.")
        ], questions: [
            Q("u4l1a", "İşlem büyüklüğü neye göre seçilir?", ["Grafiğin güzelliğine", "Sinyal kanalına", "Stop mesafesi ve riske edilecek tutara", "Dünün kârına"], 2, "Önce ne kadar kaybedebileceğin, sonra lot."),
            Q("u4l1b", "Hesap %50 erirse toparlamak için ne gerekir?", ["%50 kâr", "%100 kâr", "Yeni kaldıraç", "Daha sık işlem"], 1, "Yarıya inen şeyin eski haline dönmesi iki kat ister.")
        ]),
        Lesson(id: "u4l2", title: "R ve beklenen değer", minutes: 6, xp: 20, pages: [
            TeachPage(heading: "R",
                      body: "1R, o işlemde riske ettiğin tutardır. 100 dolar risk, 200 dolar kâr = 2R. Kazanma oranın %40 olsa bile ortalama 2R alıyorsan uzun vadede ayaktasın.",
                      aside: "Sık kazanmak ile para kazanmak aynı şey değildir."),
            TeachPage(heading: "Dağılım",
                      body: "Yirmi işlemden önce bir yöntem hakkında konuşma. Üç kazanç, ‘sistemim tuttu’ değildir. Yirmi kayıp da ‘ben aptalım’ değildir. Örneklem, his değil.",
                      aside: "Demo’nun işi ego okşamak değil, örneklem biriktirmektir.")
        ], questions: [
            Q("u4l2a", "Kazanma oranı düşük bir yöntem kârlı olabilir mi?", ["Asla", "Ortalama kazanç, ortalama kayıptan yeterince büyükse evet", "Sadece altında", "Sadece 1:100 ile"], 1, "Beklenen değer, sıklıktan önce gelir."),
            Q("u4l2b", "1R nedir?", ["Bir lot", "Bir pip", "O işlemde riske konan tutar", "Bir seans"], 2, "Kendi cetvelin. Başkasının değil.")
        ]),
        Lesson(id: "u4l3", title: "Günlük tavan", minutes: 5, xp: 16, pages: [
            TeachPage(heading: "Bugün bitti",
                      body: "Günde −3R veya −3% gördüysen kapat. Telefonu başka odaya bırak. Piyasa yarın de açık. Sen açık olmayabilirsin.",
                      aside: "İntikam işlemi, hesabın en sadık katilidir.")
        ], questions: [
            Q("u4l3a", "Günlük zarar tavanına gelince ne yapılır?", ["Lot ikiye katlanır", "Masadan kalkılır", "Kaldıraç artırılır", "Haber beklenir"], 1, "Kuralın tek işi, o anda seni durdurmaktır.")
        ])
    ])

    // MARK: - 5
    private static let u5 = UnitPath(id: "u5", index: 5, title: "Mum ve yer", kicker: "Teknik, fal değildir.", lessons: [
        Lesson(id: "u5l1", title: "Mumun dört köşesi", minutes: 6, xp: 18, pages: [
            TeachPage(heading: "OHLC",
                      body: "Açılış, yüksek, düşük, kapanış. Gövde kararı, fitil reddi anlatır. Uzun üst fitil: orada satıcı vardı. Uzun alt fitil: alıcı geldi. Tek mum hikâye değil, cümledir.",
                      aside: "Renk ezberi (yeşil iyi) çocuk işidir. Konum okunur."),
            TeachPage(heading: "Zaman dilimi",
                      body: "1 dakikalık mum gürültüdür. 4 saatlik, günün omurgası. Önce büyük resmi gör, sonra küçük dilimde zamanla. Tersi, sisin içinde koşmaktır.",
                      aside: "Üç ekran: gün / 4 saat / 15 dakika yeter.")
        ], questions: [
            Q("u5l1a", "Uzun üst fitil neye işaret eder?", ["Alıcıların fiyatı yukarı ittiğine", "O bölgede satış geldiğine", "Spread’in kapandığına", "Swap’a"], 1, "Fitil, gidilip geri çevrilen yerdir."),
            Q("u5l1b", "Hangi sıra daha sağlıklıdır?", ["1dk → 5dk → işlem", "Günlük omurga, sonra küçük dilimde zamanlama", "Sadece RSI", "Sadece haber"], 1, "Üst zaman dilimi bağlamdır.")
        ]),
        Lesson(id: "u5l2", title: "Destek, direnç, bölge", minutes: 7, xp: 20, pages: [
            TeachPage(heading: "Çizgi değil",
                      body: "Destek ve direnç birer şerit. İki-üç kez çalışmış bir bölge, tek tepeden daha değerlidir. Üçüncü ziyarette ya tutulur ya kırılır — ikisine de cümle yaz.",
                      aside: "Grafiği tarla gibi çizme. Üç net bölge yeter."),
            TeachPage(heading: "Kırılma ve yalan",
                      body: "Bölgenin ötesinde kapanış, iğneden değerlidir. Likidite avında fiyat bölgeyi deler, stop’ları toplar, geri döner. Bu yüzden kırılmaya hemen binmek pahalıya patlar.",
                      aside: "Yalan kırılma, acemi stop’unun doğal avıdır.")
        ], questions: [
            Q("u5l2a", "Kırılmayı ne teyit eder?", ["İlk iğne", "Bölge ötesinde kapanış ve elde tutuş", "RSI 50", "Bir tweet"], 1, "Kapanış, iğneden ağırdır."),
            Q("u5l2b", "Neden bölge çizgiden iyidir?", ["Daha şık durur", "Emirler tek fiyatta değil, aralıkta toplanır", "Broker ister", "Pip yuvarlanır"], 1, "Piyasa bir pip’lik çizgiye sadık değildir.")
        ]),
        Lesson(id: "u5l3", title: "Trend mi, yatay mı", minutes: 5, xp: 16, pages: [
            TeachPage(heading: "Rejim",
                      body: "Yükselen tepeler ve dipler: trend. Aynı bantta gidip gelme: yatay. Trendde dip almaya çalışmak, yatayda kırılma kovalamak — ikisi de yanlış odada oynamaktır.",
                      aside: "Önce oda, sonra hamle.")
        ], questions: [
            Q("u5l3a", "Yatay piyasada trend takibi neden zorlanır?", ["Çünkü SMA yasaktır", "Çünkü kırılma ve dönüş sinyalleri sık yalan söyler", "Çünkü altın kapalıdır", "Çünkü pip değişir"], 1, "Yanlış rejim, doğru aracın zehridir.")
        ])
    ])

    // MARK: - 6
    private static let u6 = UnitPath(id: "u6", index: 6, title: "İndikatör masası", kicker: "Alet kutusu. Fal kitabı değil.", lessons: [
        Lesson(id: "u6l1", title: "Ortalamalar", minutes: 6, xp: 18, pages: [
            TeachPage(heading: "SMA ve EMA",
                      body: "SMA eşit tartar, EMA yakını öne alır. 50 ve 200, büyük resim. Fiyat 200’ün üstündeyse satıcılar daha dikkatli olur; bu bir emir değildir, iklimdir.",
                      aside: "İklim ile hava aynı şey değildir. 200 günlük SMA iklimdir."),
            TeachPage(heading: "Kesişme tuzağı",
                      body: "Altın kesişim posterlerde güzeldir. Yatay piyasada her hafta kesişir, hesabın her hafta komisyon ve spread öder. Kesişmeyi tek başına sistem sanma.",
                      aside: "Bir gösterge, bir cümledir. Roman değildir.")
        ], questions: [
            Q("u6l1a", "EMA, SMA’dan neden çabuk döner?", ["Çünkü yasa öyle", "Son fiyatlara daha çok ağırlık verdiği için", "Spread daraldığı için", "Sadece yen’de"], 1, "Ağırlık yakındadır, tepki çabuktur."),
            Q("u6l1b", "Altın kesişim tek başına sistem midir?", ["Evet, her zaman", "Hayır, yatayda yalancı sinyal üretir", "Sadece cuma", "Sadece 1:30 ile"], 1, "Poster stratejisi, masa stratejisi değildir.")
        ]),
        Lesson(id: "u6l2", title: "RSI ve MACD", minutes: 7, xp: 20, pages: [
            TeachPage(heading: "RSI yalanı",
                      body: "70 aşırı alım diye satmak, güçlü trendde her tepeyi kaçırmaktır. RSI’nın zekâsı uyumsuzluktadır: fiyat yeni dip, RSI daha yüksek dip.",
                      aside: "Aşırı alım, bazen ‘hâlâ alınıyor’ demektir."),
            TeachPage(heading: "MACD",
                      body: "İki ortalamanın farkı. Histogram daralıyorsa momentum incelir. Sıfır çizgisi rejim ipucudur, tetik değil. Londra öncesi sessizlikte titrer, inanma.",
                      aside: "Momentum incelirken lot artırılmaz.")
        ], questions: [
            Q("u6l2a", "RSI 72 iken körleme satış neden tehlikelidir?", ["Çünkü 72 yasaktır", "Trend piyasasında RSI uzun süre yüksek kalabilir", "Çünkü pip değişir", "Çünkü altın kapalıdır"], 1, "Aşırı alım, trendin ortası olabilir."),
            Q("u6l2b", "MACD histogramı daralıyorsa?", ["Kesin dönüş", "Momentum inceliyor olabilir", "Spread sıfır", "Alış emri zorunlu"], 1, "İpucu. Emir değil.")
        ]),
        Lesson(id: "u6l3", title: "Bollinger ve ATR", minutes: 6, xp: 18, pages: [
            TeachPage(heading: "Sıkışma",
                      body: "Bollinger daralırsa piyasa nefesini tutuyordur. Sonra bir yön seçer. Yönü bant değil, kapanış söyler.",
                      aside: "Sessizlik, fırtınanın kibar adıdır."),
            TeachPage(heading: "ATR ile stop",
                      body: "20 pip ezberi, sakin günde geniş, haber gününde dardır. 1.5–2 ATR’lik stop, o günün nefesine göre yer açar. ATR yükselince lotu küçült — aynı stop, daha çok paradır.",
                      aside: "Volatilite artınca cesaret değil, küçülme gerekir.")
        ], questions: [
            Q("u6l3a", "ATR ne söyler, ne söylemez?", ["Yön söyler, mesafe söylemez", "Mesafe söyler, yön söylemez", "Sadece altını söyler", "Sadece faizi söyler"], 1, "Nefes genişliği. İstikamet değil."),
            Q("u6l3b", "ATR yükselince lot neden küçülür?", ["Çünkü yasa ister", "Aynı pip mesafesi daha çok para riske ettiği için", "Çünkü spread kapanır", "Çünkü seans biter"], 1, "Büyüteç kendiliğinden büyümüştür.")
        ])
    ])

    // MARK: - 7
    private static let u7 = UnitPath(id: "u7", index: 7, title: "Haber ve dünya", kicker: "Mum, gazeteyi okumaz. Sen oku.", lessons: [
        Lesson(id: "u7l1", title: "Merkez bankası", minutes: 7, xp: 20, pages: [
            TeachPage(heading: "Faiz, paranın kirası",
                      body: "Bir ülkenin faizi yükselirse o para birimi, carry ve sermaye için cazipleşir. Fed sıkılaşırken dolar çoğu zaman nefes alır. TCMB’nin metni, USD/TRY’de mumdan önce gelir.",
                      aside: "Karar metnindeki sıfatlar, puan kadar iş görür."),
            TeachPage(heading: "Beklenti",
                      body: "Piyasa haberi değil, sürprizi fiyatlar. ‘Faiz 25 baz puan artacak’ herkesin cebindeyse, artışta para birimi düşebilir. Bu ‘sell the fact’tir.",
                      aside: "Bildiğin şey zaten fiyattadır.")
        ], questions: [
            Q("u7l1a", "Piyasa neden beklenen faiz artışında satış yapabilir?", ["Çünkü faiz yasaktır", "Sürpriz yoksa haber fiyatlanmıştır", "Çünkü pip değişir", "Çünkü altın kapanır"], 1, "Fiyat, geleceğin ortalamasını taşır."),
            Q("u7l1b", "USD/TRY’de ilk bakılacak yer neresidir?", ["Sadece RSI", "TCMB metni, enflasyon ve risk iştahı", "Sadece SMA 9", "Sadece Bitcoin"], 1, "Yerel para, yerel kurumun gölgesindedir.")
        ]),
        Lesson(id: "u7l2", title: "Jeopolitik", minutes: 7, xp: 20, pages: [
            TeachPage(heading: "Risk iştahı",
                      body: "Savaş, yaptırım, enerji kesintisi: sermaye güvenli limana kaçar. Dolar, yen, frank ve altın sık sık aynı anda nefes alır. Gelişmekte olan para birimleri ve borsalar verir.",
                      aside: "Jeopolitik haberde ilk tepki abartılı, ikinci gün daha dürüst olur."),
            TeachPage(heading: "Petrol ve lira",
                      body: "Türkiye net enerji ithalatçısıdır. Petrolün sert yükselişi cari dengeyi ve enflasyon beklentisini zorlar. Bu, USD/TRY’de tek başına yön değildir ama rüzgârın yönüdür.",
                      aside: "Tek haber, tek işlem değildir. İklim değişir.")
        ], questions: [
            Q("u7l2a", "Riskten kaçışta sık güçlenenler hangileridir?", ["Sadece Bitcoin", "Dolar, yen, frank, altın", "Sadece lira", "Sadece Avustralya doları"], 1, "Güvenli liman klasiktir, evrensel yasa değildir — ama sık tekrarlanır."),
            Q("u7l2b", "Petrolün sert yükselişi Türkiye için neden önemlidir?", ["Çünkü RSI bozulur", "Enerji ithalatı ve enflasyon kanalı yüzünden", "Çünkü seans kapanır", "Çünkü pip değişir"], 1, "Makro, mumun arkasındaki odadır.")
        ]),
        Lesson(id: "u7l3", title: "Takvim disiplini", minutes: 5, xp: 16, pages: [
            TeachPage(heading: "Kırmızı nokta",
                      body: "Investing ve benzeri takvimlerde ‘yüksek etkili’ işaretli saatte yeni pozisyon açmamak bir stratejidir. Açık pozisyonun varsa lotu küçültmek veya stop’u ATR’ye çekmek diğeridir.",
                      aside: "Kahramanlık, veri dakikasında olmaz.")
        ], questions: [
            Q("u7l3a", "Yüksek etkili veri öncesi en sakin tercih?", ["Lotu üçe katlamak", "Yeni işleme girmemek veya riski kısmak", "Stop’u kaldırmak", "Kaldıracı 1:100 yapmak"], 1, "Bilmediğin volatiliteye büyüteç tutma.")
        ])
    ])

    // MARK: - 8
    private static let u8 = UnitPath(id: "u8", index: 8, title: "Kafa", kicker: "Hesabı grafik değil, sen eritirsin.", lessons: [
        Lesson(id: "u8l1", title: "FOMO ve intikam", minutes: 6, xp: 18, pages: [
            TeachPage(heading: "Kaçan mum",
                      body: "Gidemeyen tren, bir sonraki istasyonda yine durur. Koşarak binmek, yanlış vagona binmektir. FOMO, plansız girişin süslü adıdır.",
                      aside: "Piyasa senin kaçırdığın kârı umursamaz."),
            TeachPage(heading: "İntikam",
                      body: "Kaybettikten sonra ‘hemen geri alacağım’ diyen el, lotu büyütür, stop’u kaldırır. Bu, analizin değil, utancın işlemidir. Utanç, kenara yazılır; işleme çevrilmez.",
                      aside: "Kaybın ardından ilk iş: kalkmak.")
        ], questions: [
            Q("u8l1a", "FOMO’nun tipik hali nedir?", ["Planlı limit emri", "Hareket başladıktan sonra plansız atlamak", "Günlük tavan koymak", "Ders tekrar etmek"], 1, "Geç kalmışlık hissi, analiz değildir."),
            Q("u8l1b", "İntikam işlemi neden tehlikelidir?", ["Çünkü yasaktır", "Risk kuralları utanç yüzünden bozulduğu için", "Çünkü altın kapanır", "Çünkü pip küçülür"], 1, "Duygu, lotu şişirir.")
        ]),
        Lesson(id: "u8l2", title: "Günlük ve gece", minutes: 5, xp: 16, pages: [
            TeachPage(heading: "Yaz",
                      body: "Her işlemden sonra üç satır: neden girdim, nerede çıkacağım, kuralı bozdum mu. Haftada bir, yirmi işlemi oku. Kendini kandırmadığın tek yer orasıdır.",
                      aside: "Yazılmayan işlem, yaşanmamış sayılır — bir daha da öğretmez.")
        ], questions: [
            Q("u8l2a", "İşlem günlüğü ne işe yarar?", ["Broker ister", "Kendi hatalarının örneğini biriktirir", "Spread’i düşürür", "Kaldıracı artırır"], 1, "Hafıza yalan söyler. Kâğıt daha az.")
        ])
    ])

    // MARK: - 9
    private static let u9 = UnitPath(id: "u9", index: 9, title: "Lira ve altın", kicker: "Evin parası, evin madeni.", lessons: [
        Lesson(id: "u9l1", title: "USD/TRY’nin huyları", minutes: 7, xp: 20, pages: [
            TeachPage(heading: "Kalın spread, ince sabır",
                      body: "USD/TRY’de spread, EUR/USD’dekinin katıdır. Küçük salınımlar çoğu zaman maliyeti bile karşılamaz. Burada scalp değil, rejim okunur: risk iştahı, TCMB, küresel dolar.",
                      aside: "Dar pip’li alışkanlığı buraya taşıma."),
            TeachPage(heading: "Boşluk ve gece",
                      body: "Hafta sonu siyasi haber, pazartesi açılışında boşluk bırakır. Cuma akşamı şişkin pozisyon, pazartesi sabahı başka fiyattan uyanır.",
                      aside: "Haftayı açık geçirmek, bir görüştür. Unutkanlık değil.")
        ], questions: [
            Q("u9l1a", "USD/TRY’de neden sık scalp zor?", ["Çünkü parite kapalıdır", "Spread ve kayma maliyeti ince hareketi yer", "Çünkü RSI yok", "Çünkü altın bağlıdır"], 1, "Maliyet, küçük dalgayı yutar."),
            Q("u9l1b", "Cuma akşamı şişkin USD/TRY pozisyonunun riski?", ["Swap’ın sıfır olması", "Hafta sonu haberinin boşluk bırakması", "Pip’in değişmesi", "Seansın 24 saat kapanması"], 1, "Piyasa kapalıyken dünya kapanmaz.")
        ]),
        Lesson(id: "u9l2", title: "Altın", minutes: 6, xp: 18, pages: [
            TeachPage(heading: "Doların ayna tersi değil",
                      body: "Altın çoğu zaman reel faiz ve risk ile konuşur. Dolar güçlenirken düşebilir, jeopolitikte ikisi birden yükselebilir. Tek korelasyon ezberi yetmez.",
                      aside: "Ons, gram değil. Hesabın dolar cinsindendir."),
            TeachPage(heading: "Hareket",
                      body: "Altının pip değeri, aynı lotta EUR/USD’den farklıdır. 0.10 lot altın, birçok hesapta 0.10 lot eurodan daha geniştir. Lot ezberini buraya taşıma, R’yi taşı.",
                      aside: "Aynı lot, aynı risk değildir.")
        ], questions: [
            Q("u9l2a", "Altın her zaman doların tersi midir?", ["Evet", "Hayır, risk ve reel faiz bozar", "Sadece salı", "Sadece Tokyo’da"], 1, "İki varlık, tek hikâye değildir."),
            Q("u9l2b", "Neden altındaki 0.10 lot, eurodaki 0.10 lottan farklı hissedilir?", ["Renk farklıdır", "Sözleşme ve volatilite farklıdır, dolar riski değişir", "Spread yasaktır", "Pip yoktur"], 1, "Alet aynı, ağırlık farklı.")
        ])
    ])

    // MARK: - 10
    private static let u10 = UnitPath(id: "u10", index: 10, title: "Demo’dan sonra", kicker: "Kağıt kâr, kanlı kâr değildir.", lessons: [
        Lesson(id: "u10l1", title: "Demo’nun yalanı", minutes: 6, xp: 18, pages: [
            TeachPage(heading: "Parasız cesaret",
                      body: "Demo’da el titremez. O yüzden demo’da da gerçek kuralı uygula: %1, günlük tavan, işlem günlüğü. Demo’yu kumarhane jetonu gibi kullanırsan hiçbir şey öğretmez.",
                      aside: "On bin dolarlık kâğıt kâr, bir karakter belgesi değildir."),
            TeachPage(heading: "Geçiş",
                      body: "Yirmi işlem, yazılmış günlük, en az bir ay, drawdown’u bilinen bir yöntem. Sonra gerçek para — ve lotu utanç verecek kadar küçük tut. İlk ayın işi para kazanmak değil, titreyen eli tanımaktır.",
                      aside: "Küçük gerçek lot, büyük demo lottan daha öğreticidir.")
        ], questions: [
            Q("u10l1a", "Demo hesabı ne zaman işe yarar?", ["Lotu şişirince", "Gerçek kural aynı uygulanınca", "Kaldıraç 1:1000 olunca", "Sinyal kopyalayınca"], 1, "Kuralsız demo, kuralsız oyundur."),
            Q("u10l1b", "İlk gerçek para ayının hedefi ne olmalı?", ["Hesabı ikiye katlamak", "Titreyen elle kuralı tutturmak", "Her habere girmek", "Arkadaşlara sinyal atmak"], 1, "Karakter, kârdan önce gelir.")
        ]),
        Lesson(id: "u10l2", title: "Aracı ve vaat", minutes: 6, xp: 18, pages: [
            TeachPage(heading: "Lisans",
                      body: "Para yatıracağın gün, şirketin hangi ülkede lisanslı olduğuna bak. Düzenlenmemiş ‘yüzde 95 kazandırıyoruz’ masası, senin karşı tarafın olmayı çok ister.",
                      aside: "Getiri vaadi, ürün değil kırmızı bayraktır."),
            TeachPage(heading: "Bu uygulama",
                      body: "Orsa bir aracı kurum değildir. Emirlerin buradan gerçek piyasaya gitmez. Eğitim ve kâğıt masasıdır. Kimse senin yerine işlem açmaz, kimse kâr vaat etmez.",
                      aside: "Sana dostça duran her ekran, dost değildir.")
        ], questions: [
            Q("u10l2a", "‘Aylık %20 garanti’ vaadi neye işaret eder?", ["Güçlü sisteme", "Kırmızı bayrağa", "İyi spread’e", "Resmi lisansa"], 1, "Piyasada garanti, tezgâhtadır."),
            Q("u10l2b", "Orsa nedir?", ["Aracı kurum", "Sinyal satıcısı", "Eğitim ve demo masası", "Fon yöneticisi"], 2, "Emirlerin buradan piyasaya gitmez.")
        ]),
        Lesson(id: "u10l3", title: "Kapanış konuşması", minutes: 5, xp: 20, pages: [
            TeachPage(heading: "Meslek gibi",
                      body: "Günde üç işlem yeter. Haftada bir gün tatil. Ayda bir, yöntemi gözden geçir. Para, sık işlemden değil, az ve tekrarlanan doğru işten birikir — birikirse.",
                      aside: "Çoğu bireysel hesap eksiyle kapanır. Bunu inkâr eden eğitim, eğitim değildir."),
            TeachPage(heading: "Yarın",
                      body: "Yarın bir birim daha. Sonra demo’da tek parite, tek rejim. EUR/USD ve Londra saati yeter. Her şeyi aynı anda öğrenmek, hiçbirini öğrenmemektir.",
                      aside: "Orsa, rüzgâra karşı gidilen yöndür. Acele değil, açı.")
        ], questions: [
            Q("u10l3a", "İlk odak için en sade seçim hangisidir?", ["On iki parite birden", "Tek parite, tek seans, yazılan kural", "Sadece sinyal", "Sadece altın ve Bitcoin"], 1, "Daralt, tekrarla."),
            Q("u10l3b", "Bireysel hesapların çoğu neden eksiye düşer?", ["Pip yanlış hesaplanır", "Kaldıraç, kural yokluğu ve psikoloji", "Grafik çizilmez", "Haber yoktur"], 1, "Alet çok, bekçi yok.")
        ])
    ])
}

private func Q(_ id: String, _ prompt: String, _ choices: [String], _ answer: Int, _ explain: String) -> Question {
    Question(id: id, prompt: prompt, choices: choices, answer: answer, explain: explain)
}
