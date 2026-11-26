// 1. KÜTÜPHANELER (PACKAGES)
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';

// SUNUCU ADRESİ (Sunucu yayına alınınca sadece buradaki IP/Port güncellenecek)
const String baseUrl = 'http://213.142.151.19/api/api';

final ValueNotifier<ThemeMode> temaBildiricisi = ValueNotifier(ThemeMode.light);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();  
  final bool isDarkMode = prefs.getBool('isDarkMode') ?? false;

  temaBildiricisi.value = isDarkMode ? ThemeMode.dark : ThemeMode.light;

  runApp(const QRUygulamasi());
}

// 2. UYGULAMANIN KÖK WIDGET'I
class QRUygulamasi extends StatelessWidget {
  const QRUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaBildiricisi,
      builder: (context, guncelTema, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'KTÜN Mobil',
          themeMode: guncelTema,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: const Color(0xFFC62828),
            scaffoldBackgroundColor: const Color(0xFFF3F4F6),
            cardColor: Colors.white,
            useMaterial3: true,
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: const Color(0xFFE53935),
            scaffoldBackgroundColor: const Color(0xFF121212),
            cardColor: const Color(0xFF1E1E1E),
            useMaterial3: true,
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
          ),
          home: const AnimasyonluBaslangicEkrani(),
        );
      },
    );
  }
}

// ---------------------------------------------------------
// ANIMASYONLU BAŞLANGIÇ EKRANI
// ---------------------------------------------------------
class AnimasyonluBaslangicEkrani extends StatefulWidget {
  const AnimasyonluBaslangicEkrani({super.key});

  @override
  State<AnimasyonluBaslangicEkrani> createState() => _AnimasyonluBaslangicEkraniState();
}

class _AnimasyonluBaslangicEkraniState extends State<AnimasyonluBaslangicEkrani> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2500));
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6, curve: Curves.easeIn)));
    _controller.forward();

    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const GirisEkrani(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _opacityAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/logo.png', height: 160),
                    const SizedBox(height: 24),
                    Text('KONYA TEKNİK ÜNİVERSİTESİ', textAlign: TextAlign.center, style: GoogleFonts.cinzel(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFFC62828))),
                    const SizedBox(height: 8),
                    Text('Gelişimin Öncüsü', style: GoogleFonts.lato(fontSize: 16, color: isDark ? Colors.white70 : Colors.grey.shade600, letterSpacing: 2.0, fontWeight: FontWeight.w400)),
                    const SizedBox(height: 48),
                    const CircularProgressIndicator(color: Color(0xFFC62828)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// VERİ MODELLERİ (OOP)
// ---------------------------------------------------------
class Kullanici {
  final int id;
  final String adSoyad, bolum, okulNo, email, telefon;
  Kullanici({
    required this.id,
    required this.adSoyad,
    required this.bolum,
    required this.okulNo,
    required this.email,
    required this.telefon,
  });
}

class Ders {
  final String dersAdi, hocaAdi, saat, sinif;
  Ders({required this.dersAdi, required this.hocaAdi, required this.saat, required this.sinif});
}

class DevamsizlikDurumu {
  final String dersAdi;
  final int islenenDersSaati, katildiginSaat, devamsizlikSiniri;
  DevamsizlikDurumu({required this.dersAdi, required this.islenenDersSaati, required this.katildiginSaat, required this.devamsizlikSiniri});
  int get devamsizlikSuresi => islenenDersSaati - katildiginSaat;
  int get kalanHak => devamsizlikSiniri - devamsizlikSuresi;
  double get yuzde => islenenDersSaati == 0 ? 1.0 : katildiginSaat / islenenDersSaati;
}

class HaberDuyuru {
  final String baslik, tarih, kategori, resimUrl;
  HaberDuyuru({required this.baslik, required this.tarih, required this.kategori, required this.resimUrl});
}

class AkademikDers {
  final String dersAdi;
  final int akts;
  final String harfNotu;
  final String durum;
  AkademikDers({required this.dersAdi, required this.akts, required this.harfNotu, required this.durum});
}

// ---------------------------------------------------------
// AKTİF KULLANICI VE DİĞER SEKMELER İÇİN GEÇİCİ LİSTELER
// (Diğer API uç noktaları gelince buradaki listeler de API'ye bağlanacak)
// ---------------------------------------------------------
Kullanici aktifKullanici = Kullanici(
  id: 5,
  adSoyad: 'Öğrenci',
  bolum: 'Bilgisayar Programcılığı',
  okulNo: '',
  email: '',
  telefon: '-',
);

final List<Ders> apiDersListesi = [
  Ders(dersAdi: 'Açık Kaynak İşletim Sistemi', hocaAdi: 'Öğr. Gör. Mustafa Karataş', saat: '13:00 - 14:30', sinif: 'Lab 1'),
  Ders(dersAdi: 'Mobil Programlama', hocaAdi: 'Öğr. Gör. Dr. Ali Yılmaz', saat: '15:00 - 16:30', sinif: 'Lab 2'),
];

final List<DevamsizlikDurumu> apiDevamsizlikListesi = [
  DevamsizlikDurumu(dersAdi: 'Açık Kaynak İşletim Sistemi', islenenDersSaati: 28, katildiginSaat: 26, devamsizlikSiniri: 12),
  DevamsizlikDurumu(dersAdi: 'Mobil Programlama', islenenDersSaati: 28, katildiginSaat: 18, devamsizlikSiniri: 12),
];

final List<HaberDuyuru> apiHaberListesi = [
  HaberDuyuru(baslik: '2025-2026 Bahar Yarıyılı Ders Kayıtları Başladı', tarih: '10 Eki 2026', kategori: 'Duyuru', resimUrl: 'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?w=500&q=80'),
  HaberDuyuru(baslik: 'KTÜN Yapay Zeka Sempozyumu', tarih: '08 Eki 2026', kategori: 'Etkinlik', resimUrl: 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500&q=80'),
];

final List<AkademikDers> apiAkademikGecmis = [
  AkademikDers(dersAdi: 'Görsel Programlama 1', akts: 4, harfNotu: 'FF', durum: 'Kaldı (Alttan)'),
  AkademikDers(dersAdi: 'İşletmede Mesleki Eğitim', akts: 12, harfNotu: '-', durum: 'Ön Koşul Bekliyor'),
  AkademikDers(dersAdi: 'Veritabanı Yönetim Sistemleri', akts: 5, harfNotu: 'BA', durum: 'Geçti'),
  AkademikDers(dersAdi: 'İnternet Programcılığı', akts: 4, harfNotu: 'CB', durum: 'Geçti'),
];

// ---------------------------------------------------------
// GİRİŞ EKRANI (API BAĞLANTILI)
// ---------------------------------------------------------
class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final TextEditingController _okulNoController = TextEditingController();
  final TextEditingController _sifreController = TextEditingController();
  bool _yukleniyor = false;

  Future<void> _ogrenciGirisYap() async {
    String girilenNo = _okulNoController.text.trim();
    String girilenSifre = _sifreController.text.trim();

    if (girilenNo.isEmpty || girilenSifre.isEmpty) {
      _hataGoster('Lütfen okul numarası ve şifrenizi giriniz.');
      return;
    }

    setState(() => _yukleniyor = true);

    try {
      var url = Uri.parse('$baseUrl/Ogrenciler/login');
      var response = await http
          .post(
            url,
            headers: {
              "Content-Type": "application/json",
              "Accept": "*/*",
            },
            body: jsonEncode({
              "eposta": girilenNo,
              "sifreHash": girilenSifre,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final ogrenci = data is Map<String, dynamic> ? (data['ogrenci'] ?? data) : {};

        int ogrenciId = ogrenci['id'] ?? ogrenci['ogrenciId'] ?? 5;
        String adSoyad = ogrenci['adSoyad'] ?? ogrenci['ad'] ?? 'Öğrenci ($girilenNo)';
        String bolum = ogrenci['bolum'] ?? 'Bilgisayar Programcılığı';
        String email = ogrenci['eposta'] ?? girilenNo;
        String telefon = ogrenci['telefon'] ?? '-';

        aktifKullanici = Kullanici(
          id: ogrenciId,
          adSoyad: adSoyad,
          bolum: bolum,
          okulNo: girilenNo,
          email: email,
          telefon: telefon,
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('ogrenciId', ogrenciId);

        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AnaEkran()));
      } else {
        String hataMesaji = response.body.isNotEmpty ? response.body : 'Hatalı Okul Numarası veya Şifre!';
        _hataGoster(hataMesaji);
      }
    } catch (e) {
      if (mounted) {
        _hataGoster('Sunucuya bağlanılamadı. Ağ bağlantınızı kontrol edin.');
      }
    } finally {
      if (mounted) {
        setState(() => _yukleniyor = false);
      }
    }
  }

  void _hataGoster(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(mesaj, style: const TextStyle(fontWeight: FontWeight.bold))),
          ],
        ),
        backgroundColor: const Color(0xFFC62828),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _okulNoController.dispose();
    _sifreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/logo.png', height: 140),
              const SizedBox(height: 20),
              Text('Konya Teknik Üniversitesi', textAlign: TextAlign.center, style: GoogleFonts.cinzel(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFFC62828))),
              const SizedBox(height: 4),
              Text('Gelişimin Öncüsü', style: GoogleFonts.lato(fontSize: 16, color: isDark ? Colors.white70 : Colors.grey.shade500, letterSpacing: 1.5)),
              const SizedBox(height: 48),
              TextField(
                controller: _okulNoController,
                style: GoogleFonts.lato(fontSize: 16),
                decoration: InputDecoration(
                  labelText: 'Okul Numarası veya E-Posta',
                  labelStyle: GoogleFonts.lato(color: Colors.grey),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                  prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _sifreController,
                obscureText: true,
                style: GoogleFonts.lato(fontSize: 16),
                decoration: InputDecoration(
                  labelText: 'Şifre',
                  labelStyle: GoogleFonts.lato(color: Colors.grey),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                  prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 36),
              ElevatedButton(
                onPressed: _yukleniyor ? null : _ogrenciGirisYap,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 58),
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _yukleniyor
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : Text('Giriş Yap', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// ANA EKRAN (TAB BAR - 4 SEKMELİ YAPI)
// ---------------------------------------------------------
class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: isDark ? Theme.of(context).cardColor : Colors.white,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('KTÜN Mobil', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
              Text('Öğrenci Asistanı', style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.account_circle, color: Color(0xFFC62828), size: 32),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => ProfilEkrani(kullanici: aktifKullanici)));
              },
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Color(0xFFC62828),
            labelColor: Color(0xFFC62828),
            unselectedLabelColor: Colors.grey,
            labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            tabs: [
              Tab(icon: Icon(Icons.newspaper, size: 22), text: 'Duyuru'),
              Tab(icon: Icon(Icons.qr_code_scanner, size: 22), text: 'Yoklama'),
              Tab(icon: Icon(Icons.fact_check_outlined, size: 22), text: 'Devamsız'),
              Tab(icon: Icon(Icons.school, size: 22), text: 'Akademik'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            HaberDuyuruSekmesi(),
            BugunkuDerslerSekmesi(),
            DevamsizlikSekmesi(),
            AkademikDurumSekmesi(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 4. SEKME - AKADEMİK DURUM VE KREDİ TAKİBİ
// ---------------------------------------------------------
class AkademikDurumSekmesi extends StatelessWidget {
  const AkademikDurumSekmesi({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFC62828), Color(0xFF8E0000)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: Column(
            children: [
              const Text('Genel Not Ortalaması (GNO)', style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 4),
              const Text('2.45', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
              const Divider(color: Colors.white30, height: 30, thickness: 1),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildOzetBilgi('Tamamlanan', '45 AKTS'),
                  _buildOzetBilgi('Hedef', '120 AKTS'),
                  _buildOzetBilgi('Alttan', '1 Ders'),
                ],
              )
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Ders Durumları', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: apiAkademikGecmis.length,
          itemBuilder: (context, index) {
            final ders = apiAkademikGecmis[index];
            final bool kaldiMi = ders.harfNotu == 'FF';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kaldiMi ? Colors.red.withOpacity(0.5) : (isDark ? Colors.grey.shade800 : Colors.grey.shade200), width: kaldiMi ? 2 : 1),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: kaldiMi ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        ders.harfNotu,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: kaldiMi ? Colors.red : (ders.harfNotu == '-' ? Colors.grey : Colors.green),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ders.dersAdi, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                              child: Text('${ders.akts} AKTS', style: const TextStyle(color: Colors.blue, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 8),
                            Text(ders.durum, style: TextStyle(color: kaldiMi ? Colors.red : Colors.grey, fontSize: 12, fontWeight: kaldiMi ? FontWeight.bold : FontWeight.normal)),
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        )
      ],
    );
  }

  Widget _buildOzetBilgi(String baslik, String deger) {
    return Column(
      children: [
        Text(baslik, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(deger, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ---------------------------------------------------------
// DİĞER SEKMELER
// ---------------------------------------------------------
class HaberDuyuruSekmesi extends StatelessWidget {
  const HaberDuyuruSekmesi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: apiHaberListesi.length,
      itemBuilder: (context, index) {
        final haber = apiHaberListesi[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Image.network(haber.resimUrl, height: 160, width: double.infinity, fit: BoxFit.cover),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFC62828).withOpacity(0.9), borderRadius: BorderRadius.circular(20)),
                        child: Text(haber.kategori, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [const Icon(Icons.access_time, size: 14, color: Colors.grey), const SizedBox(width: 4), Text(haber.tarih, style: const TextStyle(color: Colors.grey, fontSize: 12))]),
                      const SizedBox(height: 8),
                      Text(haber.baslik, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

class BugunkuDerslerSekmesi extends StatelessWidget {
  const BugunkuDerslerSekmesi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: apiDersListesi.map((ders) => Padding(padding: const EdgeInsets.only(bottom: 12), child: DersKarti(dersModel: ders))).toList(),
    );
  }
}

// ---------------------------------------------------------
// DERS KARTI (KONUM İZNİ KONTROLÜ VE KAMERA AÇILIŞI)
// ---------------------------------------------------------
class DersKarti extends StatelessWidget {
  final Ders dersModel;
  const DersKarti({super.key, required this.dersModel});

  Future<void> _izinKontrolVeKamerayiAc(BuildContext context) async {
    LocationPermission izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
      if (izin == LocationPermission.denied) {
        if (context.mounted) {
          _hataMesajiGoster(context, 'Konum izni verilmedi. Yoklamaya katılamazsınız.');
        }
        return;
      }
    }

    if (izin == LocationPermission.deniedForever) {
      if (context.mounted) {
        _hataMesajiGoster(context, 'Konum ayarları kalıcı olarak kapalı. Ayarlardan açınız.');
      }
      return;
    }

    if (context.mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => QROkumaEkrani(ders: dersModel)));
    }
  }

  void _hataMesajiGoster(BuildContext context, String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.location_off, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(mesaj, style: const TextStyle(fontWeight: FontWeight.bold))),
          ],
        ),
        backgroundColor: Colors.red.shade800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFC62828).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.menu_book, color: Color(0xFFC62828)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dersModel.dersAdi, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(dersModel.hocaAdi, style: const TextStyle(color: Colors.grey, fontSize: 13))
                    ],
                  ),
                )
              ],
            ),
            const Divider(height: 24, thickness: 0.5),
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(dersModel.saat, style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 16),
                const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(dersModel.sinif, style: const TextStyle(fontSize: 13))
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _izinKontrolVeKamerayiAc(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Derse Katıl', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DevamsizlikSekmesi extends StatelessWidget {
  const DevamsizlikSekmesi({super.key});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: apiDevamsizlikListesi.length,
      itemBuilder: (context, index) {
        final durum = apiDevamsizlikListesi[index];
        Color barRengi = Colors.green;
        if (durum.kalanHak <= 0) {
          barRengi = Colors.red;
        } else if (durum.kalanHak <= 4) {
          barRengi = Colors.orange;
        }
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
          child: Row(
            children: [
              CircularPercentIndicator(
                radius: 36.0,
                lineWidth: 8.0,
                animation: true,
                animationDuration: 1200,
                percent: durum.yuzde,
                progressColor: barRengi,
                backgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                circularStrokeCap: CircularStrokeCap.round,
                center: Text("%${(durum.yuzde * 100).toInt()}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(durum.dersAdi, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 8),
                    Row(children: [const Icon(Icons.history_toggle_off, size: 16, color: Colors.grey), const SizedBox(width: 6), Text("İşlenen: ${durum.islenenDersSaati} Saat | Katılım: ${durum.katildiginSaat} Saat", style: const TextStyle(color: Colors.grey, fontSize: 12))]),
                    const SizedBox(height: 4),
                    Row(children: [Icon(durum.kalanHak <= 0 ? Icons.error_outline : Icons.check_circle_outline, size: 16, color: barRengi), const SizedBox(width: 6), Text(durum.kalanHak <= 0 ? "Devamsızlıktan Kaldınız!" : "Kalan Devamsızlık Hakkı: ${durum.kalanHak} Saat", style: TextStyle(color: barRengi, fontWeight: FontWeight.bold, fontSize: 12))])
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------
// QR OKUMA EKRANI (API BAĞLANTILI)
// ---------------------------------------------------------
class QROkumaEkrani extends StatefulWidget {
  final Ders ders;
  const QROkumaEkrani({super.key, required this.ders});
  @override
  State<QROkumaEkrani> createState() => _QROkumaEkraniState();
}

class _QROkumaEkraniState extends State<QROkumaEkrani> {
  bool isScanCompleted = false;

  Future<String> _cihazUuidGetir() async {
    final prefs = await SharedPreferences.getInstance();
    String? kayitliUuid = prefs.getString('cihazUUID');
    if (kayitliUuid == null) {
      kayitliUuid = 'CIHAZ_${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setString('cihazUUID', kayitliUuid);
    }
    return kayitliUuid;
  }

  Future<void> _qrOkutVeSunucuyaGonder(String qrToken) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Color(0xFFC62828))),
    );

    try {
      Position konum = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      String cihazUuid = await _cihazUuidGetir();

      var url = Uri.parse('$baseUrl/YoklamaKayitlari/qr-oku');
      var response = await http
          .post(
            url,
            headers: {
              "Content-Type": "application/json",
              "Accept": "*/*",
            },
            body: jsonEncode({
              "qrToken": qrToken,
              "ogrenciId": aktifKullanici.id,
              "cihazUUID": cihazUuid,
              "enlem": konum.latitude,
              "boylam": konum.longitude,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;
      Navigator.pop(context); // Yükleniyor dialogunu kapat

      if (response.statusCode == 200) {
        _sonucDialogGoster('Yoklama Başarılı!', '${widget.ders.dersAdi} dersi için yoklamanız kaydedildi.', true);
      } else {
        String mesaj = response.body.isNotEmpty ? response.body : 'Yoklama alınamadı.';
        _sonucDialogGoster('Yoklama Hatası', mesaj, false);
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      _sonucDialogGoster('Bağlantı Hatası', 'Konum alınamadı veya sunucuya ulaşılamadı.', false);
    }
  }

  void _sonucDialogGoster(String baslik, String mesaj, bool basarili) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(baslik, style: TextStyle(color: basarili ? Colors.green : const Color(0xFFC62828), fontWeight: FontWeight.bold)),
          content: Text(mesaj),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Dialogu kapat
                if (basarili) {
                  Navigator.pop(context); // Kamera ekranından çık
                } else {
                  setState(() => isScanCompleted = false); // Tekrar okutabilsin
                }
              },
              child: const Text('Tamam', style: TextStyle(color: Color(0xFFC62828))),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.ders.dersAdi} Yoklama', style: const TextStyle(fontSize: 16)),
        backgroundColor: isDark ? Theme.of(context).cardColor : Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFFC62828)),
      ),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (!isScanCompleted) {
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  if (barcode.rawValue != null) {
                    setState(() {
                      isScanCompleted = true;
                    });
                    _qrOkutVeSunucuyaGonder(barcode.rawValue!);
                    break;
                  }
                }
              }
            },
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 3), borderRadius: BorderRadius.circular(16)),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                  child: const Text('Kamerayı QR koda hizalayın', style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// PROFİL EKRANI VE KARANLIK TEMA ANAHTARI
// ---------------------------------------------------------
class ProfilEkrani extends StatelessWidget {
  final Kullanici kullanici;
  const ProfilEkrani({super.key, required this.kullanici});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilim'),
        backgroundColor: isDark ? Theme.of(context).cardColor : Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFFC62828)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(radius: 50, backgroundColor: Color(0xFFC62828), child: Icon(Icons.person, size: 50, color: Colors.white)),
                const SizedBox(height: 16),
                Text(kullanici.adSoyad, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text(kullanici.bolum, style: const TextStyle(color: Colors.grey, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _buildBilgiKarti(Icons.badge, 'Okul Numarası', kullanici.okulNo, context),
          _buildBilgiKarti(Icons.email, 'E-Posta', kullanici.email, context),
          _buildBilgiKarti(Icons.phone, 'Telefon', kullanici.telefon, context),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(children: [Icon(Icons.dark_mode, color: Color(0xFFC62828)), SizedBox(width: 12), Text('Karanlık Mod', style: TextStyle(fontWeight: FontWeight.bold))]),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: temaBildiricisi,
                  builder: (context, mode, child) {
                    return Switch(
                      activeColor: const Color(0xFFC62828),
                      value: mode == ThemeMode.dark,
                      onChanged: (deger) async {
                        temaBildiricisi.value = deger ? ThemeMode.dark : ThemeMode.light;
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool('isDarkMode', deger);
                      },
                    );
                  },
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBilgiKarti(IconData icon, String baslik, String deger, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFC62828)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(baslik, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 2),
              Text(deger, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }
}