import '../models/course_model.dart';
import '../models/topic_model.dart';

class PredefinedData {
  // --- Sabit Ders Tanımları ---
  static const CourseModel courseMatematik = CourseModel(
    id: 'matematik',
    name: 'Matematik',
    colorValue: 0xFF2563EB, // Blue
    iconName: 'calculate',
    targetDailyQuestions: 40,
  );

  static const CourseModel courseGeometri = CourseModel(
    id: 'geometri',
    name: 'Geometri',
    colorValue: 0xFF0284C7, // Sky Blue
    iconName: 'shapes',
    targetDailyQuestions: 25,
  );

  static const CourseModel courseTurkce = CourseModel(
    id: 'turkce',
    name: 'Türkçe',
    colorValue: 0xFFDC2626, // Red
    iconName: 'menu_book',
    targetDailyQuestions: 35,
  );

  static const CourseModel courseEdebiyat = CourseModel(
    id: 'edebiyat',
    name: 'Türk Dili ve Edebiyatı',
    colorValue: 0xFFE11D48, // Rose
    iconName: 'menu_book',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseFizik = CourseModel(
    id: 'fizik',
    name: 'Fizik',
    colorValue: 0xFF7C3AED, // Violet
    iconName: 'bolt',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseKimya = CourseModel(
    id: 'kimya',
    name: 'Kimya',
    colorValue: 0xFF059669, // Emerald
    iconName: 'science',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseBiyoloji = CourseModel(
    id: 'biyoloji',
    name: 'Biyoloji',
    colorValue: 0xFF16A34A, // Green
    iconName: 'eco',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseTarih = CourseModel(
    id: 'tarih',
    name: 'Tarih',
    colorValue: 0xFFD97706, // Amber
    iconName: 'history_edu',
    targetDailyQuestions: 25,
  );

  static const CourseModel courseCografya = CourseModel(
    id: 'cografya',
    name: 'Coğrafya',
    colorValue: 0xFF0D9488, // Teal
    iconName: 'public',
    targetDailyQuestions: 25,
  );

  static const CourseModel courseVatandaslik = CourseModel(
    id: 'vatandaslik',
    name: 'Vatandaşlık & Güncel',
    colorValue: 0xFF0891B2, // Cyan
    iconName: 'gavel',
    targetDailyQuestions: 25,
  );

  static const CourseModel courseFelsefe = CourseModel(
    id: 'felsefe',
    name: 'Felsefe & Din',
    colorValue: 0xFF9333EA, // Purple
    iconName: 'psychology',
    targetDailyQuestions: 20,
  );

  static const CourseModel courseFenBilimleri = CourseModel(
    id: 'fen_bilimleri',
    name: 'Fen Bilimleri (LGS)',
    colorValue: 0xFF059669, // Emerald
    iconName: 'science',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseInkilap = CourseModel(
    id: 'inkilap',
    name: 'T.C. İnkılap Tarihi',
    colorValue: 0xFFD97706, // Amber
    iconName: 'history_edu',
    targetDailyQuestions: 25,
  );

  static const CourseModel courseDinKulturu = CourseModel(
    id: 'din_kulturu',
    name: 'Din Kültürü',
    colorValue: 0xFF8B5CF6, // Violet
    iconName: 'auto_stories',
    targetDailyQuestions: 20,
  );

  static const CourseModel courseIngilizce = CourseModel(
    id: 'ingilizce',
    name: 'İngilizce / Yabancı Dil',
    colorValue: 0xFFEA580C, // Orange
    iconName: 'language',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseSayisalMantik = CourseModel(
    id: 'sayisal_mantik',
    name: 'Sayısal (Matematik & Mantık)',
    colorValue: 0xFF2563EB,
    iconName: 'calculate',
    targetDailyQuestions: 35,
  );

  static const CourseModel courseSozelMantik = CourseModel(
    id: 'sozel_mantik',
    name: 'Sözel (Türkçe & Mantık)',
    colorValue: 0xFFDC2626,
    iconName: 'menu_book',
    targetDailyQuestions: 35,
  );

  static const CourseModel courseHukuk = CourseModel(
    id: 'alan_hukuk',
    name: 'Hukuk',
    colorValue: 0xFF1E3A8A,
    iconName: 'gavel',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseIktisat = CourseModel(
    id: 'alan_iktisat',
    name: 'İktisat',
    colorValue: 0xFF047857,
    iconName: 'trending_up',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseMaliye = CourseModel(
    id: 'alan_maliye',
    name: 'Maliye',
    colorValue: 0xFFB45309,
    iconName: 'account_balance',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseMuhasebe = CourseModel(
    id: 'alan_muhasebe',
    name: 'Muhasebe',
    colorValue: 0xFF4338CA,
    iconName: 'receipt_long',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseKamuYonetimi = CourseModel(
    id: 'alan_kamu',
    name: 'Kamu Yönetimi',
    colorValue: 0xFF701A75,
    iconName: 'account_balance',
    targetDailyQuestions: 30,
  );

  // --- HMGS & Hukuk Dersleri ---
  static const CourseModel courseAnayasaHukuku = CourseModel(
    id: 'hmgs_anayasa',
    name: 'Anayasa Hukuku',
    colorValue: 0xFF1E3A8A,
    iconName: 'gavel',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseIdareHukuku = CourseModel(
    id: 'hmgs_idare',
    name: 'İdare Hukuku & İYUK',
    colorValue: 0xFF0369A1,
    iconName: 'account_balance',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseMedeniHukuk = CourseModel(
    id: 'hmgs_medeni',
    name: 'Medeni Hukuk',
    colorValue: 0xFF4338CA,
    iconName: 'groups',
    targetDailyQuestions: 35,
  );

  static const CourseModel courseBorclarHukuku = CourseModel(
    id: 'hmgs_borclar',
    name: 'Borçlar Hukuku',
    colorValue: 0xFF6D28D9,
    iconName: 'handshake',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseCezaHukuku = CourseModel(
    id: 'hmgs_ceza',
    name: 'Ceza & Ceza Muhakemesi',
    colorValue: 0xFFBE123C,
    iconName: 'shield',
    targetDailyQuestions: 35,
  );

  static const CourseModel courseHMK = CourseModel(
    id: 'hmgs_hmk',
    name: 'Hukuk Muhakemeleri (HMK)',
    colorValue: 0xFFB45309,
    iconName: 'balance',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseTicaretHukuku = CourseModel(
    id: 'hmgs_ticaret',
    name: 'Ticaret Hukuku',
    colorValue: 0xFF047857,
    iconName: 'store',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseIcraIflas = CourseModel(
    id: 'hmgs_icra',
    name: 'İcra ve İflas Hukuku',
    colorValue: 0xFF0F766E,
    iconName: 'gavel',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseIsHukuku = CourseModel(
    id: 'hmgs_is_sosyal',
    name: 'İş & Sosyal Güvenlik Hukuku',
    colorValue: 0xFF7C2D12,
    iconName: 'badge',
    targetDailyQuestions: 25,
  );

  static const CourseModel courseVergiHukuku = CourseModel(
    id: 'hmgs_vergi',
    name: 'Vergi Hukuku',
    colorValue: 0xFF475569,
    iconName: 'receipt_long',
    targetDailyQuestions: 25,
  );

  static const CourseModel courseAvukatlikHukuku = CourseModel(
    id: 'hmgs_avukatlik',
    name: 'Avukatlık Hukuku & Felsefesi',
    colorValue: 0xFF581C87,
    iconName: 'menu_book',
    targetDailyQuestions: 20,
  );

  // --- AGS (Milli Eğitim Akademisi Giriş Sınavı) & Eğitim Bilimleri Dersleri ---
  static const CourseModel courseEgitiminTemelleri = CourseModel(
    id: 'ags_egitim_temelleri',
    name: 'Eğitimin Temelleri',
    colorValue: 0xFF4F46E5,
    iconName: 'school',
    targetDailyQuestions: 35,
  );

  static const CourseModel courseMebMevzuat = CourseModel(
    id: 'ags_mevzuat',
    name: 'Milli Eğitim Sistemi & Mevzuat',
    colorValue: 0xFF059669,
    iconName: 'policy',
    targetDailyQuestions: 25,
  );

  static const CourseModel courseOabt = CourseModel(
    id: 'ags_oabt',
    name: 'ÖABT (Alan Bilgisi)',
    colorValue: 0xFFD97706,
    iconName: 'workspace_premium',
    targetDailyQuestions: 40,
  );

  static const CourseModel courseGelisimOgrenme = CourseModel(
    id: 'kpss_psikoloji',
    name: 'Gelişim & Öğrenme Psikolojisi',
    colorValue: 0xFF9333EA,
    iconName: 'psychology',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseOyt = CourseModel(
    id: 'kpss_oyt',
    name: 'Öğretim İlke ve Yöntemleri (ÖYT)',
    colorValue: 0xFF2563EB,
    iconName: 'auto_stories',
    targetDailyQuestions: 30,
  );

  static const CourseModel courseOlcme = CourseModel(
    id: 'kpss_olcme',
    name: 'Ölçme ve Değerlendirme',
    colorValue: 0xFF0D9488,
    iconName: 'analytics',
    targetDailyQuestions: 25,
  );

  static const CourseModel courseProgramGelistirme = CourseModel(
    id: 'kpss_program',
    name: 'Program Geliştirme & Sınıf Yönetimi',
    colorValue: 0xFFE11D48,
    iconName: 'menu_book',
    targetDailyQuestions: 25,
  );

  static const CourseModel courseRehberlik = CourseModel(
    id: 'kpss_rehberlik',
    name: 'Rehberlik ve Özel Eğitim',
    colorValue: 0xFFEA580C,
    iconName: 'support_agent',
    targetDailyQuestions: 25,
  );

  // --- TUS & DUS Tıp Dersleri ---
  static const CourseModel courseTemelTip = CourseModel(
    id: 'tus_temel',
    name: 'Temel Tıp / Sağlık Bilimleri',
    colorValue: 0xFF0284C7,
    iconName: 'biotech',
    targetDailyQuestions: 40,
  );

  static const CourseModel courseKlinikTip = CourseModel(
    id: 'tus_klinik',
    name: 'Klinik Tıp / Sağlık Bilimleri',
    colorValue: 0xFFDC2626,
    iconName: 'medical_services',
    targetDailyQuestions: 40,
  );

  /// Tüm tanımlı derslerin eksiksiz listesi
  static List<CourseModel> getAllAvailableCourses() {
    return [
      courseTurkce,
      courseMatematik,
      courseGeometri,
      courseTarih,
      courseCografya,
      courseVatandaslik,
      courseEdebiyat,
      courseFizik,
      courseKimya,
      courseBiyoloji,
      courseFelsefe,
      courseFenBilimleri,
      courseInkilap,
      courseDinKulturu,
      courseIngilizce,
      courseSayisalMantik,
      courseSozelMantik,
      courseHukuk,
      courseIktisat,
      courseMaliye,
      courseMuhasebe,
      courseKamuYonetimi,
      courseAnayasaHukuku,
      courseIdareHukuku,
      courseMedeniHukuk,
      courseBorclarHukuku,
      courseCezaHukuku,
      courseHMK,
      courseTicaretHukuku,
      courseIcraIflas,
      courseIsHukuku,
      courseVergiHukuku,
      courseAvukatlikHukuku,
      courseEgitiminTemelleri,
      courseMebMevzuat,
      courseOabt,
      courseGelisimOgrenme,
      courseOyt,
      courseOlcme,
      courseProgramGelistirme,
      courseRehberlik,
      courseTemelTip,
      courseKlinikTip,
    ];
  }

  /// Geriye uyumluluk için varsayılan dersler
  static List<CourseModel> getDefaultCourses() {
    return getAllAvailableCourses();
  }

  /// Seçilen sınava göre dersleri kısıtlayıp döndürür
  static List<CourseModel> getCoursesForExam(String examName) {
    if (examName.contains('HMGS')) {
      return [
        courseAnayasaHukuku,
        courseIdareHukuku,
        courseMedeniHukuk,
        courseBorclarHukuku,
        courseCezaHukuku,
        courseHMK,
        courseTicaretHukuku,
        courseIcraIflas,
        courseIsHukuku,
        courseVergiHukuku,
        courseAvukatlikHukuku,
      ];
    }

    if (examName.contains('AGS')) {
      return [
        courseTurkce,
        courseMatematik,
        courseTarih,
        courseCografya,
        courseEgitiminTemelleri,
        courseMebMevzuat,
      ];
    }

    if (examName.contains('İYÖS')) {
      return [
        courseAnayasaHukuku,
        courseIdareHukuku,
        courseMedeniHukuk,
        courseBorclarHukuku,
        courseHMK,
        courseCezaHukuku,
        courseVergiHukuku,
        courseIktisat,
        courseMaliye,
      ];
    }

    if (examName.contains('Eğitim Bilimleri')) {
      return [
        courseGelisimOgrenme,
        courseOyt,
        courseOlcme,
        courseProgramGelistirme,
        courseRehberlik,
      ];
    }

    if (examName.contains('ÖABT') || examName.contains('OABT')) {
      return [
        courseOabt,
      ];
    }

    if (examName.contains('EKPSS')) {
      return [
        courseTurkce,
        courseMatematik,
        courseTarih,
        courseCografya,
        courseVatandaslik,
      ];
    }

    if (examName.contains('KPSS')) {
      if (examName.contains('Alan')) {
        return [
          courseTurkce,
          courseMatematik,
          courseTarih,
          courseCografya,
          courseVatandaslik,
          courseHukuk,
          courseIktisat,
          courseMaliye,
          courseMuhasebe,
          courseKamuYonetimi,
        ];
      }
      // KPSS Genel Yetenek - Genel Kültür, Ön Lisans, Ortaöğretim (Kimya, Fizik, Biyoloji ASLA YOK!)
      return [
        courseTurkce,
        courseMatematik,
        courseGeometri,
        courseTarih,
        courseCografya,
        courseVatandaslik,
      ];
    }

    if (examName.contains('MSÜ') || examName.contains('MSU')) {
      return [
        courseTurkce,
        courseMatematik,
        courseGeometri,
        courseFizik,
        courseKimya,
        courseBiyoloji,
        courseTarih,
        courseCografya,
        courseFelsefe,
        courseDinKulturu,
      ];
    }

    // YKS Ailesi (TYT ve Alan/AYT Dersleri Tamamı)
    if (examName.contains('YKS') || examName.contains('TYT') || examName.contains('AYT')) {
      if (examName.contains('Sayısal') || examName.contains('Sayisal')) {
        return [
          courseTurkce,
          courseMatematik,
          courseGeometri,
          courseFizik,
          courseKimya,
          courseBiyoloji,
          courseTarih,
          courseCografya,
          courseFelsefe,
          courseDinKulturu,
        ];
      }
      if (examName.contains('Eşit Ağırlık') || examName.contains('Esit') || examName.contains('EA')) {
        return [
          courseTurkce,
          courseEdebiyat,
          courseMatematik,
          courseGeometri,
          courseTarih,
          courseCografya,
          courseFelsefe,
          courseDinKulturu,
          courseFizik,
          courseKimya,
          courseBiyoloji,
        ];
      }
      if (examName.contains('Sözel') || examName.contains('Sozel')) {
        return [
          courseTurkce,
          courseEdebiyat,
          courseTarih,
          courseCografya,
          courseFelsefe,
          courseDinKulturu,
          courseMatematik,
          courseGeometri,
          courseFizik,
          courseKimya,
          courseBiyoloji,
        ];
      }
      if (examName.contains('Dil') || examName.contains('YDT')) {
        return [
          courseTurkce,
          courseMatematik,
          courseGeometri,
          courseIngilizce,
          courseTarih,
          courseCografya,
          courseFelsefe,
          courseDinKulturu,
          courseFizik,
          courseKimya,
          courseBiyoloji,
        ];
      }
      // TYT Sadece
      return [
        courseTurkce,
        courseMatematik,
        courseGeometri,
        courseFizik,
        courseKimya,
        courseBiyoloji,
        courseTarih,
        courseCografya,
        courseFelsefe,
        courseDinKulturu,
      ];
    }

    if (examName.contains('YDS') || examName.contains('YÖKDİL')) {
      return [
        courseIngilizce,
      ];
    }

    if (examName.contains('LGS')) {
      return [
        courseTurkce,
        courseMatematik,
        courseFenBilimleri,
        courseInkilap,
        courseDinKulturu,
        courseIngilizce,
      ];
    }

    if (examName.contains('DGS') || examName.contains('ALES')) {
      return [
        courseSayisalMantik,
        courseMatematik,
        courseGeometri,
        courseSozelMantik,
        courseTurkce,
      ];
    }

    if (examName.contains('TUS') || examName.contains('DUS')) {
      return [
        courseTemelTip,
        courseKlinikTip,
      ];
    }

    // Genel Sınav Hazırlığı
    return getAllAvailableCourses();
  }

  // ==========================================
  // TÜRKİYE RESMİ MÜFREDAT KONU LİSTELERİ (TYT & AYT)
  // ==========================================

  // --- TYT MATEMATİK (24 Konu - Kullanıcı Görsellerinden ve ÖSYM/MEB Müfredatından) ---
  static const List<TopicModel> tytMatematikTopics = [
    TopicModel(id: 'tyt_mat_1', courseId: 'matematik', name: 'Temel Kavramlar'),
    TopicModel(id: 'tyt_mat_2', courseId: 'matematik', name: 'Sayı Basamakları'),
    TopicModel(id: 'tyt_mat_3', courseId: 'matematik', name: 'Bölme ve Bölünebilme'),
    TopicModel(id: 'tyt_mat_4', courseId: 'matematik', name: 'EBOB - EKOK'),
    TopicModel(id: 'tyt_mat_5', courseId: 'matematik', name: 'Rasyonel Sayılar'),
    TopicModel(id: 'tyt_mat_6', courseId: 'matematik', name: 'Birinci Dereceden Denklemler'),
    TopicModel(id: 'tyt_mat_7', courseId: 'matematik', name: 'Basit Eşitsizlikler'),
    TopicModel(id: 'tyt_mat_8', courseId: 'matematik', name: 'Mutlak Değer'),
    TopicModel(id: 'tyt_mat_9', courseId: 'matematik', name: 'Üslü Sayılar'),
    TopicModel(id: 'tyt_mat_10', courseId: 'matematik', name: 'Köklü Sayılar'),
    TopicModel(id: 'tyt_mat_11', courseId: 'matematik', name: 'Çarpanlara Ayırma'),
    TopicModel(id: 'tyt_mat_12', courseId: 'matematik', name: 'Oran ve Orantı'),
    TopicModel(id: 'tyt_mat_13', courseId: 'matematik', name: 'Sayı ve Kesir Problemleri'),
    TopicModel(id: 'tyt_mat_14', courseId: 'matematik', name: 'Yaş Problemleri'),
    TopicModel(id: 'tyt_mat_15', courseId: 'matematik', name: 'Hız / Hareket Problemleri'),
    TopicModel(id: 'tyt_mat_16', courseId: 'matematik', name: 'İşçi ve Havuz Problemleri'),
    TopicModel(id: 'tyt_mat_17', courseId: 'matematik', name: 'Yüzde, Kar-Zarar ve Faiz Problemleri'),
    TopicModel(id: 'tyt_mat_18', courseId: 'matematik', name: 'Karışım Problemleri'),
    TopicModel(id: 'tyt_mat_19', courseId: 'matematik', name: 'Kümeler ve Kartezyen Çarpım'),
    TopicModel(id: 'tyt_mat_20', courseId: 'matematik', name: 'Mantık'),
    TopicModel(id: 'tyt_mat_21', courseId: 'matematik', name: 'Fonksiyonlar'),
    TopicModel(id: 'tyt_mat_22', courseId: 'matematik', name: 'Polinomlar'),
    TopicModel(id: 'tyt_mat_23', courseId: 'matematik', name: 'İkinci Dereceden Denklemler'),
    TopicModel(id: 'tyt_mat_24', courseId: 'matematik', name: 'Veri ve İstatistik'),
  ];

  // --- AYT MATEMATİK (13 Konu - Kullanıcı Görsellerinden ve ÖSYM/MEB Müfredatından) ---
  static const List<TopicModel> aytMatematikTopics = [
    TopicModel(id: 'ayt_mat_1', courseId: 'matematik', name: 'Temel Kavramlar ve Sayılar'),
    TopicModel(id: 'ayt_mat_2', courseId: 'matematik', name: 'İkinci Dereceden Denklemler'),
    TopicModel(id: 'ayt_mat_3', courseId: 'matematik', name: 'Karmaşık Sayılar'),
    TopicModel(id: 'ayt_mat_4', courseId: 'matematik', name: 'İkinci Dereceden Eşitsizlikler ve Sistemleri'),
    TopicModel(id: 'ayt_mat_5', courseId: 'matematik', name: 'Parabol'),
    TopicModel(id: 'ayt_mat_6', courseId: 'matematik', name: 'Trigonometri'),
    TopicModel(id: 'ayt_mat_7', courseId: 'matematik', name: 'Logaritma'),
    TopicModel(id: 'ayt_mat_8', courseId: 'matematik', name: 'Diziler'),
    TopicModel(id: 'ayt_mat_9', courseId: 'matematik', name: 'Limit ve Süreklilik'),
    TopicModel(id: 'ayt_mat_10', courseId: 'matematik', name: 'Türev'),
    TopicModel(id: 'ayt_mat_11', courseId: 'matematik', name: 'İntegral'),
    TopicModel(id: 'ayt_mat_12', courseId: 'matematik', name: 'Permütasyon, Kombinasyon, Binom'),
    TopicModel(id: 'ayt_mat_13', courseId: 'matematik', name: 'Olasılık'),
  ];

  // --- TYT GEOMETRİ (8 Konu - Kullanıcı Görsellerinden) ---
  static const List<TopicModel> tytGeometriTopics = [
    TopicModel(id: 'tyt_geo_1', courseId: 'geometri', name: 'Üçgende Açılar'),
    TopicModel(id: 'tyt_geo_2', courseId: 'geometri', name: 'Özel Üçgenler (Dik, İkizkenar, Eşkenar)'),
    TopicModel(id: 'tyt_geo_3', courseId: 'geometri', name: 'Üçgende Alan ve Benzerlik'),
    TopicModel(id: 'tyt_geo_4', courseId: 'geometri', name: 'Açıortay, Kenarortay'),
    TopicModel(id: 'tyt_geo_5', courseId: 'geometri', name: 'Çokgenler ve Dörtgenler'),
    TopicModel(id: 'tyt_geo_6', courseId: 'geometri', name: 'Özel Dörtgenler (Yamuk, Paralelkenar, Eşkenar Dörtgen, Dikdörtgen, Kare, Deltoid)'),
    TopicModel(id: 'tyt_geo_7', courseId: 'geometri', name: 'Çember ve Daire'),
    TopicModel(id: 'tyt_geo_8', courseId: 'geometri', name: 'Katı Cisimler (Prizma, Silindir, Koni, Küre)'),
  ];

  // --- AYT GEOMETRİ (4 Konu - Kullanıcı Görsellerinden) ---
  static const List<TopicModel> aytGeometriTopics = [
    TopicModel(id: 'ayt_geo_1', courseId: 'geometri', name: 'Noktanın ve Doğrunun Analitik İncelenmesi'),
    TopicModel(id: 'ayt_geo_2', courseId: 'geometri', name: 'Çemberin Analitik İncelenmesi'),
    TopicModel(id: 'ayt_geo_3', courseId: 'geometri', name: 'Katı Cisimler (İleri Düzey)'),
    TopicModel(id: 'ayt_geo_4', courseId: 'geometri', name: 'Dönüşüm Geometrisi'),
  ];

  // --- TYT TÜRKÇE (12 Konu - Kullanıcı Görsellerinden) ---
  static const List<TopicModel> tytTurkceTopics = [
    TopicModel(id: 'tyt_tur_1', courseId: 'turkce', name: 'Sözcükte Anlam'),
    TopicModel(id: 'tyt_tur_2', courseId: 'turkce', name: 'Cümlede Anlam'),
    TopicModel(id: 'tyt_tur_3', courseId: 'turkce', name: 'Paragraf ve Anlatım Biçimleri'),
    TopicModel(id: 'tyt_tur_4', courseId: 'turkce', name: 'Ses Bilgisi'),
    TopicModel(id: 'tyt_tur_5', courseId: 'turkce', name: 'Yazım Kuralları'),
    TopicModel(id: 'tyt_tur_6', courseId: 'turkce', name: 'Noktalama İşaretleri'),
    TopicModel(id: 'tyt_tur_7', courseId: 'turkce', name: 'Sözcüğün Yapısı / Ekler'),
    TopicModel(id: 'tyt_tur_8', courseId: 'turkce', name: 'Sözcük Türleri (İsim, Sıfat, Zamir, Zarf, Edat, Bağlaç, Ünlem)'),
    TopicModel(id: 'tyt_tur_9', courseId: 'turkce', name: 'Fiiller ve Fiilimsiler'),
    TopicModel(id: 'tyt_tur_10', courseId: 'turkce', name: 'Cümlenin Ögeleri'),
    TopicModel(id: 'tyt_tur_11', courseId: 'turkce', name: 'Cümle Türleri'),
    TopicModel(id: 'tyt_tur_12', courseId: 'turkce', name: 'Anlatım Bozuklukları'),
  ];

  // --- AYT TÜRK DİLİ VE EDEBİYATI (12 Konu - Eklenen Müfredat) ---
  static const List<TopicModel> aytEdebiyatTopics = [
    TopicModel(id: 'ayt_edb_1', courseId: 'edebiyat', name: 'Güzel Sanatlar ve Edebiyat & Metin Türleri'),
    TopicModel(id: 'ayt_edb_2', courseId: 'edebiyat', name: 'Şiir Bilgisi & Edebi Sanatlar'),
    TopicModel(id: 'ayt_edb_3', courseId: 'edebiyat', name: 'İslamiyet Öncesi Türk Edebiyatı ve Geçiş Dönemi'),
    TopicModel(id: 'ayt_edb_4', courseId: 'edebiyat', name: 'Halk Edebiyatı (Anonim, Âşık, Tekke)'),
    TopicModel(id: 'ayt_edb_5', courseId: 'edebiyat', name: 'Divan Edebiyatı (Nazım, Nesir, Şairler)'),
    TopicModel(id: 'ayt_edb_6', courseId: 'edebiyat', name: 'Tanzimat Dönemi Edebiyatı'),
    TopicModel(id: 'ayt_edb_7', courseId: 'edebiyat', name: 'Servet-i Fünun ve Fecr-i Âti Edebiyatı'),
    TopicModel(id: 'ayt_edb_8', courseId: 'edebiyat', name: 'Millî Edebiyat Dönemi'),
    TopicModel(id: 'ayt_edb_9', courseId: 'edebiyat', name: 'Cumhuriyet Dönemi Türk Şiiri'),
    TopicModel(id: 'ayt_edb_10', courseId: 'edebiyat', name: 'Cumhuriyet Dönemi Roman ve Hikâyesi'),
    TopicModel(id: 'ayt_edb_11', courseId: 'edebiyat', name: 'Cumhuriyet Dönemi Tiyatrosu ve Öğretici Metinler'),
    TopicModel(id: 'ayt_edb_12', courseId: 'edebiyat', name: 'Edebî Akımlar ve Dünya Edebiyatı'),
  ];

  // --- TYT FİZİK (10 Konu - Kullanıcı Görsellerinden) ---
  static const List<TopicModel> tytFizikTopics = [
    TopicModel(id: 'tyt_fiz_1', courseId: 'fizik', name: 'Fizik Bilimine Giriş'),
    TopicModel(id: 'tyt_fiz_2', courseId: 'fizik', name: 'Madde ve Özellikleri'),
    TopicModel(id: 'tyt_fiz_3', courseId: 'fizik', name: 'Hareket ve Kuvvet'),
    TopicModel(id: 'tyt_fiz_4', courseId: 'fizik', name: 'İş, Güç ve Enerji'),
    TopicModel(id: 'tyt_fiz_5', courseId: 'fizik', name: 'Isı, Sıcaklık ve Genleşme'),
    TopicModel(id: 'tyt_fiz_6', courseId: 'fizik', name: 'Basınç ve Kaldırma Kuvveti'),
    TopicModel(id: 'tyt_fiz_7', courseId: 'fizik', name: 'Elektrik'),
    TopicModel(id: 'tyt_fiz_8', courseId: 'fizik', name: 'Manyetizma'),
    TopicModel(id: 'tyt_fiz_9', courseId: 'fizik', name: 'Dalgalar'),
    TopicModel(id: 'tyt_fiz_10', courseId: 'fizik', name: 'Optik'),
  ];

  // --- AYT FİZİK (7 Konu - Kullanıcı Görsellerinden) ---
  static const List<TopicModel> aytFizikTopics = [
    TopicModel(id: 'ayt_fiz_1', courseId: 'fizik', name: 'Kuvvet ve Hareket (Vektörler, Bağıl Hareket, Newton Yasaları, Atışlar, İtme ve Momentum)'),
    TopicModel(id: 'ayt_fiz_2', courseId: 'fizik', name: 'Elektrik ve Manyetizma (Elektriksel Alan, Potansiyel, Sığaçlar, Manyetizma, İndüksiyon, Alternatif Akım)'),
    TopicModel(id: 'ayt_fiz_3', courseId: 'fizik', name: 'Çembersel Hareket'),
    TopicModel(id: 'ayt_fiz_4', courseId: 'fizik', name: 'Basit Harmonik Hareket'),
    TopicModel(id: 'ayt_fiz_5', courseId: 'fizik', name: 'Dalga Mekaniği (Kırınım, Girişim, Doppler)'),
    TopicModel(id: 'ayt_fiz_6', courseId: 'fizik', name: 'Atom Fiziğine Giriş ve Radyoaktivite'),
    TopicModel(id: 'ayt_fiz_7', courseId: 'fizik', name: 'Modern Fizik ve Teknolojideki Uygulamaları'),
  ];

  // --- TYT KİMYA (9 Konu - Eklenen Müfredat) ---
  static const List<TopicModel> tytKimyaTopics = [
    TopicModel(id: 'tyt_kim_1', courseId: 'kimya', name: 'Kimya Disiplinleri ve Çalışma Alanları'),
    TopicModel(id: 'tyt_kim_2', courseId: 'kimya', name: 'Kimyanın Temel Kanunları ve Kimyasal Hesaplamalar'),
    TopicModel(id: 'tyt_kim_3', courseId: 'kimya', name: 'Atom Modelleri ve Periyodik Sistem'),
    TopicModel(id: 'tyt_kim_4', courseId: 'kimya', name: 'Kimyasal Türler Arası Etkileşimler'),
    TopicModel(id: 'tyt_kim_5', courseId: 'kimya', name: 'Maddenin Halleri (Katı, Sıvı, Gaz, Plazma)'),
    TopicModel(id: 'tyt_kim_6', courseId: 'kimya', name: 'Doğa ve Kimya (Su ve Çevre Kimyası)'),
    TopicModel(id: 'tyt_kim_7', courseId: 'kimya', name: 'Karışımlar ve Ayırma Teknikleri'),
    TopicModel(id: 'tyt_kim_8', courseId: 'kimya', name: 'Asitler, Bazlar ve Tuzlar'),
    TopicModel(id: 'tyt_kim_9', courseId: 'kimya', name: 'Kimya Her Yerde (Temizlik, Polimer, Kozmetik)'),
  ];

  // --- AYT KİMYA (12 Konu - Eklenen Müfredat) ---
  static const List<TopicModel> aytKimyaTopics = [
    TopicModel(id: 'ayt_kim_1', courseId: 'kimya', name: 'Modern Atom Teorisi ve Kuantum'),
    TopicModel(id: 'ayt_kim_2', courseId: 'kimya', name: 'Gazlar ve Gaz Yasaları'),
    TopicModel(id: 'ayt_kim_3', courseId: 'kimya', name: 'Sıvı Çözeltiler ve Koligatif Özellikler'),
    TopicModel(id: 'ayt_kim_4', courseId: 'kimya', name: 'Kimyasal Tepkimelerde Enerji (Entalpi)'),
    TopicModel(id: 'ayt_kim_5', courseId: 'kimya', name: 'Kimyasal Tepkimelerde Hız'),
    TopicModel(id: 'ayt_kim_6', courseId: 'kimya', name: 'Kimyasal Denge'),
    TopicModel(id: 'ayt_kim_7', courseId: 'kimya', name: 'Sulu Çözeltilerde Asit-Baz Dengesi (pH, Tampon)'),
    TopicModel(id: 'ayt_kim_8', courseId: 'kimya', name: 'Çözünürlük Dengesi (KÇÇ)'),
    TopicModel(id: 'ayt_kim_9', courseId: 'kimya', name: 'Kimya ve Elektrik (Piller, Elektroliz)'),
    TopicModel(id: 'ayt_kim_10', courseId: 'kimya', name: 'Karbon Kimyasına Giriş (Hibritleşme)'),
    TopicModel(id: 'ayt_kim_11', courseId: 'kimya', name: 'Organik Bileşikler (Hidrokarbonlar, Fonksiyonel Gruplar)'),
    TopicModel(id: 'ayt_kim_12', courseId: 'kimya', name: 'Enerji Kaynakları ve Bilimsel Gelişmeler'),
  ];

  // --- TYT BİYOLOJİ (7 Konu - Kullanıcı Görsellerinden) ---
  static const List<TopicModel> tytBiyolojiTopics = [
    TopicModel(id: 'tyt_biy_1', courseId: 'biyoloji', name: 'Yaşamın Ortak Özellikleri / Canlıların Temel Bileşenleri'),
    TopicModel(id: 'tyt_biy_2', courseId: 'biyoloji', name: 'Hücre ve Organelleri'),
    TopicModel(id: 'tyt_biy_3', courseId: 'biyoloji', name: 'Hücre Zarından Madde Geçişleri'),
    TopicModel(id: 'tyt_biy_4', courseId: 'biyoloji', name: 'Canlıların Sınıflandırılması'),
    TopicModel(id: 'tyt_biy_5', courseId: 'biyoloji', name: 'Hücre Bölünmeleri (Mitoz, Mayoz, Eşeysiz/Eşeyli Üreme)'),
    TopicModel(id: 'tyt_biy_6', courseId: 'biyoloji', name: 'Kalıtımın Genel İlkeleri'),
    TopicModel(id: 'tyt_biy_7', courseId: 'biyoloji', name: 'Ekoloji ve Çevre Sorunları'),
  ];

  // --- AYT BİYOLOJİ (15 Konu - Kullanıcı Görsellerinden) ---
  static const List<TopicModel> aytBiyolojiTopics = [
    TopicModel(id: 'ayt_biy_1', courseId: 'biyoloji', name: 'Sinir Sistemi'),
    TopicModel(id: 'ayt_biy_2', courseId: 'biyoloji', name: 'Endokrin Sistem ve Hormonlar'),
    TopicModel(id: 'ayt_biy_3', courseId: 'biyoloji', name: 'Duyu Organları'),
    TopicModel(id: 'ayt_biy_4', courseId: 'biyoloji', name: 'Destek ve Hareket Sistemi'),
    TopicModel(id: 'ayt_biy_5', courseId: 'biyoloji', name: 'Sindirim Sistemi'),
    TopicModel(id: 'ayt_biy_6', courseId: 'biyoloji', name: 'Dolaşım ve Bağışıklık Sistemi'),
    TopicModel(id: 'ayt_biy_7', courseId: 'biyoloji', name: 'Solunum Sistemi'),
    TopicModel(id: 'ayt_biy_8', courseId: 'biyoloji', name: 'Üriner Sistem (Boşaltım)'),
    TopicModel(id: 'ayt_biy_9', courseId: 'biyoloji', name: 'Üreme Sistemi ve Embriyonik Gelişim'),
    TopicModel(id: 'ayt_biy_10', courseId: 'biyoloji', name: 'Nükleik Asitler ve Protein Sentezi'),
    TopicModel(id: 'ayt_biy_11', courseId: 'biyoloji', name: 'Fotosentez ve Kemosentez'),
    TopicModel(id: 'ayt_biy_12', courseId: 'biyoloji', name: 'Hücresel Solunum'),
    TopicModel(id: 'ayt_biy_13', courseId: 'biyoloji', name: 'Bitki Biyolojisi'),
    TopicModel(id: 'ayt_biy_14', courseId: 'biyoloji', name: 'Canlılarda Evrim ve Popülasyon Genetiği'),
    TopicModel(id: 'ayt_biy_15', courseId: 'biyoloji', name: 'Ekosistem Ekolojisi'),
  ];

  // --- TARİH (TYT & AYT - Eklenen Müfredat) ---
  static const List<TopicModel> tytTarihTopics = [
    TopicModel(id: 'tyt_tar_1', courseId: 'tarih', name: 'Tarih ve Zaman'),
    TopicModel(id: 'tyt_tar_2', courseId: 'tarih', name: 'İnsanlığın İlk Dönemleri & İlk Türk Devletleri'),
    TopicModel(id: 'tyt_tar_3', courseId: 'tarih', name: 'İslam Medeniyetinin Doğuşu ve İlk Türk-İslam Devletleri'),
    TopicModel(id: 'tyt_tar_4', courseId: 'tarih', name: 'Orta Çağda Dünya ve Türkiye Selçukluları'),
    TopicModel(id: 'tyt_tar_5', courseId: 'tarih', name: 'Beylikten Devlete Osmanlı (Kuruluş ve Yükselme)'),
    TopicModel(id: 'tyt_tar_6', courseId: 'tarih', name: 'Dünya Gücü Osmanlı (1453-1595)'),
    TopicModel(id: 'tyt_tar_7', courseId: 'tarih', name: 'Osmanlı Kültür ve Medeniyeti'),
    TopicModel(id: 'tyt_tar_8', courseId: 'tarih', name: 'Değişen Dünya Dengeleri Karşısında Osmanlı (1595-1774)'),
    TopicModel(id: 'tyt_tar_9', courseId: 'tarih', name: 'Uluslararası İlişkilerde Denge Stratejisi (1774-1914)'),
    TopicModel(id: 'tyt_tar_10', courseId: 'tarih', name: 'XX. Yüzyıl Başlarında Osmanlı ve I. Dünya Savaşı'),
    TopicModel(id: 'tyt_tar_11', courseId: 'tarih', name: 'Millî Mücadele Hazırlık Dönemi'),
    TopicModel(id: 'tyt_tar_12', courseId: 'tarih', name: 'Millî Mücadele Cepheleri ve Antlaşmalar'),
    TopicModel(id: 'tyt_tar_13', courseId: 'tarih', name: 'Atatürk İlkeleri ve Türk İnkılabı'),
    TopicModel(id: 'tyt_tar_14', courseId: 'tarih', name: 'Atatürk Dönemi Türk Dış Politikası'),
    TopicModel(id: 'tyt_tar_15', courseId: 'tarih', name: 'II. Dünya Savaşı ve Sonrası'),
    TopicModel(id: 'tyt_tar_16', courseId: 'tarih', name: 'Çağdaş Türk ve Dünya Tarihi'),
  ];

  // --- COĞRAFYA (TYT & AYT - Eklenen Müfredat) ---
  static const List<TopicModel> tytCografyaTopics = [
    TopicModel(id: 'tyt_cog_1', courseId: 'cografya', name: 'Doğa ve İnsan / Harita Bilgisi'),
    TopicModel(id: 'tyt_cog_2', courseId: 'cografya', name: 'Dünya’nın Şekli ve Hareketleri'),
    TopicModel(id: 'tyt_cog_3', courseId: 'cografya', name: 'İklim Elemanları (Sıcaklık, Basınç, Rüzgar, Nem, Yağış)'),
    TopicModel(id: 'tyt_cog_4', courseId: 'cografya', name: 'Büyük İklim Tipleri ve Türkiye’nin İklimi'),
    TopicModel(id: 'tyt_cog_5', courseId: 'cografya', name: 'İç ve Dış Kuvvetler (Yerşekilleri)'),
    TopicModel(id: 'tyt_cog_6', courseId: 'cografya', name: 'Su, Toprak ve Bitki Varlığı'),
    TopicModel(id: 'tyt_cog_7', courseId: 'cografya', name: 'Nüfus, Yerleşme ve Göç'),
    TopicModel(id: 'tyt_cog_8', courseId: 'cografya', name: 'Türkiye’nin Fiziki ve Beşeri Coğrafyası'),
    TopicModel(id: 'tyt_cog_9', courseId: 'cografya', name: 'Ekonomik Faaliyetler, Tarım ve Hayvancılık'),
    TopicModel(id: 'tyt_cog_10', courseId: 'cografya', name: 'Madenler, Enerji Kaynakları ve Sanayi'),
    TopicModel(id: 'tyt_cog_11', courseId: 'cografya', name: 'Ulaşım, Ticaret ve Turizm'),
    TopicModel(id: 'tyt_cog_12', courseId: 'cografya', name: 'Doğal Afetler ve Çevre-Toplum'),
  ];

  // --- FELSEFE & DİN KÜLTÜRÜ (TYT & AYT - Eklenen Müfredat) ---
  static const List<TopicModel> tytFelsefeDinTopics = [
    TopicModel(id: 'tyt_fel_1', courseId: 'felsefe', name: 'Felsefeye Giriş ve Felsefi Düşünce'),
    TopicModel(id: 'tyt_fel_2', courseId: 'felsefe', name: 'Bilgi Felsefesi (Epistemoloji)'),
    TopicModel(id: 'tyt_fel_3', courseId: 'felsefe', name: 'Varlık Felsefesi (Ontoloji)'),
    TopicModel(id: 'tyt_fel_4', courseId: 'felsefe', name: 'Ahlak Felsefesi (Etik)'),
    TopicModel(id: 'tyt_fel_5', courseId: 'felsefe', name: 'Din ve Siyaset Felsefesi'),
    TopicModel(id: 'tyt_fel_6', courseId: 'felsefe', name: 'Sanat ve Bilim Felsefesi'),
    TopicModel(id: 'tyt_din_1', courseId: 'din_kulturu', name: 'İnanç ve İbadet Esasları (Din Kültürü)'),
    TopicModel(id: 'tyt_din_2', courseId: 'din_kulturu', name: 'Ahlak, Değerler ve Aile'),
    TopicModel(id: 'tyt_din_3', courseId: 'din_kulturu', name: 'Din, Kültür ve Medeniyet'),
    TopicModel(id: 'tyt_din_4', courseId: 'din_kulturu', name: 'Yaşayan Dünya Dinleri ve Vahiy'),
  ];

  /// Tüm derslere ait konu listesi
  static List<TopicModel> getDefaultTopics() {
    return [
      ...tytMatematikTopics,
      ...aytMatematikTopics,
      ...tytGeometriTopics,
      ...aytGeometriTopics,
      ...tytTurkceTopics,
      ...aytEdebiyatTopics,
      ...tytFizikTopics,
      ...aytFizikTopics,
      ...tytKimyaTopics,
      ...aytKimyaTopics,
      ...tytBiyolojiTopics,
      ...aytBiyolojiTopics,
      ...tytTarihTopics,
      ...tytCografyaTopics,
      ...tytFelsefeDinTopics,

      // Vatandaşlık & Güncel Bilgiler (KPSS Özel)
      const TopicModel(id: 'vat_1', courseId: 'vatandaslik', name: 'Temel Hukuk Bilgisi & Hukukun Dalları'),
      const TopicModel(id: 'vat_2', courseId: 'vatandaslik', name: 'Devlet Biçimleri ve Demokrasi'),
      const TopicModel(id: 'vat_3', courseId: 'vatandaslik', name: 'Türk Anayasa Tarihi'),
      const TopicModel(id: 'vat_4', courseId: 'vatandaslik', name: '1982 Anayasası Esasları & Temel Haklar'),
      const TopicModel(id: 'vat_5', courseId: 'vatandaslik', name: 'Yasama (TBMM Yetkileri ve Kanun Yapımı)'),
      const TopicModel(id: 'vat_6', courseId: 'vatandaslik', name: 'Yürütme (Cumhurbaşkanı ve İdare)'),
      const TopicModel(id: 'vat_7', courseId: 'vatandaslik', name: 'Yargı Organı & Yüksek Mahkemeler'),
      const TopicModel(id: 'vat_8', courseId: 'vatandaslik', name: 'İdare Hukuku ve Türkiye İdari Teşkilatı'),
      const TopicModel(id: 'vat_9', courseId: 'vatandaslik', name: 'Uluslararası Kuruluşlar ve Güncel Olaylar'),

      // Felsefe & Din
      const TopicModel(id: 'fel_1', courseId: 'felsefe', name: 'Felsefenin Alanı ve Bilgi Felsefesi'),
      const TopicModel(id: 'fel_2', courseId: 'felsefe', name: 'Varlık, Ahlak ve Sanat Felsefesi'),
      const TopicModel(id: 'fel_3', courseId: 'felsefe', name: 'Siyaset ve Din Felsefesi'),
      const TopicModel(id: 'fel_4', courseId: 'felsefe', name: 'İnanç, İbadet ve Ahlak Esasları'),

      // Fen Bilimleri (LGS)
      const TopicModel(id: 'fen_1', courseId: 'fen_bilimleri', name: 'Mevsimler ve İklim'),
      const TopicModel(id: 'fen_2', courseId: 'fen_bilimleri', name: 'DNA ve Genetik Kod'),
      const TopicModel(id: 'fen_3', courseId: 'fen_bilimleri', name: 'Basınç (Katı, Sıvı, Gaz)'),
      const TopicModel(id: 'fen_4', courseId: 'fen_bilimleri', name: 'Madde ve Endüstri (Asit-Baz, Tepkimeler)'),
      const TopicModel(id: 'fen_5', courseId: 'fen_bilimleri', name: 'Basit Makineler'),
      const TopicModel(id: 'fen_6', courseId: 'fen_bilimleri', name: 'Enerji Dönüşümleri ve Çevre Bilimi'),
      const TopicModel(id: 'fen_7', courseId: 'fen_bilimleri', name: 'Elektrik Yükleri ve Elektrik Enerjisi'),

      // İnkılap Tarihi (LGS)
      const TopicModel(id: 'ink_1', courseId: 'inkilap', name: 'Bir Kahraman Doğuyor (Mustafa Kemal)'),
      const TopicModel(id: 'ink_2', courseId: 'inkilap', name: 'Milli Uyanış: Bağımsızlık Yolunda Adımlar'),
      const TopicModel(id: 'ink_3', courseId: 'inkilap', name: 'Milli Bir Destan: Ya İstiklal Ya Ölüm'),
      const TopicModel(id: 'ink_4', courseId: 'inkilap', name: 'Atatürkçülük ve Çağdaşlaşan Türkiye'),
      const TopicModel(id: 'ink_5', courseId: 'inkilap', name: 'Demokratikleşme Çabaları & Dış Politika'),

      // Din Kültürü
      const TopicModel(id: 'din_1', courseId: 'din_kulturu', name: 'Kader İnancı'),
      const TopicModel(id: 'din_2', courseId: 'din_kulturu', name: 'Zekat ve Sadaka İbadeti'),
      const TopicModel(id: 'din_3', courseId: 'din_kulturu', name: 'Din ve Hayat'),
      const TopicModel(id: 'din_4', courseId: 'din_kulturu', name: 'Hz. Muhammed’in Örnek Ahlakı'),
      const TopicModel(id: 'din_5', courseId: 'din_kulturu', name: 'Kur’an-ı Kerim ve Özellikleri'),

      // İngilizce
      const TopicModel(id: 'ing_1', courseId: 'ingilizce', name: 'Friendship & Personal Life'),
      const TopicModel(id: 'ing_2', courseId: 'ingilizce', name: 'Teen Life & Daily Routines'),
      const TopicModel(id: 'ing_3', courseId: 'ingilizce', name: 'Communication & The Internet'),
      const TopicModel(id: 'ing_4', courseId: 'ingilizce', name: 'Tourism & Adventures'),
      const TopicModel(id: 'ing_5', courseId: 'ingilizce', name: 'Science & Environment'),
      const TopicModel(id: 'ing_6', courseId: 'ingilizce', name: 'Reading Comprehension & Vocabulary'),

      // Sayısal Mantık (DGS / ALES)
      const TopicModel(id: 'say_1', courseId: 'sayisal_mantik', name: 'Temel Matematik & Sayılar'),
      const TopicModel(id: 'say_2', courseId: 'sayisal_mantik', name: 'Problemler & Denklem Kurma'),
      const TopicModel(id: 'say_3', courseId: 'sayisal_mantik', name: 'Sayısal Mantık & Örüntüler'),
      const TopicModel(id: 'say_4', courseId: 'sayisal_mantik', name: 'Tablo ve Grafik Yorumlama'),

      // Sözel Mantık (DGS / ALES)
      const TopicModel(id: 'soz_1', courseId: 'sozel_mantik', name: 'Sözcük ve Cümlede Anlam'),
      const TopicModel(id: 'soz_2', courseId: 'sozel_mantik', name: 'Paragrafta Anlam & Akıl Yürütme'),
      const TopicModel(id: 'soz_3', courseId: 'sozel_mantik', name: 'Sözel Mantık & Tablo Sıralama'),

      // KPSS Alan
      const TopicModel(id: 'huk_1', courseId: 'alan_hukuk', name: 'Anayasa ve İdare Hukuku'),
      const TopicModel(id: 'huk_2', courseId: 'alan_hukuk', name: 'Medeni Hukuk & Borçlar Hukuku'),
      const TopicModel(id: 'huk_3', courseId: 'alan_hukuk', name: 'Ceza Hukuku & Ticaret Hukuku'),

      const TopicModel(id: 'ikt_1', courseId: 'alan_iktisat', name: 'Mikro İktisat'),
      const TopicModel(id: 'ikt_2', courseId: 'alan_iktisat', name: 'Makro İktisat & Para-Banka'),
      const TopicModel(id: 'ikt_3', courseId: 'alan_iktisat', name: 'Türkiye Ekonomisi & Uluslararası İktisat'),

      const TopicModel(id: 'mal_1', courseId: 'alan_maliye', name: 'Maliye Teorisi & Kamu Harcamaları'),
      const TopicModel(id: 'mal_2', courseId: 'alan_maliye', name: 'Kamu Gelirleri & Bütçe'),
      const TopicModel(id: 'mal_3', courseId: 'alan_maliye', name: 'Vergi Hukuku & Türk Vergi Sistemi'),

      const TopicModel(id: 'muh_1', courseId: 'alan_muhasebe', name: 'Genel Muhasebe (Finansal Muhasebe)'),
      const TopicModel(id: 'muh_2', courseId: 'alan_muhasebe', name: 'Mali Tablolar Analizi & Maliyet Muhasebesi'),

      const TopicModel(id: 'kam_1', courseId: 'alan_kamu', name: 'Siyaset Bilimi & Yönetim Bilimleri'),
      const TopicModel(id: 'kam_2', courseId: 'alan_kamu', name: 'Kentleşme ve Çevre Sorunları & Türk Siyasal Hayatı'),
    ];
  }

  /// Sınav türüne ve dersine özel resmi müfredat konularını sıralı olarak getirir.
  /// KPSS çalışan öğrenciye Trigonometri/İntegral gibi sınavında olmayan konular KESİNLİKLE gösterilmez.
  static List<TopicModel> getTopicsForExam(String examName, {String? courseId}) {
    final all = getDefaultTopics();

    // 1. KPSS (Genel Yetenek - Genel Kültür) ÖZEL MÜFREDATI
    if (examName.contains('KPSS') && !examName.contains('ÖABT')) {
      if (courseId == 'matematik') {
        return const [
          TopicModel(id: 'kpss_mat_1', courseId: 'matematik', name: 'Temel Kavramlar & Sayı Kümeleri (10 Soru Grubu)'),
          TopicModel(id: 'kpss_mat_2', courseId: 'matematik', name: 'Sayı Basamakları & Bölme-Bölünebilme'),
          TopicModel(id: 'kpss_mat_3', courseId: 'matematik', name: 'Rasyonel & Ondalık Sayılar'),
          TopicModel(id: 'kpss_mat_4', courseId: 'matematik', name: 'Basit Eşitsizlik & Mutlak Değer'),
          TopicModel(id: 'kpss_mat_5', courseId: 'matematik', name: 'Üslü & Köklü Sayılar'),
          TopicModel(id: 'kpss_mat_6', courseId: 'matematik', name: 'Çarpanlara Ayırma'),
          TopicModel(id: 'kpss_mat_7', courseId: 'matematik', name: 'Oran-Orantı Temeli'),
          TopicModel(id: 'kpss_mat_8', courseId: 'matematik', name: 'Sayı ve Kesir Problemleri (12 Soru Grubu - Belirleyici)'),
          TopicModel(id: 'kpss_mat_9', courseId: 'matematik', name: 'Yaş, Yüzde, Kâr-Zarar ve Karışım Problemleri'),
          TopicModel(id: 'kpss_mat_10', courseId: 'matematik', name: 'Hareket (Hız) ve Tablo-Grafik Problemleri'),
          TopicModel(id: 'kpss_mat_11', courseId: 'matematik', name: 'Kümeler, İşlem ve Modüler Aritmetik'),
          TopicModel(id: 'kpss_mat_12', courseId: 'matematik', name: 'Fonksiyonlar ve Olasılık'),
          TopicModel(id: 'kpss_mat_13', courseId: 'matematik', name: 'Permütasyon & Kombinasyon'),
          TopicModel(id: 'kpss_mat_14', courseId: 'matematik', name: 'Sayısal Mantık, Tablo ve Muhakeme'),
        ];
      }

      if (courseId == 'geometri') {
        // KPSS'de Geometri sadece 3 sorudur
        return const [
          TopicModel(id: 'kpss_geo_1', courseId: 'geometri', name: 'Doğruda ve Üçgende Açılar'),
          TopicModel(id: 'kpss_geo_2', courseId: 'geometri', name: 'Özel Üçgenler (Dik, İkizkenar) & Üçgende Alan'),
          TopicModel(id: 'kpss_geo_3', courseId: 'geometri', name: 'Çokgenler, Dörtgenler ve Çember'),
          TopicModel(id: 'kpss_geo_4', courseId: 'geometri', name: 'Katı Cisimler ve Analitik Geometri'),
        ];
      }

      if (courseId == 'turkce') {
        return const [
          TopicModel(id: 'kpss_tur_1', courseId: 'turkce', name: 'Paragrafta Anlam ve Yapı (18 Soru Grubu - Okuma Hızı)'),
          TopicModel(id: 'kpss_tur_2', courseId: 'turkce', name: 'Sözcükte ve Cümlede Anlam'),
          TopicModel(id: 'kpss_tur_3', courseId: 'turkce', name: 'Ses Bilgisi & Yazım Kuralları (2 Soru)'),
          TopicModel(id: 'kpss_tur_4', courseId: 'turkce', name: 'Noktalama İşaretleri (2 Soru)'),
          TopicModel(id: 'kpss_tur_5', courseId: 'turkce', name: 'Sözcük Türleri (İsim, Sıfat, Zamir, Zarf)'),
          TopicModel(id: 'kpss_tur_6', courseId: 'turkce', name: 'Cümlenin Ögeleri ve Cümle Türleri'),
          TopicModel(id: 'kpss_tur_7', courseId: 'turkce', name: 'Sözel Mantık ve Muhakeme (4 Soru - Tablo Kurma)'),
        ];
      }

      if (courseId == 'tarih') {
        return const [
          TopicModel(id: 'kpss_tar_1', courseId: 'tarih', name: 'İslamiyet Öncesi Türk Tarihi & Medeniyeti (3 Soru)'),
          TopicModel(id: 'kpss_tar_2', courseId: 'tarih', name: 'İlk Türk-İslam Devletleri ve Kültürü'),
          TopicModel(id: 'kpss_tar_3', courseId: 'tarih', name: 'Osmanlı Devleti Kuruluş ve Yükselme Dönemi'),
          TopicModel(id: 'kpss_tar_4', courseId: 'tarih', name: 'Osmanlı Kültür ve Medeniyeti (6 Soru Grubu - Devlet, Hukuk, Sanat)'),
          TopicModel(id: 'kpss_tar_5', courseId: 'tarih', name: 'Osmanlı Dağılma Dönemi ve Islahatlar'),
          TopicModel(id: 'kpss_tar_6', courseId: 'tarih', name: 'Kurtuluş Savaşı Hazırlık Dönemi (Genelgeler & Kongreler - 12 Soru Grubu)'),
          TopicModel(id: 'kpss_tar_7', courseId: 'tarih', name: 'Kurtuluş Savaşı Muharebeler ve Antlaşmalar'),
          TopicModel(id: 'kpss_tar_8', courseId: 'tarih', name: 'Atatürk İlkeleri ve İnkılap Tarihi'),
          TopicModel(id: 'kpss_tar_9', courseId: 'tarih', name: 'Çağdaş Türk ve Dünya Tarihi (3 Soru)'),
        ];
      }

      if (courseId == 'cografya') {
        return const [
          TopicModel(id: 'kpss_cog_1', courseId: 'cografya', name: 'Türkiye’nin Coğrafi Konumu ve Fiziki Özellikleri (7 Soru)'),
          TopicModel(id: 'kpss_cog_2', courseId: 'cografya', name: 'Türkiye’nin Yerşekilleri, Dağları, Ovaları ve Akarsuları'),
          TopicModel(id: 'kpss_cog_3', courseId: 'cografya', name: 'Türkiye’nin İklimi ve Bitki Örtüsü'),
          TopicModel(id: 'kpss_cog_4', courseId: 'cografya', name: 'Türkiye’nin Nüfusu, Yerleşme ve Göç Özellikleri'),
          TopicModel(id: 'kpss_cog_5', courseId: 'cografya', name: 'Türkiye’de Tarım ve Hayvancılık (11 Soru Grubu - TÜİK)'),
          TopicModel(id: 'kpss_cog_6', courseId: 'cografya', name: 'Türkiye’nin Madenleri, Enerji Kaynakları ve Sanayisi'),
          TopicModel(id: 'kpss_cog_7', courseId: 'cografya', name: 'Türkiye’de Ulaşım, Ticaret ve Turizm Coğrafyası'),
        ];
      }

      if (courseId == 'vatandaslik') {
        return const [
          TopicModel(id: 'kpss_vat_1', courseId: 'vatandaslik', name: 'Temel Hukuk Bilgisi ve Hukukun Dalları'),
          TopicModel(id: 'kpss_vat_2', courseId: 'vatandaslik', name: 'Devlet Biçimleri, Hükümet Sistemleri ve Demokrasi'),
          TopicModel(id: 'kpss_vat_3', courseId: 'vatandaslik', name: 'Türk Anayasa Tarihi ve 1982 Anayasası Esasları'),
          TopicModel(id: 'kpss_vat_4', courseId: 'vatandaslik', name: 'Yasama Organı: TBMM Görev ve Yetkileri (9 Soru Grubu)'),
          TopicModel(id: 'kpss_vat_5', courseId: 'vatandaslik', name: 'Yürütme Organı: Cumhurbaşkanı ve İdari Yapı'),
          TopicModel(id: 'kpss_vat_6', courseId: 'vatandaslik', name: 'Yargı Organı ve Yüksek Mahkemeler'),
          TopicModel(id: 'kpss_vat_7', courseId: 'vatandaslik', name: 'İdare Hukuku ve Türkiye İdari Teşkilatı'),
          TopicModel(id: 'kpss_vat_8', courseId: 'vatandaslik', name: 'Güncel Olaylar, Türkiye ve Dünya Gündemi (6 Soru)'),
        ];
      }
    }

    // 2. LGS (Liselere Geçiş Sistemi) MÜFREDATI (2026-2027 MEB)
    if (examName.contains('LGS')) {
      if (courseId == 'matematik') {
        return const [
          TopicModel(id: 'lgs_mat_1', courseId: 'matematik', name: 'Çarpanlar ve Katlar'),
          TopicModel(id: 'lgs_mat_2', courseId: 'matematik', name: 'Üslü İfadeler'),
          TopicModel(id: 'lgs_mat_3', courseId: 'matematik', name: 'Kareköklü İfadeler'),
          TopicModel(id: 'lgs_mat_4', courseId: 'matematik', name: 'Veri Analizi'),
          TopicModel(id: 'lgs_mat_5', courseId: 'matematik', name: 'Basit Olayların Olma Olasılığı'),
          TopicModel(id: 'lgs_mat_6', courseId: 'matematik', name: 'Cebirsel İfadeler ve Özdeşlikler'),
          TopicModel(id: 'lgs_mat_7', courseId: 'matematik', name: 'Doğrusal Denklemler'),
          TopicModel(id: 'lgs_mat_8', courseId: 'matematik', name: 'Eşitsizlikler'),
          TopicModel(id: 'lgs_mat_9', courseId: 'matematik', name: 'Üçgenler'),
          TopicModel(id: 'lgs_mat_10', courseId: 'matematik', name: 'Eşlik ve Benzerlik'),
          TopicModel(id: 'lgs_mat_11', courseId: 'matematik', name: 'Dönüşüm Geometrisi'),
          TopicModel(id: 'lgs_mat_12', courseId: 'matematik', name: 'Geometrik Cisimler'),
        ];
      }

      if (courseId == 'fen_bilimleri') {
        return const [
          TopicModel(id: 'lgs_fen_1', courseId: 'fen_bilimleri', name: 'Mevsimler ve İklim'),
          TopicModel(id: 'lgs_fen_2', courseId: 'fen_bilimleri', name: 'DNA ve Genetik Kod'),
          TopicModel(id: 'lgs_fen_3', courseId: 'fen_bilimleri', name: 'Basınç'),
          TopicModel(id: 'lgs_fen_4', courseId: 'fen_bilimleri', name: 'Madde ve Endüstri'),
          TopicModel(id: 'lgs_fen_5', courseId: 'fen_bilimleri', name: 'Basit Makineler'),
          TopicModel(id: 'lgs_fen_6', courseId: 'fen_bilimleri', name: 'Enerji Dönüşümleri ve Çevre Bilimi'),
          TopicModel(id: 'lgs_fen_7', courseId: 'fen_bilimleri', name: 'Elektrik Yükleri ve Elektrik Enerjisi'),
        ];
      }

      if (courseId == 'inkilap') {
        return const [
          TopicModel(id: 'lgs_ink_1', courseId: 'inkilap', name: 'Bir Kahraman Doğuyor'),
          TopicModel(id: 'lgs_ink_2', courseId: 'inkilap', name: 'Millî Uyanış: Bağımsızlık Yolunda Atılan Adımlar'),
          TopicModel(id: 'lgs_ink_3', courseId: 'inkilap', name: 'Millî Bir Destan: Ya İstiklal Ya Ölüm'),
          TopicModel(id: 'lgs_ink_4', courseId: 'inkilap', name: 'Atatürkçülük ve Çağdaşlaşan Türkiye'),
          TopicModel(id: 'lgs_ink_5', courseId: 'inkilap', name: 'Demokratikleşme Çabaları'),
          TopicModel(id: 'lgs_ink_6', courseId: 'inkilap', name: 'Atatürk Dönemi Türk Dış Politikası'),
          TopicModel(id: 'lgs_ink_7', courseId: 'inkilap', name: 'Atatürk\'ün Ölümü ve Sonrası'),
        ];
      }

      if (courseId == 'turkce') {
        return const [
          TopicModel(id: 'lgs_tur_1', courseId: 'turkce', name: 'Sözcükte Anlam'),
          TopicModel(id: 'lgs_tur_2', courseId: 'turkce', name: 'Cümlede Anlam'),
          TopicModel(id: 'lgs_tur_3', courseId: 'turkce', name: 'Paragrafta Anlam'),
          TopicModel(id: 'lgs_tur_4', courseId: 'turkce', name: 'Metin Türleri'),
          TopicModel(id: 'lgs_tur_5', courseId: 'turkce', name: 'Söz Sanatları'),
          TopicModel(id: 'lgs_tur_6', courseId: 'turkce', name: 'Fiilimsiler'),
          TopicModel(id: 'lgs_tur_7', courseId: 'turkce', name: 'Cümlenin Ögeleri'),
          TopicModel(id: 'lgs_tur_8', courseId: 'turkce', name: 'Fiilde Çatı'),
          TopicModel(id: 'lgs_tur_9', courseId: 'turkce', name: 'Cümle Türleri'),
          TopicModel(id: 'lgs_tur_10', courseId: 'turkce', name: 'Anlatım Bozuklukları'),
          TopicModel(id: 'lgs_tur_11', courseId: 'turkce', name: 'Yazım Kuralları'),
          TopicModel(id: 'lgs_tur_12', courseId: 'turkce', name: 'Noktalama İşaretleri'),
          TopicModel(id: 'lgs_tur_13', courseId: 'turkce', name: 'Görsel ve Grafik Yorumlama'),
          TopicModel(id: 'lgs_tur_14', courseId: 'turkce', name: 'Sözel Mantık ve Muhakeme'),
        ];
      }

      if (courseId == 'din_kulturu') {
        return const [
          TopicModel(id: 'lgs_din_1', courseId: 'din_kulturu', name: 'Kader İnancı'),
          TopicModel(id: 'lgs_din_2', courseId: 'din_kulturu', name: 'Zekât ve Sadaka'),
          TopicModel(id: 'lgs_din_3', courseId: 'din_kulturu', name: 'Din ve Hayat'),
          TopicModel(id: 'lgs_din_4', courseId: 'din_kulturu', name: 'Hz. Muhammed\'in Örnekliği'),
          TopicModel(id: 'lgs_din_5', courseId: 'din_kulturu', name: 'Kur\'an-ı Kerim ve Özellikleri'),
        ];
      }

      if (courseId == 'ingilizce') {
        return const [
          TopicModel(id: 'lgs_ing_1', courseId: 'ingilizce', name: 'Unit 1 – Friendship'),
          TopicModel(id: 'lgs_ing_2', courseId: 'ingilizce', name: 'Unit 2 – Teen Life'),
          TopicModel(id: 'lgs_ing_3', courseId: 'ingilizce', name: 'Unit 3 – In the Kitchen'),
          TopicModel(id: 'lgs_ing_4', courseId: 'ingilizce', name: 'Unit 4 – On the Phone'),
          TopicModel(id: 'lgs_ing_5', courseId: 'ingilizce', name: 'Unit 5 – The Internet'),
          TopicModel(id: 'lgs_ing_6', courseId: 'ingilizce', name: 'Unit 6 – Adventures'),
          TopicModel(id: 'lgs_ing_7', courseId: 'ingilizce', name: 'Unit 7 – Tourism'),
          TopicModel(id: 'lgs_ing_8', courseId: 'ingilizce', name: 'Unit 8 – Chores'),
          TopicModel(id: 'lgs_ing_9', courseId: 'ingilizce', name: 'Unit 9 – Science'),
          TopicModel(id: 'lgs_ing_10', courseId: 'ingilizce', name: 'Unit 10 – Natural Forces'),
        ];
      }
    }

    // 3. DGS & ALES MÜFREDATI
    if (examName.contains('DGS') || examName.contains('ALES')) {
      if (courseId == 'sayisal_mantik' || courseId == 'matematik') {
        return const [
          TopicModel(id: 'dgs_mat_1', courseId: 'sayisal_mantik', name: 'Temel Kavramlar & Sayılar (12 Soru Grubu)'),
          TopicModel(id: 'dgs_mat_2', courseId: 'sayisal_mantik', name: 'Bölme-Bölünebilme & EBOB-EKOK'),
          TopicModel(id: 'dgs_mat_3', courseId: 'sayisal_mantik', name: 'Rasyonel Sayılar, Eşitsizlik & Mutlak Değer'),
          TopicModel(id: 'dgs_mat_4', courseId: 'sayisal_mantik', name: 'Üslü ve Köklü Sayılar (8 Soru Grubu)'),
          TopicModel(id: 'dgs_mat_5', courseId: 'sayisal_mantik', name: 'Çarpanlara Ayırma & Özdeşlikler'),
          TopicModel(id: 'dgs_mat_6', courseId: 'sayisal_mantik', name: 'Sayı ve Kesir Problemleri (15 Soru Grubu)'),
          TopicModel(id: 'dgs_mat_7', courseId: 'sayisal_mantik', name: 'Yaş, Yüzde, Kâr-Zarar ve Karışım Problemleri'),
          TopicModel(id: 'dgs_mat_8', courseId: 'sayisal_mantik', name: 'Hız-Hareket ve Grafik-Tablo Problemleri'),
          TopicModel(id: 'dgs_mat_9', courseId: 'sayisal_mantik', name: 'Kümeler, Fonksiyonlar ve İşlem'),
          TopicModel(id: 'dgs_mat_10', courseId: 'sayisal_mantik', name: 'Permütasyon, Kombinasyon ve Olasılık'),
          TopicModel(id: 'dgs_mat_11', courseId: 'sayisal_mantik', name: 'Sayısal Mantık, Şekil Yeteneği & Örüntüler (8 Soru)'),
        ];
      }

      if (courseId == 'sozel_mantik' || courseId == 'turkce') {
        return const [
          TopicModel(id: 'dgs_tur_1', courseId: 'sozel_mantik', name: 'Sözcükte ve Cümlede Anlam, Kesin Yargı (12 Soru)'),
          TopicModel(id: 'dgs_tur_2', courseId: 'sozel_mantik', name: 'Paragrafta Anlam ve Ana Düşünce (30 Soru Grubu)'),
          TopicModel(id: 'dgs_tur_3', courseId: 'sozel_mantik', name: 'Paragrafta Yapı, Akışı Bozan Cümle & Çoklu Metinler'),
          TopicModel(id: 'dgs_tur_4', courseId: 'sozel_mantik', name: 'Sözel Mantık, Sıralama ve Akıl Yürütme (8 Soru - 2 Kurgu)'),
        ];
      }

      if (courseId == 'geometri') {
        return const [
          TopicModel(id: 'dgs_geo_1', courseId: 'geometri', name: 'Doğruda ve Üçgende Açılar (7-8 Soru Grubu)'),
          TopicModel(id: 'dgs_geo_2', courseId: 'geometri', name: 'Özel Üçgenler, Benzerlik ve Alan'),
          TopicModel(id: 'dgs_geo_3', courseId: 'geometri', name: 'Çokgenler, Dörtgenler ve Çember'),
          TopicModel(id: 'dgs_geo_4', courseId: 'geometri', name: 'Katı Cisimler ve Doğrunun Analitiği'),
        ];
      }
    }

    // 4. YKS - TYT & MSÜ MÜFREDATI (120 Soru)
    if (examName.contains('TYT') || examName.contains('MSÜ') || (examName.contains('YKS') && !examName.contains('AYT'))) {
      if (courseId == 'turkce') return tytTurkceTopics;
      if (courseId == 'matematik') return tytMatematikTopics;
      if (courseId == 'geometri') return tytGeometriTopics;
      if (courseId == 'fizik') return tytFizikTopics;
      if (courseId == 'kimya') return tytKimyaTopics;
      if (courseId == 'biyoloji') return tytBiyolojiTopics;
      if (courseId == 'tarih') return tytTarihTopics;
      if (courseId == 'cografya') return tytCografyaTopics;
      if (courseId == 'felsefe' || courseId == 'din_kulturu') return tytFelsefeDinTopics;
    }

    // 5. YKS - AYT MÜFREDATI (160 Soru Kitapçık / 80 Soru Alan)
    if (examName.contains('AYT')) {
      if (courseId == 'matematik') return aytMatematikTopics;
      if (courseId == 'geometri') return aytGeometriTopics;
      if (courseId == 'fizik') return aytFizikTopics;
      if (courseId == 'kimya') return aytKimyaTopics;
      if (courseId == 'biyoloji') return aytBiyolojiTopics;
      if (courseId == 'edebiyat' || courseId == 'turkce') return aytEdebiyatTopics;
      if (courseId == 'tarih') return tytTarihTopics;
      if (courseId == 'cografya') return tytCografyaTopics;
      if (courseId == 'felsefe' || courseId == 'din_kulturu') return tytFelsefeDinTopics;
    }

    // 6. YDS - YÖKDİL - YDT (Yabancı Dil Sınavları: 80 Soru)
    if (examName.contains('YDS') || examName.contains('YÖKDİL') || examName.contains('YDT') || examName.contains('Dil')) {
      if (courseId == 'ingilizce') {
        return const [
          TopicModel(id: 'yds_1', courseId: 'ingilizce', name: 'Kelime Bilgisi (Vocabulary - 5-6 Soru)'),
          TopicModel(id: 'yds_2', courseId: 'ingilizce', name: 'Dil Bilgisi: Tense, Modal, Passive, Clauses, Bağlaç (10 Soru)'),
          TopicModel(id: 'yds_3', courseId: 'ingilizce', name: 'Cloze Test: Boşluk Doldurma (5-10 Soru)'),
          TopicModel(id: 'yds_4', courseId: 'ingilizce', name: 'Cümle Tamamlama ve Anlam Bütünlüğü (8-11 Soru)'),
          TopicModel(id: 'yds_5', courseId: 'ingilizce', name: 'İngilizce - Türkçe / Türkçe - İngilizce Çeviri (6-12 Soru)'),
          TopicModel(id: 'yds_6', courseId: 'ingilizce', name: 'Paragraf Soruları & Okuduğunu Anlama (15-20 Soru)'),
          TopicModel(id: 'yds_7', courseId: 'ingilizce', name: 'Diyalog Tamamlama ve Duruma Uygun İfade (5 Soru)'),
          TopicModel(id: 'yds_8', courseId: 'ingilizce', name: 'Yakın Anlamlı Cümle & Yeniden İfade Etme (4-5 Soru)'),
          TopicModel(id: 'yds_9', courseId: 'ingilizce', name: 'Paragraf Tamamlama ve Akışı Bozan Cümle (8-10 Soru)'),
        ];
      }
    }

    // 7. KPSS Eğitim Bilimleri (80 Soru)
    if (examName.contains('Eğitim Bilimleri')) {
      if (courseId == 'kpss_oyt') {
        return const [TopicModel(id: 'egt_oyt_1', courseId: 'kpss_oyt', name: 'Öğretim İlke ve Yöntemleri (ÖYT - 21 Soru)')];
      }
      if (courseId == 'kpss_olcme') {
        return const [TopicModel(id: 'egt_olc_1', courseId: 'kpss_olcme', name: 'Ölçme ve Değerlendirme (12 Soru)')];
      }
      if (courseId == 'kpss_psikoloji') {
        return const [TopicModel(id: 'egt_psi_1', courseId: 'kpss_psikoloji', name: 'Gelişim Psikolojisi (10 Soru) & Öğrenme Psikolojisi (12 Soru)')];
      }
      if (courseId == 'kpss_rehberlik') {
        return const [TopicModel(id: 'egt_reh_1', courseId: 'kpss_rehberlik', name: 'Rehberlik ve Özel Eğitim (11 Soru)')];
      }
      if (courseId == 'kpss_program') {
        return const [TopicModel(id: 'egt_prg_1', courseId: 'kpss_program', name: 'Program Geliştirme (5 Soru), Sınıf Yönetimi (5 Soru), Materyal (4 Soru)')];
      }
    }

    // 8. AGS (Akademi Giriş Sınavı: 80 Soru)
    if (examName.contains('AGS')) {
      if (courseId == 'ags_egitim_temelleri') {
        return const [TopicModel(id: 'ags_egt_1', courseId: 'ags_egitim_temelleri', name: 'Eğitimin Temelleri ve Türk Milli Eğitim Sistemi (30 Soru)')];
      }
      if (courseId == 'ags_mevzuat') {
        return const [TopicModel(id: 'ags_mev_1', courseId: 'ags_mevzuat', name: 'Milli Eğitim Sistemi & İlgili Mevzuat (8 Soru)')];
      }
      if (courseId == 'turkce') {
        return const [TopicModel(id: 'ags_tur_1', courseId: 'turkce', name: 'Sözel Yetenek ve Mantıksal Akıl Yürütme (15 Soru)')];
      }
      if (courseId == 'matematik') {
        return const [TopicModel(id: 'ags_mat_1', courseId: 'matematik', name: 'Sayısal Yetenek ve Muhakeme (15 Soru)')];
      }
      if (courseId == 'tarih') {
        return const [TopicModel(id: 'ags_tar_1', courseId: 'tarih', name: 'Tarih: Türk Tarihi & Atatürk İlkeleri (6 Soru)')];
      }
      if (courseId == 'cografya') {
        return const [TopicModel(id: 'ags_cog_1', courseId: 'cografya', name: 'Türkiye Coğrafyası: Fiziki ve Beşeri (6 Soru)')];
      }
    }

    // 9. HMGS (Hukuk Mesleklerine Giriş: 120 Soru)
    if (examName.contains('HMGS')) {
      if (courseId == 'hmgs_idare') {
        return const [TopicModel(id: 'hmgs_ida_1', courseId: 'hmgs_idare', name: 'İdare Hukuku & İYUK (15 Soru)')];
      }
      if (courseId == 'hmgs_medeni') {
        return const [TopicModel(id: 'hmgs_med_1', courseId: 'hmgs_medeni', name: 'Medeni Hukuk: Kişiler, Aile, Miras, Eşya (15 Soru)')];
      }
      if (courseId == 'hmgs_ceza') {
        return const [TopicModel(id: 'hmgs_cez_1', courseId: 'hmgs_ceza', name: 'Ceza Hukuku Genel-Özel & CMK (15 Soru)')];
      }
      if (courseId == 'hmgs_anayasa') {
        return const [TopicModel(id: 'hmgs_ana_1', courseId: 'hmgs_anayasa', name: 'Anayasa Hukuku & Anayasa Yargısı (10 Soru)')];
      }
      if (courseId == 'hmgs_borclar') {
        return const [TopicModel(id: 'hmgs_bor_1', courseId: 'hmgs_borclar', name: 'Borçlar Hukuku (10 Soru)')];
      }
      if (courseId == 'hmgs_hmk') {
        return const [TopicModel(id: 'hmgs_hmk_1', courseId: 'hmgs_hmk', name: 'Hukuk Muhakemeleri Usulü - HMK (10 Soru)')];
      }
      if (courseId == 'hmgs_ticaret') {
        return const [TopicModel(id: 'hmgs_tic_1', courseId: 'hmgs_ticaret', name: 'Ticaret Hukuku (10 Soru)')];
      }
      if (courseId == 'hmgs_icra') {
        return const [TopicModel(id: 'hmgs_icr_1', courseId: 'hmgs_icra', name: 'İcra ve İflas Hukuku (10 Soru)')];
      }
      if (courseId == 'hmgs_is_sosyal') {
        return const [TopicModel(id: 'hmgs_is_1', courseId: 'hmgs_is_sosyal', name: 'İş ve Sosyal Güvenlik Hukuku (10 Soru)')];
      }
      if (courseId == 'hmgs_vergi') {
        return const [TopicModel(id: 'hmgs_vrg_1', courseId: 'hmgs_vergi', name: 'Vergi Hukuku & VUK (10 Soru)')];
      }
      if (courseId == 'hmgs_avukatlik') {
        return const [TopicModel(id: 'hmgs_avu_1', courseId: 'hmgs_avukatlik', name: 'Avukatlık Hukuku & Felsefesi (5 Soru)')];
      }
    }

    // 10. EKPSS (60 Soru)
    if (examName.contains('EKPSS')) {
      if (courseId == 'turkce') return const [TopicModel(id: 'ekpss_tur_1', courseId: 'turkce', name: 'Türkçe: Anlam, Dil Bilgisi ve Yazım (15 Soru)')];
      if (courseId == 'matematik') return const [TopicModel(id: 'ekpss_mat_1', courseId: 'matematik', name: 'Matematik: Sayılar, İşlem ve Problemler (15 Soru)')];
      if (courseId == 'tarih') return const [TopicModel(id: 'ekpss_tar_1', courseId: 'tarih', name: 'Tarih: Türk Tarihi & İnkılap Tarihi (10 Soru)')];
      if (courseId == 'cografya') return const [TopicModel(id: 'ekpss_cog_1', courseId: 'cografya', name: 'Türkiye Coğrafyası (5 Soru)')];
      if (courseId == 'vatandaslik') return const [TopicModel(id: 'ekpss_vat_1', courseId: 'vatandaslik', name: 'Temel Yurttaşlık (5 Soru) & Güncel Bilgiler (10 Soru)')];
    }

    // Belirli bir ders için filtrele veya tüm ders konularını döndür
    if (courseId != null) {
      final list = all.where((t) => t.courseId == courseId).toList();
      return list.isNotEmpty ? list : [TopicModel(id: '${courseId}_genel', courseId: courseId, name: 'Genel Konu Tekrarı ve Soru Çözümü')];
    }
    return all;
  }

  /// Ödev verme ekranı için seçilen derse ve hedef sınava göre müfredat konularını sıralı liste olarak döndürür.
  static List<TopicModel> getAssignmentTopics({
    required String courseName,
    String? targetExam,
  }) {
    final c = courseName.trim().toLowerCase();
    final e = (targetExam ?? '').toLowerCase();

    // 1. Matematik
    if (c.contains('matematik') || c == 'mat') {
      if (e.contains('lgs')) return getTopicsForExam('LGS', courseId: 'matematik');
      if (e.contains('kpss')) return getTopicsForExam('KPSS', courseId: 'matematik');
      if (e.contains('dgs') || e.contains('ales')) return getTopicsForExam('DGS', courseId: 'matematik');
      if (e.contains('ayt') && !e.contains('tyt')) return aytMatematikTopics;
      if (e.contains('tyt') && !e.contains('ayt')) return tytMatematikTopics;
      return [...tytMatematikTopics, ...aytMatematikTopics];
    }

    // 2. Geometri
    if (c.contains('geometri') || c == 'geo') {
      if (e.contains('kpss')) return getTopicsForExam('KPSS', courseId: 'geometri');
      if (e.contains('dgs') || e.contains('ales')) return getTopicsForExam('DGS', courseId: 'geometri');
      if (e.contains('ayt') && !e.contains('tyt')) return aytGeometriTopics;
      if (e.contains('tyt') && !e.contains('ayt')) return tytGeometriTopics;
      return [...tytGeometriTopics, ...aytGeometriTopics];
    }

    // 3. Türkçe
    if (c.contains('türkçe') || c.contains('turkce') || c == 'tur') {
      if (e.contains('lgs')) return getTopicsForExam('LGS', courseId: 'turkce');
      if (e.contains('kpss')) return getTopicsForExam('KPSS', courseId: 'turkce');
      if (e.contains('dgs') || e.contains('ales')) return getTopicsForExam('DGS', courseId: 'turkce');
      return tytTurkceTopics;
    }

    // 4. Türk Dili ve Edebiyatı
    if (c.contains('edebiyat') || c.contains('edb')) {
      return aytEdebiyatTopics;
    }

    // 5. Fizik
    if (c.contains('fizik') || c == 'fiz') {
      if (e.contains('ayt') && !e.contains('tyt')) return aytFizikTopics;
      if (e.contains('tyt') && !e.contains('ayt')) return tytFizikTopics;
      return [...tytFizikTopics, ...aytFizikTopics];
    }

    // 6. Kimya
    if (c.contains('kimya') || c == 'kim') {
      if (e.contains('ayt') && !e.contains('tyt')) return aytKimyaTopics;
      if (e.contains('tyt') && !e.contains('ayt')) return tytKimyaTopics;
      return [...tytKimyaTopics, ...aytKimyaTopics];
    }

    // 7. Biyoloji
    if (c.contains('biyoloji') || c.contains('biyo') || c == 'biy') {
      if (e.contains('ayt') && !e.contains('tyt')) return aytBiyolojiTopics;
      if (e.contains('tyt') && !e.contains('ayt')) return tytBiyolojiTopics;
      return [...tytBiyolojiTopics, ...aytBiyolojiTopics];
    }

    // 8. Tarih
    if (c.contains('tarih') || c == 'tar') {
      if (e.contains('lgs') || c.contains('inkılap') || c.contains('inkilap')) {
        return getTopicsForExam('LGS', courseId: 'inkilap');
      }
      if (e.contains('kpss')) return getTopicsForExam('KPSS', courseId: 'tarih');
      return tytTarihTopics;
    }

    // 9. Coğrafya
    if (c.contains('coğrafya') || c.contains('cografya') || c == 'cog') {
      if (e.contains('kpss')) return getTopicsForExam('KPSS', courseId: 'cografya');
      return tytCografyaTopics;
    }

    // 10. Felsefe & Din Kültürü
    if (c.contains('felsefe') || c.contains('din')) {
      if (e.contains('lgs')) return getTopicsForExam('LGS', courseId: 'din_kulturu');
      return tytFelsefeDinTopics;
    }

    // 11. Fen Bilimleri (LGS)
    if (c.contains('fen')) {
      return getTopicsForExam('LGS', courseId: 'fen_bilimleri');
    }

    // 12. İngilizce
    if (c.contains('ingilizce') || c.contains('dil') || c == 'ing') {
      if (e.contains('lgs')) return getTopicsForExam('LGS', courseId: 'ingilizce');
      return getTopicsForExam('YDS', courseId: 'ingilizce');
    }

    // 13. Vatandaşlık
    if (c.contains('vatandaşlık') || c.contains('vatandaslik') || c == 'vat') {
      return getTopicsForExam('KPSS', courseId: 'vatandaslik');
    }

    // 14. Eşleşmeyen veya genel dersler
    final matched = getDefaultTopics().where((t) => t.courseId == c).toList();
    if (matched.isNotEmpty) return matched;

    return const [
      TopicModel(id: 'genel_1', courseId: 'genel', name: 'Konu Özeti ve Not Çıkarma'),
      TopicModel(id: 'genel_2', courseId: 'genel', name: 'Temel Seviye Soru Çözümü (1. Aşama)'),
      TopicModel(id: 'genel_3', courseId: 'genel', name: 'Orta ve İleri Düzey Yeni Nesil Sorular'),
      TopicModel(id: 'genel_4', courseId: 'genel', name: 'Ünite Sonu Tarama ve Deneme Testi'),
      TopicModel(id: 'genel_5', courseId: 'genel', name: 'Yanlış ve Boş Soru Analizi & Video Çözümleri'),
    ];
  }

  /// Sınavdaki dersin ortalama soru ağırlığını (önem derecesini) döndürür
  static int getCourseQuestionWeight(String examName, String courseId) {
    // KPSS Soru Dağılımları (Toplam 120 Soru)
    if (examName.contains('KPSS') && !examName.contains('ÖABT')) {
      switch (courseId) {
        case 'turkce':
          return 30; // %25
        case 'matematik':
          return 27; // %22.5
        case 'tarih':
          return 27; // %22.5
        case 'cografya':
          return 18; // %15
        case 'vatandaslik':
          return 15; // %12.5 (Vatandaşlık 9 + Güncel 6)
        case 'geometri':
          return 3;  // SADECE 3 SORU! (%2.5) -> Haftada en fazla 1 blok olmalı!
        default:
          return 10;
      }
    }

    // YKS TYT Soru Dağılımları (120 Soru)
    if (examName.contains('TYT')) {
      switch (courseId) {
        case 'turkce':
          return 40;
        case 'matematik':
          return 30;
        case 'geometri':
          return 10;
        case 'fizik':
          return 7;
        case 'kimya':
          return 7;
        case 'biyoloji':
          return 6;
        case 'tarih':
          return 5;
        case 'cografya':
          return 5;
        case 'felsefe':
          return 5;
        case 'din_kulturu':
          return 5;
        default:
          return 10;
      }
    }

    // LGS Soru Dağılımları (90 Soru)
    if (examName.contains('LGS')) {
      switch (courseId) {
        case 'turkce':
        case 'matematik':
        case 'fen_bilimleri':
          return 20;
        case 'inkilap':
        case 'din_kulturu':
        case 'ingilizce':
          return 10;
        default:
          return 10;
      }
    }

    // DGS / ALES Soru Dağılımları (100 Soru)
    if (examName.contains('DGS') || examName.contains('ALES')) {
      switch (courseId) {
        case 'sozel_mantik':
        case 'turkce':
          return 50;
        case 'sayisal_mantik':
        case 'matematik':
          return 43;
        case 'geometri':
          return 7;
        default:
          return 20;
      }
    }

    // AGS Soru Dağılımları (80 Soru: %37,5 Eğitim, %18,75 Sözel, %18,75 Sayısal, %10 Mevzuat, %7,5 Tarih, %7,5 Coğrafya)
    if (examName.contains('AGS')) {
      switch (courseId) {
        case 'ags_egitim_temelleri':
          return 30; // 30 Soru (%37,5)
        case 'sozel_mantik':
        case 'turkce':
          return 15; // 15 Soru (%18,75)
        case 'sayisal_mantik':
        case 'matematik':
          return 15; // 15 Soru (%18,75)
        case 'ags_mevzuat':
          return 8;  // 8 Soru (%10)
        case 'tarih':
          return 6;  // 6 Soru Tarih (%7,5)
        case 'cografya':
          return 6;  // 6 Soru Coğrafya (%7,5)
        default:
          return 10;
      }
    }

    return 20; // Varsayılan ağırlık
  }

  /// Sınav türüne ve derse göre resmi maksimum soru sınırını döndürür
  static int getMaxQuestionsForCourse(String examName, String courseId, {String? examType}) {
    final lowerExam = examName.toLowerCase();
    final lowerCourse = courseId.toLowerCase();
    final lowerType = (examType ?? '').toLowerCase();

    // 1. EKPSS (60 Soru: GY 30 + GK 30) - KPSS'den önce kontrol edilir
    if (lowerExam.contains('ekpss')) {
      if (lowerCourse.contains('turk')) return 15;
      if (lowerCourse.contains('mat')) return 15;
      if (lowerCourse.contains('tar')) return 10;
      if (lowerCourse.contains('cog')) return 5;
      if (lowerCourse.contains('vat') || lowerCourse.contains('gunc')) return 15;
      return 15;
    }

    // 2. KPSS Eğitim Bilimleri (80 Soru)
    if (lowerExam.contains('kpss') && (lowerExam.contains('eğitim') || lowerExam.contains('egitim'))) {
      if (lowerCourse.contains('oyt')) return 21;
      if (lowerCourse.contains('olcme')) return 12;
      if (lowerCourse.contains('psikoloji') || lowerCourse.contains('gelisim') || lowerCourse.contains('ogrenme')) return 22;
      if (lowerCourse.contains('rehberlik')) return 11;
      if (lowerCourse.contains('program') || lowerCourse.contains('sinif') || lowerCourse.contains('materyal')) return 14;
      return 16;
    }

    // 3. KPSS ÖABT (75 Soru)
    if (lowerExam.contains('öabt') || lowerExam.contains('oabt')) {
      return 75;
    }

    // 4. KPSS Alan Bilgisi (P48: GY 60 + GK 60 + Her Alan Testi 40 Soru)
    if (lowerExam.contains('kpss') && lowerExam.contains('alan')) {
      if (lowerCourse.contains('turk')) return 30;
      if (lowerCourse.contains('mat')) return 30; // Alan Bilgisi'nde Geometri ayrı ders olmadığı için 30 Soru
      if (lowerCourse.contains('geo')) return 3;
      if (lowerCourse.contains('tar')) return 27;
      if (lowerCourse.contains('cog')) return 18;
      if (lowerCourse.contains('vat') || lowerCourse.contains('gunc')) return 15;
      if (lowerCourse.contains('hukuk')) return 40;
      if (lowerCourse.contains('iktisat')) return 40;
      if (lowerCourse.contains('maliye')) return 40;
      if (lowerCourse.contains('muhasebe')) return 40;
      if (lowerCourse.contains('kamu')) return 40;
      return 40;
    }

    // 4b. KPSS (GY-GK: 120 Soru: GY 60 + GK 60)
    if (lowerExam.contains('kpss')) {
      if (lowerCourse.contains('turk')) return 30;
      if (lowerCourse.contains('mat')) return 27; // 27 Soru Matematik
      if (lowerCourse.contains('geo')) return 3;  // 3 Soru Geometri (27+3 = 30; Toplam GY = 60)
      if (lowerCourse.contains('tar')) return 27; // 27 Soru Tarih
      if (lowerCourse.contains('cog')) return 18; // 18 Soru Coğrafya
      if (lowerCourse.contains('vat') || lowerCourse.contains('gunc')) return 15; // 15 Soru Vatandaşlık & Güncel (Toplam GK = 60)
      if (lowerCourse.contains('hukuk')) return 40;
      if (lowerCourse.contains('iktisat')) return 40;
      if (lowerCourse.contains('maliye')) return 40;
      if (lowerCourse.contains('muhasebe')) return 40;
      if (lowerCourse.contains('kamu')) return 40;
      return 30;
    }

    // 5. YKS (TYT, AYT, YDT, Branş Denemeleri) & MSÜ
    if (lowerExam.contains('yks') ||
        lowerExam.contains('tyt') ||
        lowerExam.contains('ayt') ||
        lowerExam.contains('msü') ||
        lowerExam.contains('msu')) {
      final isTytMode = lowerType.contains('tyt') ||
          (lowerExam.contains('tyt') && !lowerType.contains('ayt')) ||
          lowerExam.contains('msü') ||
          lowerExam.contains('msu');

      if (lowerCourse.contains('turk')) return 40;
      if (lowerCourse.contains('mat')) return 30; // 30 Matematik + 10 Geometri = 40
      if (lowerCourse.contains('geo')) return 10;
      if (lowerCourse.contains('edebiyat')) return 24;
      if (lowerCourse.contains('ing') || lowerCourse.contains('dil')) return 80;

      if (isTytMode) {
        // TYT Fen (7 Fizik + 7 Kimya + 6 Biyoloji = 20) & TYT Sosyal (Her biri 5 = 20)
        if (lowerCourse.contains('fiz')) return 7;
        if (lowerCourse.contains('kim')) return 7;
        if (lowerCourse.contains('biyo')) return 6;
        if (lowerCourse.contains('tar')) return 5;
        if (lowerCourse.contains('cog')) return 5;
        if (lowerCourse.contains('fel')) return 5;
        if (lowerCourse.contains('din')) return 5;
        return 20;
      }

      // AYT Sayısal / Eşit Ağırlık / Sözel sınırları
      if (lowerCourse.contains('fiz')) return 14;
      if (lowerCourse.contains('kim')) return 13;
      if (lowerCourse.contains('biyo')) return 13;
      if (lowerCourse.contains('tar')) return 21;
      if (lowerCourse.contains('cog')) return 17;
      if (lowerCourse.contains('fel')) return 12;
      if (lowerCourse.contains('din')) return 6;
      return 40;
    }

    // 7. LGS (90 Soru: Sözel 50 + Sayısal 40)
    if (lowerExam.contains('lgs')) {
      if (lowerCourse.contains('turk')) return 20;
      if (lowerCourse.contains('mat')) return 20;
      if (lowerCourse.contains('fen')) return 20;
      if (lowerCourse.contains('ink') || lowerCourse.contains('tar')) return 10;
      if (lowerCourse.contains('din')) return 10;
      if (lowerCourse.contains('ing') || lowerCourse.contains('dil')) return 10;
      return 20;
    }

    // 8. DGS & ALES (100 Soru: Sözel 50 + Sayısal 50)
    if (lowerExam.contains('dgs') || lowerExam.contains('ales')) {
      if (lowerCourse.contains('turk') || lowerCourse.contains('sozel')) return 50;
      if (lowerCourse.contains('mat') || lowerCourse.contains('sayisal')) return 43; // 43 mat + 7 geo = 50 Sayısal
      if (lowerCourse.contains('geo')) return 7;
      return 50;
    }

    // 9. AGS (Akademi Giriş Sınavı: 80 Soru: %37,5 Eğitim, %18,75 Sözel, %18,75 Sayısal, %10 Mevzuat, %7,5 Tarih, %7,5 Coğrafya)
    if (lowerExam.contains('ags')) {
      if (lowerCourse.contains('sozel') || lowerCourse.contains('turk')) return 15;
      if (lowerCourse.contains('sayisal') || lowerCourse.contains('mat')) return 15;
      if (lowerCourse.contains('tar')) return 6;  // 6 Soru Tarih (%7,5)
      if (lowerCourse.contains('cog')) return 6;  // 6 Soru Coğrafya (%7,5)
      if (lowerCourse.contains('egitim')) return 30; // 30 Soru Eğitimin Temelleri (%37,5)
      if (lowerCourse.contains('mevzuat')) return 8;  // 8 Soru Mevzuat (%10)
      return 15;
    }

    // 10. HMGS (Hukuk Mesleklerine Giriş Sınavı: 120 Soru)
    if (lowerExam.contains('hmgs')) {
      if (lowerCourse.contains('idare')) return 15;
      if (lowerCourse.contains('medeni')) return 15;
      if (lowerCourse.contains('ceza')) return 15;
      if (lowerCourse.contains('anayasa')) return 10;
      if (lowerCourse.contains('borclar')) return 10;
      if (lowerCourse.contains('hmk')) return 10;
      if (lowerCourse.contains('ticaret')) return 10;
      if (lowerCourse.contains('icra')) return 10;
      if (lowerCourse.contains('is_sosyal') || lowerCourse.contains('is_hukuku')) return 10;
      if (lowerCourse.contains('vergi')) return 10;
      if (lowerCourse.contains('avukatlik')) return 5;
      return 10;
    }

    // 11. Ehliyet (50 Soru)
    if (lowerExam.contains('ehliyet')) {
      if (lowerCourse.contains('trafik')) return 23;
      if (lowerCourse.contains('yardim')) return 12;
      if (lowerCourse.contains('motor') || lowerCourse.contains('arac')) return 9;
      if (lowerCourse.contains('adab')) return 6;
      return 25;
    }

    // 12. YDS / YÖKDİL / YDT (80 Soru)
    if (lowerExam.contains('yds') || lowerExam.contains('yökdil') || lowerExam.contains('ydt')) {
      return 80;
    }

    // 13. TUS (200 Soru) & DUS (120 Soru)
    if (lowerExam.contains('tus')) {
      if (lowerCourse.contains('temel')) return 100;
      if (lowerCourse.contains('klinik')) return 100;
      return 100;
    }
    if (lowerExam.contains('dus')) {
      if (lowerCourse.contains('temel')) return 40;
      if (lowerCourse.contains('klinik')) return 80;
      return 60;
    }

    return 40; // Varsayılan sınır
  }

  /// Sınav türüne göre toplam resmi soru sayısını döndürür
  static int getTotalQuestionsForExam(String examName) {
    final lower = examName.toLowerCase();
    if (lower.contains('ekpss')) return 60;
    if (lower.contains('kpss')) {
      if (lower.contains('eğitim') || lower.contains('egitim')) return 80;
      if (lower.contains('öabt') || lower.contains('oabt')) return 75;
      return 120; // GY-GK
    }
    if (lower.contains('tyt') || lower.contains('msü')) return 120;
    if (lower.contains('ayt')) return 80; // Sayısal, Sözel, EA
    if (lower.contains('yks')) {
      return 200; // TYT (120), AYT (80) veya karma denemeler için tam kapasite
    }
    if (lower.contains('lgs')) return 90;
    if (lower.contains('dgs') || lower.contains('ales')) return 100;
    if (lower.contains('ags')) return 80;
    if (lower.contains('hmgs')) return 120;
    if (lower.contains('ehliyet')) return 50;
    if (lower.contains('yds') || lower.contains('yökdil') || lower.contains('ydt')) return 80;
    if (lower.contains('tus')) return 200;
    if (lower.contains('dus')) return 120;
    return 100;
  }

  static const List<String> motivationQuotes = [
    "Bugün döktüğün her damla alın teri, yarın başarı olarak karşına çıkacak.",
    "Zorluklar, başarının değerini artıran süslerdir. Asla pes etme!",
    "Başarı, her gün tekrarlanan küçük çabaların toplamıdır.",
    "Büyük hayaller kur ve başarmaya cesaret et.",
    "Gelecek, bugünden ona hazırlananlara aittir.",
    "Şampiyonlar antrenman salonlarından değil, içlerindeki tutkudan çıkar.",
    "Yorulduğunda dinlenmeyi öğren, bırakmayı değil.",
    "Bugün yapacağın bir soru fazlası, yarın binlerce kişinin önüne geçmeni sağlayabilir.",
    "Kendine inan! Sen düşündüğünden çok daha güçlüsün.",
    "Hedefe giden yol disiplinden geçer, motivasyon gelir geçer ama disiplin kazandırır.",
  ];
}
