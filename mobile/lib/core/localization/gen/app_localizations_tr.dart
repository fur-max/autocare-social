// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'AutoCare Social';

  @override
  String get tagline => 'Aracın için bakım, topluluk ve güven.';

  @override
  String get commonContinue => 'Devam et';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonCancel => 'Vazgeç';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonEdit => 'Düzenle';

  @override
  String get commonDone => 'Tamam';

  @override
  String get commonRetry => 'Tekrar dene';

  @override
  String get commonClose => 'Kapat';

  @override
  String get commonBack => 'Geri';

  @override
  String get commonNext => 'İleri';

  @override
  String get commonSkip => 'Atla';

  @override
  String get commonSearch => 'Ara';

  @override
  String get commonClear => 'Temizle';

  @override
  String get commonApply => 'Uygula';

  @override
  String get commonAll => 'Tümü';

  @override
  String get commonOptional => 'İsteğe bağlı';

  @override
  String get commonSeeAll => 'Tümünü gör';

  @override
  String get commonLoading => 'Yükleniyor';

  @override
  String get commonYes => 'Evet';

  @override
  String get commonNo => 'Hayır';

  @override
  String get commonConfirm => 'Onayla';

  @override
  String get commonShare => 'Paylaş';

  @override
  String commonKm(String value) {
    return '$value km';
  }

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
      zero: 'bugün',
    );
    return '$_temp0';
  }

  @override
  String get commonDemoBadge => 'Demo içerik';

  @override
  String get commonOfflineBanner =>
      'Çevrimdışısın — son kaydedilen veriler gösteriliyor.';

  @override
  String get commonSaved => 'Kaydedildi';

  @override
  String get commonDeleted => 'Silindi';

  @override
  String get commonUpdated => 'Güncellendi';

  @override
  String get errorNetwork =>
      'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.';

  @override
  String get errorTimeout => 'Sunucu zamanında yanıt vermedi. Tekrar dene.';

  @override
  String get errorUnauthenticated =>
      'Oturumun sona erdi. Lütfen tekrar giriş yap.';

  @override
  String get errorForbidden => 'Bu işlem için yetkin yok.';

  @override
  String get errorRestricted =>
      'Hesabın topluluk paylaşımlarına geçici olarak kapatıldı.';

  @override
  String get errorNotFound => 'Aradığın içerik bulunamadı ya da kaldırıldı.';

  @override
  String get errorValidation => 'Bazı alanlar hatalı. Lütfen kontrol et.';

  @override
  String get errorConflict => 'Bu işlem mevcut verilerle çakışıyor.';

  @override
  String get errorRateLimited =>
      'Çok fazla istek gönderdin. Biraz bekleyip tekrar dene.';

  @override
  String get errorTooLarge => 'Dosya çok büyük (en fazla 5 MB).';

  @override
  String get errorUnsupportedFile => 'Bu dosya türü desteklenmiyor.';

  @override
  String get errorServer => 'Sunucuda bir sorun oluştu. Birazdan tekrar dene.';

  @override
  String get errorEmailExists => 'Bu e-posta adresiyle zaten bir hesap var.';

  @override
  String get errorInvalidCredentials => 'E-posta veya şifre hatalı.';

  @override
  String get errorWeakPassword => 'Şifre çok zayıf.';

  @override
  String get errorTooManyAttempts =>
      'Çok fazla deneme yapıldı. Bir süre sonra tekrar dene.';

  @override
  String get errorUserDisabled => 'Bu hesap devre dışı bırakılmış.';

  @override
  String get errorEmailNotVerified =>
      'Toplulukta paylaşım yapmak için e-posta adresini doğrulamalısın.';

  @override
  String get errorUnknown => 'Beklenmeyen bir hata oluştu.';

  @override
  String get errorUsernameTaken => 'Bu kullanıcı adı alınmış.';

  @override
  String get errorDuplicateRecord =>
      'Aynı gün, aynı kilometre ve kategoride bir kayıt zaten var.';

  @override
  String get errorFutureDate => 'Bakım tarihi gelecekte olamaz.';

  @override
  String errorMileageInconsistent(String current) {
    return 'Bu tarihteki kilometre, daha sonra girilen kilometreden ($current km) yüksek olamaz.';
  }

  @override
  String errorMileageDecrease(String current) {
    return 'Yeni değer mevcut kilometreden ($current km) düşük.';
  }

  @override
  String get stateEmptyTitle => 'Burada henüz bir şey yok';

  @override
  String get stateErrorTitle => 'Bir şeyler ters gitti';

  @override
  String get splashLoading => 'Garajın hazırlanıyor';

  @override
  String get onboarding1Title => 'Aracının tüm bakım geçmişi cebinde.';

  @override
  String get onboarding1Body =>
      'Yağdan lastiğe, muayeneden faturaya kadar her işlemi tek bir zaman çizelgesinde sakla.';

  @override
  String get onboarding2Title => 'Yaklaşan bakımlarını zamanında öğren.';

  @override
  String get onboarding2Body =>
      'Kilometre ve tarih birlikte izlenir; belirlediğin aralıklar dolmadan haberin olur.';

  @override
  String get onboarding3Title =>
      'Benzer araç sahiplerinin deneyimlerinden yararlan.';

  @override
  String get onboarding3Body =>
      'Aynı model ve benzer kilometredeki sürücülerin yaşadığı sorunları ve çözümlerini gör.';

  @override
  String get onboardingStart => 'Başla';

  @override
  String get authWelcomeBack => 'Tekrar hoş geldin';

  @override
  String get authLoginSubtitle =>
      'Garajına ve topluluğa erişmek için giriş yap.';

  @override
  String get authEmail => 'E-posta';

  @override
  String get authPassword => 'Şifre';

  @override
  String get authPasswordRepeat => 'Şifre tekrar';

  @override
  String get authLogin => 'Giriş yap';

  @override
  String get authNoAccount => 'Hesabın yok mu?';

  @override
  String get authCreateAccount => 'Hesap oluştur';

  @override
  String get authHaveAccount => 'Zaten hesabın var mı?';

  @override
  String get authForgotPassword => 'Şifremi unuttum';

  @override
  String get authRegisterTitle => 'Hesabını oluştur';

  @override
  String get authRegisterSubtitle =>
      'Bir dakikadan kısa sürer. Şifren yalnızca Firebase Authentication tarafından saklanır.';

  @override
  String get authFirstName => 'Ad';

  @override
  String get authLastName => 'Soyad';

  @override
  String get authUsername => 'Kullanıcı adı';

  @override
  String get authUsernameHelp => '3–20 karakter: küçük harf, rakam, _ veya .';

  @override
  String get authUsernameAvailable => 'Kullanılabilir';

  @override
  String get authAcceptTerms =>
      'Kullanıcı sözleşmesini okudum ve kabul ediyorum.';

  @override
  String get authAcceptPrivacy => 'Gizlilik bilgilendirmesini okudum.';

  @override
  String get authRead => 'Oku';

  @override
  String get authPasswordRules => 'En az 8 karakter, bir harf ve bir rakam.';

  @override
  String get authResetTitle => 'Şifreni sıfırla';

  @override
  String get authResetSubtitle =>
      'Hesabına bağlı e-posta adresini yaz, sıfırlama bağlantısını gönderelim.';

  @override
  String get authResetSend => 'Bağlantıyı gönder';

  @override
  String get authResetSent =>
      'Bu adrese kayıtlı bir hesap varsa sıfırlama bağlantısı gönderildi.';

  @override
  String get authVerifyTitle => 'E-postanı doğrula';

  @override
  String authVerifyBody(String email) {
    return '$email adresine bir doğrulama bağlantısı gönderdik. Bağlantıya tıkladıktan sonra aşağıdan kontrol et.';
  }

  @override
  String get authVerifyCheck => 'Doğruladım';

  @override
  String get authVerifyResend => 'Bağlantıyı tekrar gönder';

  @override
  String get authVerifyResent => 'Doğrulama bağlantısı tekrar gönderildi.';

  @override
  String get authVerifyLater => 'Daha sonra';

  @override
  String get authVerifyNotYet => 'Henüz doğrulanmamış görünüyor.';

  @override
  String get authVerifyDone => 'E-posta adresin doğrulandı.';

  @override
  String get authVerifyEmulatorHint =>
      'Geliştirme modu: doğrulama bağlantısı Firebase Emulator arayüzünde/loglarında görünür.';

  @override
  String get authProfileSetupTitle => 'Profilini tamamla';

  @override
  String get authProfileSetupSubtitle =>
      'Hesabın oluşturuldu. Toplulukta görünecek bilgileri belirle.';

  @override
  String get authSignOut => 'Çıkış yap';

  @override
  String get authSignOutConfirm => 'Bu cihazda oturumun kapatılacak.';

  @override
  String get validationRequired => 'Bu alan zorunlu.';

  @override
  String get validationEmail => 'Geçerli bir e-posta adresi gir.';

  @override
  String get validationPasswordShort => 'En az 8 karakter olmalı.';

  @override
  String get validationPasswordWeak => 'En az bir harf ve bir rakam içermeli.';

  @override
  String get validationPasswordMismatch => 'Şifreler eşleşmiyor.';

  @override
  String get validationUsername =>
      '3–20 karakter; küçük harf, rakam, _ veya . kullan.';

  @override
  String get validationNumber => 'Geçerli bir sayı gir.';

  @override
  String get validationMileageRange => '0 ile 2.000.000 arasında olmalı.';

  @override
  String validationMinLength(int min) {
    return 'En az $min karakter olmalı.';
  }

  @override
  String get validationConsent => 'Devam etmek için onay vermelisin.';

  @override
  String validationYear(int min, int max) {
    return '$min–$max arasında bir yıl gir.';
  }

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navGarage => 'Garajım';

  @override
  String get navCommunity => 'Topluluk';

  @override
  String get navNotifications => 'Bildirimler';

  @override
  String get navProfile => 'Profil';

  @override
  String homeGreetingMorning(String name) {
    return 'Günaydın, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'İyi günler, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'İyi akşamlar, $name';
  }

  @override
  String homeMileageUpdated(String when) {
    return '$when güncellendi';
  }

  @override
  String get homeTrackingScore => 'Bakım takibi';

  @override
  String get homeTrackingScoreHint => 'Kayıtlı bakım planlarının güncelliği';

  @override
  String get homeNextService => 'Sıradaki bakım';

  @override
  String get homeNoPlans => 'Henüz bakım planı yok';

  @override
  String get homeNoPlansBody =>
      'Bir bakım kaydı ekle ve aralığını belirle; sıradaki bakımı burada görürsün.';

  @override
  String homeOverdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gecikmiş bakım',
      one: '1 gecikmiş bakım',
    );
    return '$_temp0';
  }

  @override
  String get homeAllGood => 'Tüm planlar güncel';

  @override
  String get homeQuickMileage => 'Kilometre';

  @override
  String get homeQuickMaintenance => 'Bakım ekle';

  @override
  String get homeQuickIssue => 'Sorun paylaş';

  @override
  String get homeQuickReminders => 'Takvim';

  @override
  String get homeRecentActivity => 'Son işlemler';

  @override
  String get homeNoActivity => 'Henüz bakım kaydı yok.';

  @override
  String homeCommunityForYou(String model) {
    return '$model sahiplerinden';
  }

  @override
  String get homeNoCommunity =>
      'Aracınla ilgili henüz paylaşım yok. İlk soruyu sen sor.';

  @override
  String get homeEmptyGarageTitle => 'Garajın seni bekliyor';

  @override
  String get homeEmptyGarageBody =>
      'İlk aracını ekle; bakım geçmişini, hatırlatmaları ve sana uygun topluluk paylaşımlarını burada gör.';

  @override
  String get homeAddFirstVehicle => 'İlk aracını ekle';

  @override
  String homeStaleMileage(int days) {
    return 'Kilometre $days gündür güncellenmedi. Hatırlatmaların doğruluğu için güncelle.';
  }

  @override
  String get homeUpdate => 'Güncelle';

  @override
  String get homeVerifyBanner =>
      'Toplulukta paylaşım yapmak için e-postanı doğrula.';

  @override
  String get scoreExplainTitle => 'Bakım takip puanı nasıl hesaplanır?';

  @override
  String get scoreExplainBody =>
      'Bu puan aracının mekanik sağlığını veya arıza olasılığını göstermez. Yalnızca kayıtlı bakım planlarının ne kadar güncel olduğunu özetler.';

  @override
  String get scoreExplainFormula =>
      'Her plan durumuna göre puanlanır ve ortalaması alınır:';

  @override
  String scoreExplainExcluded(int count) {
    return 'Yetersiz verili $count plan hesaba katılmadı.';
  }

  @override
  String get scoreExplainNone =>
      'Puan hesaplamak için en az bir planın son bakım bilgisi olmalı.';

  @override
  String get statusOk => 'Güncel';

  @override
  String get statusUpcoming => 'Yaklaşıyor';

  @override
  String get statusDue => 'Zamanı geldi';

  @override
  String get statusOverdue => 'Gecikmiş';

  @override
  String get statusInsufficient => 'Yetersiz veri';

  @override
  String reminderKmLeft(String km) {
    return '$km km kaldı';
  }

  @override
  String reminderKmOver(String km) {
    return '$km km geçti';
  }

  @override
  String reminderDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün kaldı',
      one: '1 gün kaldı',
      zero: 'bugün',
    );
    return '$_temp0';
  }

  @override
  String reminderDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün geçti',
      one: '1 gün geçti',
    );
    return '$_temp0';
  }

  @override
  String get reminderTriggeredMileage => 'Kilometre eşiği';

  @override
  String get reminderTriggeredDate => 'Tarih eşiği';

  @override
  String get reminderTriggeredBoth => 'Kilometre ve tarih eşiği';

  @override
  String reminderEstimated(String date) {
    return 'Tahmini: $date civarı';
  }

  @override
  String get reminderEstimatedHint =>
      'Ortalama günlük kilometrene göre tahmin.';

  @override
  String reminderLastService(String date, String km) {
    return 'Son bakım: $date · $km';
  }

  @override
  String get reminderNoLastService => 'Son bakım kaydı yok';

  @override
  String reminderInterval(String value) {
    return 'Aralık: $value';
  }

  @override
  String reminderEveryKm(String km) {
    return '$km km';
  }

  @override
  String reminderEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ay',
      one: '1 ay',
    );
    return '$_temp0';
  }

  @override
  String get reminderWarnStale => 'Kilometre bilgisi eski olabilir.';

  @override
  String get reminderWarnMissingMileage => 'Kilometre bilgisi eksik.';

  @override
  String get reminderWarnNoLast => 'Bu kategori için bakım kaydı ekle.';

  @override
  String get remindersTitle => 'Bakım takvimi';

  @override
  String get remindersEmpty => 'Takip edilen bakım planı yok';

  @override
  String get remindersEmptyBody =>
      'Bir kategori için aralık belirle; tarih ve kilometreye göre birlikte izleyelim.';

  @override
  String get remindersAddPlan => 'Plan ekle';

  @override
  String get remindersSectionAttention => 'Dikkat gerektirenler';

  @override
  String get remindersSectionUpcoming => 'Yaklaşanlar';

  @override
  String get remindersSectionOk => 'Güncel olanlar';

  @override
  String get remindersSectionUnknown => 'Yetersiz veri';

  @override
  String get planTitle => 'Bakım aralığı';

  @override
  String get planSubtitle =>
      'Aralıkları sen belirlersin. Öneriler genel başlangıç değerleridir, üretici verisi değildir — kullanım kılavuzunu kontrol et.';

  @override
  String get planIntervalKm => 'Kilometre aralığı';

  @override
  String get planIntervalMonths => 'Zaman aralığı (ay)';

  @override
  String planSuggested(String value) {
    return 'Genel öneri: $value';
  }

  @override
  String get planUseSuggested => 'Öneriyi kullan';

  @override
  String get planNeedOne => 'En az bir aralık belirle.';

  @override
  String get planRemove => 'Planı kaldır';

  @override
  String get planCategory => 'Kategori';

  @override
  String get planSaved => 'Bakım planı kaydedildi';

  @override
  String get garageTitle => 'Garajım';

  @override
  String get garageAdd => 'Araç ekle';

  @override
  String get garageActive => 'Aktif araç';

  @override
  String get garageMakeActive => 'Aktif yap';

  @override
  String get garageEmpty => 'Garajında henüz araç yok';

  @override
  String get garageEmptyBody =>
      'Araç eklemek yaklaşık bir dakika sürer. Plaka gibi bilgiler sadece sana görünür.';

  @override
  String get garageDeleteTitle => 'Aracı sil';

  @override
  String garageDeleteBody(String name) {
    return '$name ve ona ait tüm bakım kayıtları, planlar ve kilometre geçmişi kalıcı olarak silinecek. Topluluk gönderilerin kalır.';
  }

  @override
  String get garageVehicleDeleted => 'Araç silindi';

  @override
  String get vehicleDetails => 'Araç bilgileri';

  @override
  String get vehicleMileage => 'Kilometre';

  @override
  String get vehicleYear => 'Model yılı';

  @override
  String get vehicleTrim => 'Donanım paketi';

  @override
  String get vehicleEngine => 'Motor';

  @override
  String get vehicleFuel => 'Yakıt';

  @override
  String get vehicleTransmission => 'Şanzıman';

  @override
  String get vehicleColor => 'Renk';

  @override
  String get vehiclePlate => 'Plaka';

  @override
  String get vehicleNotes => 'Kişisel not';

  @override
  String get vehiclePrivate => 'Sadece sen görürsün';

  @override
  String get vehiclePhotoChange => 'Fotoğrafı değiştir';

  @override
  String get vehiclePhotoAdd => 'Fotoğraf ekle';

  @override
  String get vehiclePhotoUpdated => 'Fotoğraf güncellendi';

  @override
  String get vehicleMaintenance => 'Bakım geçmişi';

  @override
  String get vehicleReminders => 'Bakım takvimi';

  @override
  String get vehicleMileageHistory => 'Kilometre geçmişi';

  @override
  String get vehicleCosts => 'Giderler';

  @override
  String get fuelGasoline => 'Benzin';

  @override
  String get fuelDiesel => 'Dizel';

  @override
  String get fuelLpg => 'LPG';

  @override
  String get fuelHybrid => 'Hibrit';

  @override
  String get fuelElectric => 'Elektrik';

  @override
  String get fuelOther => 'Diğer';

  @override
  String get transManual => 'Manuel';

  @override
  String get transAutomatic => 'Otomatik';

  @override
  String get transDct => 'Çift kavrama';

  @override
  String get transCvt => 'CVT';

  @override
  String get transOther => 'Diğer';

  @override
  String get wizardStepMake => 'Marka';

  @override
  String get wizardStepModel => 'Model';

  @override
  String get wizardStepSpecs => 'Özellikler';

  @override
  String get wizardStepMileage => 'Kilometre';

  @override
  String get wizardStepSummary => 'Özet';

  @override
  String get wizardMakeTitle => 'Aracının markası';

  @override
  String get wizardModelTitle => 'Hangi model?';

  @override
  String get wizardSpecsTitle => 'Yıl ve teknik özellikler';

  @override
  String get wizardMileageTitle => 'Güncel kilometre';

  @override
  String get wizardMileageBody =>
      'Göstergedeki değeri gir. Uygulama kilometreyi kendisi okuyamaz; düzenli güncellemen hatırlatmaların doğruluğunu artırır.';

  @override
  String get wizardSummaryTitle => 'Fotoğraf ve özet';

  @override
  String get wizardSearchMake => 'Marka ara';

  @override
  String get wizardSearchModel => 'Model ara';

  @override
  String get wizardManualMake => 'Listede yok — markayı kendim yazacağım';

  @override
  String get wizardManualModel => 'Listede yok — modeli kendim yazacağım';

  @override
  String get wizardCatalogNote =>
      'Katalog, Türkiye\'de yaygın binek araçlardan oluşan bir başlangıç listesidir; doğrulanmış üretici verisi değildir.';

  @override
  String get wizardMakeLabel => 'Marka adı';

  @override
  String get wizardModelLabel => 'Model adı';

  @override
  String get wizardPrivacyNote =>
      'Plaka ve kişisel not yalnızca sana görünür; toplulukta paylaşılmaz.';

  @override
  String get wizardSave => 'Aracı kaydet';

  @override
  String get wizardSaved => 'Araç garajına eklendi';

  @override
  String get wizardEditTitle => 'Aracı düzenle';

  @override
  String get mileageSheetTitle => 'Kilometreyi güncelle';

  @override
  String mileageSheetCurrent(String km) {
    return 'Mevcut: $km';
  }

  @override
  String get mileageSheetCorrection =>
      'Bu bir düzeltme (yanlış girilmiş değeri düzeltiyorum)';

  @override
  String get mileageSheetUpdated => 'Kilometre güncellendi';

  @override
  String get mileageSheetLowerWarn =>
      'Kilometre normalde azalmaz. Önceki değer yanlış girildiyse düzeltme olarak işaretle.';

  @override
  String get mileageSourceManual => 'Manuel';

  @override
  String get mileageSourceMaintenance => 'Bakım kaydı';

  @override
  String get mileageSourceCorrection => 'Düzeltme';

  @override
  String get mileageSourceInitial => 'İlk kayıt';

  @override
  String get mileageSourceDemo => 'Demo';

  @override
  String get maintenanceTitle => 'Bakım geçmişi';

  @override
  String get maintenanceAdd => 'Bakım ekle';

  @override
  String get maintenanceEditTitle => 'Bakımı düzenle';

  @override
  String get maintenanceNewTitle => 'Yeni bakım kaydı';

  @override
  String get maintenanceEmpty => 'Henüz bakım kaydı yok';

  @override
  String get maintenanceEmptyBody =>
      'Geçmiş bakımlarını da ekleyebilirsin; hatırlatmalar son kayda göre hesaplanır.';

  @override
  String get maintenanceFilter => 'Filtrele';

  @override
  String get maintenanceFilterCategory => 'Kategori';

  @override
  String get maintenanceFilterDate => 'Tarih aralığı';

  @override
  String get maintenanceFilterMileage => 'Kilometre aralığı';

  @override
  String get maintenanceFilterMin => 'En az';

  @override
  String get maintenanceFilterMax => 'En çok';

  @override
  String get maintenanceFilterNoResults => 'Filtrelere uyan kayıt yok.';

  @override
  String get maintenanceCategory => 'İşlem türü';

  @override
  String get maintenanceDate => 'İşlem tarihi';

  @override
  String get maintenanceMileage => 'İşlem kilometresi';

  @override
  String get maintenanceService => 'Servis';

  @override
  String get maintenanceServiceHint => 'Örn. yetkili servis, usta adı';

  @override
  String get maintenanceCost => 'Ücret';

  @override
  String get maintenanceNotes => 'Açıklama';

  @override
  String get maintenanceDocument => 'Fatura / belge';

  @override
  String get maintenanceDocumentAdd => 'Belge ekle';

  @override
  String get maintenanceDocumentAttached => 'Belge eklendi';

  @override
  String get maintenanceDocumentOpen => 'Belgeyi görüntüle';

  @override
  String get maintenanceNextDue => 'Sonraki bakım (isteğe bağlı)';

  @override
  String get maintenanceNextDueHint =>
      'Servisin belirttiği bir değer varsa gir; yoksa planın aralığı kullanılır.';

  @override
  String get maintenanceNextDate => 'Sonraki tarih';

  @override
  String get maintenanceNextMileage => 'Sonraki kilometre';

  @override
  String get maintenanceSource => 'Kayıt kaynağı';

  @override
  String get maintenanceSourceManual => 'Kullanıcı girişi';

  @override
  String get maintenanceSourceDemo => 'Demo verisi';

  @override
  String get maintenanceSourceImport => 'İçe aktarma';

  @override
  String maintenanceCreated(String date) {
    return 'Oluşturulma: $date';
  }

  @override
  String maintenanceUpdatedAt(String date) {
    return 'Güncellenme: $date';
  }

  @override
  String get maintenanceSaved => 'Bakım kaydedildi';

  @override
  String get maintenanceDeleteTitle => 'Kaydı sil';

  @override
  String get maintenanceDeleteBody =>
      'Bu bakım kaydı silinecek ve hatırlatmalar kalan kayıtlara göre yeniden hesaplanacak.';

  @override
  String get maintenanceDetail => 'Bakım detayı';

  @override
  String get maintenanceSetReminder => 'Bu kategori için hatırlatma kur';

  @override
  String get maintenanceSaveAnyway => 'Yine de kaydet';

  @override
  String get maintenanceWarnOrder =>
      'Bu kaydın kilometresi, tarih sırasına göre diğer kayıtlarla tutarsız görünüyor.';

  @override
  String get maintenanceWarnBumped =>
      'Aracın kilometresi bu kayda göre güncellendi.';

  @override
  String get maintenanceCustomCategory => 'Özel kategori oluştur';

  @override
  String get maintenanceCustomCategoryLabel => 'Kategori adı';

  @override
  String get maintenanceTotalCost => 'Toplam gider';

  @override
  String get maintenanceCostLast12 => 'Son 12 ay';

  @override
  String maintenanceCostRecords(int count) {
    return '$count kayıtta ücret girildi';
  }

  @override
  String get maintenanceCostEmpty => 'Ücret girilmiş kayıt yok.';

  @override
  String get communityTitle => 'Topluluk';

  @override
  String get communityForMyCar => 'Aracım için';

  @override
  String get communityAll => 'Tümü';

  @override
  String get communitySaved => 'Kaydedilenler';

  @override
  String get communityMine => 'Paylaşımlarım';

  @override
  String get communityRecent => 'En yeni';

  @override
  String get communityActivity => 'Son hareket';

  @override
  String get communityHelpful => 'En faydalı';

  @override
  String get communitySolved => 'Çözülen';

  @override
  String get communityOpen => 'Cevap bekleyen';

  @override
  String get communitySearchHint => 'Belirti, model veya sorun ara';

  @override
  String get communityFilters => 'Filtreler';

  @override
  String get communityFilterMake => 'Marka';

  @override
  String get communityFilterCategory => 'Belirti kategorisi';

  @override
  String get communityFilterTag => 'Belirti';

  @override
  String get communityFilterType => 'Gönderi türü';

  @override
  String get communityEmpty => 'Bu filtrelere uygun paylaşım yok';

  @override
  String get communityEmptyBody =>
      'Filtreleri değiştir ya da deneyimini ilk sen paylaş.';

  @override
  String get communityNoActiveVehicle =>
      'Aracına uygun paylaşımları görmek için önce garajına bir araç ekle.';

  @override
  String get communityNewPost => 'Paylaş';

  @override
  String get communityDisclaimer =>
      'Topluluk deneyimleri profesyonel servis teşhisinin yerine geçmez. Fren, direksiyon ve diğer güvenlik sistemlerindeki sorunlarda aracını yetkin bir servise kontrol ettir.';

  @override
  String get postTypeIssue => 'Arıza / sorun';

  @override
  String get postTypeSolution => 'Çözüm deneyimi';

  @override
  String get postTypeMaintenance => 'Bakım deneyimi';

  @override
  String get postTypeQuestion => 'Genel soru';

  @override
  String get postSolved => 'Çözüldü';

  @override
  String get postOpen => 'Açık';

  @override
  String postReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yanıt',
      one: '1 yanıt',
      zero: 'Yanıt yok',
    );
    return '$_temp0';
  }

  @override
  String get postHelpful => 'Faydalı';

  @override
  String get postSave => 'Kaydet';

  @override
  String get postSavedState => 'Kaydedildi';

  @override
  String get postReport => 'Bildir';

  @override
  String postAtMileage(String km) {
    return '$km km\'de';
  }

  @override
  String get postConditions => 'Ne zaman oluyor';

  @override
  String get postServiceAction => 'Yapılan işlem';

  @override
  String get postOutcome => 'Sonuç';

  @override
  String get postSolution => 'Çözüm';

  @override
  String get postMarkSolved => 'Çözüldü olarak işaretle';

  @override
  String get postReopen => 'Yeniden aç';

  @override
  String get postSolveTitle => 'Sorun nasıl çözüldü?';

  @override
  String get postSolveHint =>
      'Yapılan işlemi ve sonucu kısaca anlat; benzer sorunu yaşayanlara yol gösterir.';

  @override
  String get postSolveAccepted => 'Bu yanıt çözüme götürdü';

  @override
  String get postSimilar => 'Benzer sorunlar';

  @override
  String get postSimilarSeeAll => 'Neden önerildi?';

  @override
  String get postWriteReply => 'Yanıt yaz';

  @override
  String get postReplySend => 'Gönder';

  @override
  String get postNoReplies =>
      'Henüz yanıt yok. Deneyimin varsa ilk yanıtı sen yaz.';

  @override
  String get postDeleteTitle => 'Gönderiyi sil';

  @override
  String get postDeleteBody =>
      'Gönderi ve altındaki tüm yanıtlar kalıcı olarak silinecek.';

  @override
  String get postDeleted => 'Gönderi silindi';

  @override
  String get postReplyDeleted => 'Yanıt silindi';

  @override
  String get postAcceptedReply => 'Çözüme götüren yanıt';

  @override
  String get postCannotHelpOwn =>
      'Kendi içeriğini faydalı olarak işaretleyemezsin.';

  @override
  String get postReportTitle => 'Neden bildiriyorsun?';

  @override
  String get postReportSpam => 'Spam veya reklam';

  @override
  String get postReportAbuse => 'Hakaret veya taciz';

  @override
  String get postReportPersonal => 'Kişisel bilgi içeriyor';

  @override
  String get postReportDangerous => 'Tehlikeli tavsiye';

  @override
  String get postReportOffTopic => 'Konu dışı';

  @override
  String get postReportOther => 'Diğer';

  @override
  String get postReportDetails => 'Ek açıklama';

  @override
  String get postReportSent =>
      'Bildirimin moderatörlere iletildi. Teşekkürler.';

  @override
  String get postReportDuplicate => 'Bu içeriği daha önce bildirmiştin.';

  @override
  String get postPersonalMasked =>
      'Paylaşımındaki kişisel bilgiler (telefon, e-posta, plaka, şasi no) otomatik olarak gizlendi.';

  @override
  String get composeTitle => 'Deneyimini paylaş';

  @override
  String get composeVehicle => 'İlgili araç';

  @override
  String get composeType => 'Gönderi türü';

  @override
  String get composeTitleField => 'Başlık';

  @override
  String get composeTitleHint => 'Örn. Fren yaparken direksiyonda titreşim';

  @override
  String get composeBody => 'Sorunu anlat';

  @override
  String get composeBodyHint =>
      'Ne zaman başladı, nasıl hissettiriyor, neler denedin?';

  @override
  String get composeCategory => 'Belirti kategorisi';

  @override
  String get composeTags => 'Belirtiler';

  @override
  String get composeConditions => 'Ne zaman oluyor?';

  @override
  String get composeMileage => 'Sorunun yaşandığı kilometre';

  @override
  String get composeServiceAction => 'Yapılan servis işlemi';

  @override
  String get composeOutcome => 'Elde edilen sonuç';

  @override
  String get composePhotos => 'Fotoğraflar';

  @override
  String get composeAddPhoto => 'Fotoğraf ekle';

  @override
  String get composeShared => 'Toplulukta görünecek araç bilgileri';

  @override
  String get composeSharedHidden =>
      'Plaka, kişisel not ve iletişim bilgileri asla paylaşılmaz.';

  @override
  String get composeMileageHidden =>
      'Kilometren gizlilik ayarın nedeniyle diğer kullanıcılara gösterilmeyecek.';

  @override
  String get composePublish => 'Yayınla';

  @override
  String get composePublished => 'Paylaşımın yayınlandı';

  @override
  String get composeSimilarTitle => 'Paylaşmadan önce: benzer sorunlar';

  @override
  String get composeSimilarBody =>
      'Bu gönderiler aracına ve belirtilerine benziyor. Belki çözüm zaten paylaşılmıştır.';

  @override
  String get composeSimilarNone => 'Benzer bir paylaşım bulunamadı.';

  @override
  String get composeCheckSimilar => 'Benzer sorunları gör';

  @override
  String get composeStepVehicle => 'Araç';

  @override
  String get composeStepProblem => 'Sorun';

  @override
  String get composeStepDetails => 'Detaylar';

  @override
  String get composeMaxPhotos => 'En fazla 4 fotoğraf ekleyebilirsin.';

  @override
  String get similarTitle => 'Benzer sorunlar';

  @override
  String similarScore(int value) {
    return 'Benzerlik %$value';
  }

  @override
  String get similarDisclaimer =>
      'Benzerlik puanı yalnızca sıralama içindir; kesin arıza teşhisi veya çözümün işe yarama ihtimali değildir.';

  @override
  String get similarWhy => 'Neden önerildi?';

  @override
  String get similarReasonSameModel => 'Aynı marka ve model';

  @override
  String get similarReasonSameMake => 'Aynı marka';

  @override
  String similarReasonMileage(String km) {
    return 'Benzer kilometre (fark ~$km)';
  }

  @override
  String get similarReasonMileageUnknown => 'Kilometre bilgisi yok';

  @override
  String similarReasonSymptoms(String tags) {
    return 'Ortak belirtiler: $tags';
  }

  @override
  String similarReasonConditions(String conditions) {
    return 'Benzer koşullar: $conditions';
  }

  @override
  String get similarReasonText => 'Benzer anlatım';

  @override
  String get similarReasonEngine => 'Aynı motor';

  @override
  String get similarReasonYear => 'Yakın model yılı';

  @override
  String get similarEmpty => 'Benzer sorun bulunamadı';

  @override
  String get similarEmptyBody =>
      'Eşleşme için marka, model, kilometre ve belirtiler birlikte değerlendirilir.';

  @override
  String get similarExpanded =>
      'Aynı modelde yeterli sonuç olmadığı için arama genişletildi.';

  @override
  String get similarComponents => 'Puan bileşenleri';

  @override
  String get similarCompMake => 'Marka';

  @override
  String get similarCompModel => 'Model';

  @override
  String get similarCompMileage => 'Kilometre';

  @override
  String get similarCompSymptom => 'Belirti';

  @override
  String similarSentence(String parts) {
    return 'Bu gönderi $parts nedeniyle önerildi.';
  }

  @override
  String get notificationsTitle => 'Bildirimler';

  @override
  String get notificationsMarkAll => 'Tümünü okundu yap';

  @override
  String get notificationsEmpty => 'Bildirim yok';

  @override
  String get notificationsEmptyBody =>
      'Bakım hatırlatmaları ve gönderilerine gelen yanıtlar burada görünür.';

  @override
  String notifMaintenanceUpcoming(String vehicle, String category) {
    return '$vehicle: $category yaklaşıyor';
  }

  @override
  String notifMaintenanceDue(String vehicle, String category) {
    return '$vehicle: $category zamanı geldi';
  }

  @override
  String notifMaintenanceOverdue(String vehicle, String category) {
    return '$vehicle: $category gecikti';
  }

  @override
  String notifMileage(String vehicle, String days) {
    return '$vehicle için kilometre $days gündür güncellenmedi';
  }

  @override
  String notifReply(String username, String title) {
    return '@$username gönderine yanıt verdi: “$title”';
  }

  @override
  String notifSavedSolved(String title) {
    return 'Kaydettiğin “$title” çözüldü olarak işaretlendi';
  }

  @override
  String get notifSecurity => 'Hesap güvenliği bildirimi';

  @override
  String get notifToday => 'Bugün';

  @override
  String get notifEarlier => 'Daha önce';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileEdit => 'Profili düzenle';

  @override
  String get profilePosts => 'Gönderi';

  @override
  String get profileSolved => 'Çözülen';

  @override
  String get profileReplies => 'Yanıt';

  @override
  String get profileHelpful => 'Faydalı';

  @override
  String get profileVehicles => 'Araçlar';

  @override
  String get profileMyPosts => 'Paylaşımlarım';

  @override
  String get profileSavedPosts => 'Kaydedilen gönderiler';

  @override
  String get profileContributions => 'Topluluk katkıları';

  @override
  String profileMemberSince(String date) {
    return '$date tarihinden beri üye';
  }

  @override
  String get profilePublicInfo => 'Toplulukta görünen bilgiler';

  @override
  String get profilePrivateInfo => 'Yalnızca sana görünen hesap bilgileri';

  @override
  String get profileBio => 'Biyografi';

  @override
  String get profileBioHint => 'Aracın, sürüş alışkanlıkların…';

  @override
  String get profilePhotoChange => 'Fotoğrafı değiştir';

  @override
  String get profileSaved => 'Profil güncellendi';

  @override
  String get profileModeration => 'Moderasyon paneli';

  @override
  String get profileRoleModerator => 'Moderatör';

  @override
  String get profileRoleAdmin => 'Yönetici';

  @override
  String get profileRestricted => 'Hesabın topluluk paylaşımlarına kısıtlı.';

  @override
  String get profileNoPosts => 'Henüz paylaşım yok.';

  @override
  String get profileNoVehicles => 'Araç bilgisi paylaşılmıyor.';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistemi takip et';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsNotifications => 'Bildirim tercihleri';

  @override
  String get settingsPrivacy => 'Gizlilik';

  @override
  String get settingsAccount => 'Hesap';

  @override
  String get settingsChangePassword => 'Şifreyi değiştir';

  @override
  String get settingsDeleteAccount => 'Hesabı sil';

  @override
  String get settingsHelp => 'Yardım ve destek';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get settingsTerms => 'Kullanıcı sözleşmesi';

  @override
  String get settingsPrivacyNotice => 'Gizlilik bilgilendirmesi';

  @override
  String get prefsMaintenance => 'Bakım hatırlatmaları';

  @override
  String get prefsMaintenanceSub =>
      'Yaklaşan, zamanı gelen ve geciken bakımlar';

  @override
  String get prefsMileage => 'Kilometre güncelleme hatırlatması';

  @override
  String get prefsMileageSub =>
      'Kilometre 30 günden uzun süre güncellenmediğinde';

  @override
  String get prefsReplies => 'Gönderilerime gelen yanıtlar';

  @override
  String get prefsSaved => 'Kaydettiğim gönderilerdeki gelişmeler';

  @override
  String get prefsSavedSub => 'Kaydettiğin bir sorun çözüldüğünde';

  @override
  String get prefsSecurity => 'Hesap ve güvenlik';

  @override
  String get prefsPush => 'Anlık bildirimler';

  @override
  String get prefsPushSub =>
      'Kapalıyken bildirimler yalnızca uygulama içinde görünür';

  @override
  String get prefsQuietHours => 'Sessiz saatler';

  @override
  String prefsQuietHoursSub(String start, String end) {
    return 'Bu saatlerde anlık bildirim gönderilmez ($start–$end)';
  }

  @override
  String get prefsPushNotConfigured =>
      'Anlık bildirim (FCM) bu derlemede yapılandırılmadı; bildirimler uygulama içinde görünür.';

  @override
  String get privacyShowVehicles => 'Araçlarımı profilimde göster';

  @override
  String get privacyShowVehiclesSub =>
      'Sadece marka, model, yıl ve motor; plaka asla gösterilmez';

  @override
  String get privacyShowMileage => 'Gönderilerimde kilometreyi göster';

  @override
  String get privacyShowMileageSub =>
      'Kapalıyken kilometre yalnızca benzer sorun eşleştirmesinde kullanılır';

  @override
  String get privacyDataTitle => 'Verilerin';

  @override
  String get privacyDataBody =>
      'Bakım kayıtların, araç bilgilerin ve kilometre geçmişin yalnızca sana aittir; diğer kullanıcılar bunları göremez. Hesabını sildiğinde bu veriler kalıcı olarak silinir.';

  @override
  String get passwordTitle => 'Şifreyi değiştir';

  @override
  String get passwordCurrent => 'Mevcut şifre';

  @override
  String get passwordNew => 'Yeni şifre';

  @override
  String get passwordChanged => 'Şifren değiştirildi';

  @override
  String get deleteTitle => 'Hesabı sil';

  @override
  String get deleteBody =>
      'Hesabını sildiğinde araçların, bakım kayıtların, kilometre geçmişin, bildirimlerin ve kendi gönderilerin kalıcı olarak silinir. Başkalarının gönderilerine yazdığın yanıtlar anonimleştirilir. Bu işlem geri alınamaz.';

  @override
  String get deleteConfirmLabel => 'Onaylamak için SİL yaz';

  @override
  String get deleteConfirmWord => 'SİL';

  @override
  String get deleteButton => 'Hesabımı kalıcı olarak sil';

  @override
  String get deleteDone => 'Hesabın silindi';

  @override
  String get helpTitle => 'Yardım ve destek';

  @override
  String get helpQ1 => 'Hatırlatmalar nasıl hesaplanıyor?';

  @override
  String get helpA1 =>
      'Her plan için son bakım kaydının tarihi ve kilometresine senin belirlediğin aralık eklenir. Tarih veya kilometre eşiklerinden hangisi önce dolarsa durum ona göre değişir.';

  @override
  String get helpQ2 => 'Kilometremi uygulama otomatik okuyor mu?';

  @override
  String get helpA2 =>
      'Hayır. Kilometreyi göstergeden bakarak sen girersin. 30 günden eski değerler için uyarı gösteririz.';

  @override
  String get helpQ3 => 'Benzer sorun önerileri teşhis mi?';

  @override
  String get helpA3 =>
      'Hayır. Öneriler marka, model, kilometre ve belirti benzerliğine göre sıralanır. Kesin teşhis için yetkin bir servise başvur.';

  @override
  String get helpQ4 => 'Kişisel bilgilerim toplulukta görünür mü?';

  @override
  String get helpA4 =>
      'Plaka, not ve iletişim bilgilerin asla paylaşılmaz. Gönderi metinlerindeki telefon, e-posta, plaka ve şasi numaraları otomatik gizlenir.';

  @override
  String get helpContact => 'Bize ulaş';

  @override
  String get helpContactBody =>
      'Bu bir lisans projesidir. Geri bildirimlerini proje ekibine iletebilirsin.';

  @override
  String get aboutTitle => 'Hakkında';

  @override
  String get aboutBody =>
      'AutoCare Social, araç sahiplerinin bakım geçmişini yönetmesini, yaklaşan bakımları takip etmesini ve benzer araç sahiplerinin deneyimlerinden yararlanmasını sağlayan bir platformdur.';

  @override
  String get aboutProject =>
      'İstanbul Beykent Üniversitesi · Bilgisayar Mühendisliği lisans projesi';

  @override
  String get aboutTeam => 'Proje ekibi';

  @override
  String get aboutAdvisor => 'Danışman';

  @override
  String aboutVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get aboutLicenses => 'Açık kaynak lisansları';

  @override
  String get aboutDemoNote =>
      'Demo modundaki kullanıcılar, araçlar, bakım kayıtları ve gönderiler sentetiktir; gerçek kişi veya doğrulanmış servis verisi değildir.';

  @override
  String get termsTitle => 'Kullanıcı sözleşmesi';

  @override
  String get termsBody =>
      '1. AutoCare Social\'ı kişisel araç bakım takibi ve araç sahipleri arasında bilgi paylaşımı amacıyla kullanırsın.\n\n2. Toplulukta paylaştığın içerikten sen sorumlusun. Hakaret, spam, başkalarına ait kişisel veriler ve tehlikeli tavsiyeler yasaktır; moderatörler bu içerikleri kaldırabilir ve hesabını kısıtlayabilir.\n\n3. Topluluk deneyimleri ve benzer sorun önerileri profesyonel servis teşhisinin yerine geçmez. Özellikle fren, direksiyon, lastik ve diğer güvenlik sistemleriyle ilgili sorunlarda aracını yetkin bir servise kontrol ettir.\n\n4. Bakım hatırlatmaları senin girdiğin verilere ve belirlediğin aralıklara dayanır. Üretici bakım programının yerine geçmez.\n\n5. Hesabını istediğin zaman uygulama içinden silebilirsin.\n\nBu metin bir lisans projesi kapsamında hazırlanmıştır ve hukuki inceleme yapılmamıştır.';

  @override
  String get privacyTitle => 'Gizlilik bilgilendirmesi';

  @override
  String get privacyBody =>
      'Hangi verileri işliyoruz?\n• Hesap: ad, soyad, kullanıcı adı. E-posta ve şifre Firebase Authentication\'da tutulur; şifren uygulama veritabanında saklanmaz.\n• Araç ve bakım: marka, model, kilometre, bakım kayıtları, isteğe bağlı plaka ve notlar. Bunları yalnızca sen görürsün.\n• Topluluk: paylaştığın gönderi ve yanıtlar ile seçtiğin araç özellikleri (marka, model, yıl, motor, yakıt, şanzıman).\n• Cihaz: anlık bildirim için bildirim belirteci (token).\n\nVeri minimizasyonu\n• Plaka, şasi numarası, telefon, e-posta ve konum toplulukta paylaşılmaz; gönderi metinlerinde algılananlar otomatik gizlenir.\n• Sunucu kayıtlarında kişisel veriler maskelenir.\n\nHakların\n• Verilerini uygulamada görüntüleyebilir, düzeltebilir ve hesabını silerek kalıcı olarak kaldırabilirsin.\n\nBu bilgilendirme bir lisans projesi kapsamında hazırlanmıştır; uygulamanın KVKK\'ya tam uyumu hukuki olarak denetlenmemiştir.';

  @override
  String get moderationTitle => 'Moderasyon';

  @override
  String get moderationReports => 'Bildirimler';

  @override
  String get moderationOpen => 'Açık';

  @override
  String get moderationResolved => 'Çözülen';

  @override
  String get moderationDismissed => 'Reddedilen';

  @override
  String get moderationLog => 'İşlem geçmişi';

  @override
  String get moderationStats => 'Sistem istatistikleri';

  @override
  String get moderationRemovePost => 'Gönderiyi kaldır';

  @override
  String get moderationRemoveReply => 'Yanıtı kaldır';

  @override
  String get moderationRestrictUser => 'Yazarı 7 gün kısıtla';

  @override
  String get moderationDismiss => 'Bildirimi reddet';

  @override
  String get moderationReason => 'Gerekçe';

  @override
  String get moderationDone => 'İşlem uygulandı';

  @override
  String get moderationEmpty => 'Bekleyen bildirim yok';

  @override
  String get moderationReportedReply => 'Bildirilen yanıt';

  @override
  String get moderationStatUsers => 'Kullanıcı';

  @override
  String get moderationStatVehicles => 'Araç';

  @override
  String get moderationStatPosts => 'Gönderi';

  @override
  String get moderationStatSolved => 'Çözülen';

  @override
  String get moderationStatRecords => 'Bakım kaydı';

  @override
  String get moderationStatReports => 'Açık bildirim';

  @override
  String get moderationStatRestricted => 'Kısıtlı hesap';

  @override
  String get timeJustNow => 'az önce';

  @override
  String timeMinutesAgo(int count) {
    return '$count dk önce';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count sa önce';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün önce',
      one: 'dün',
    );
    return '$_temp0';
  }

  @override
  String get catEngineOil => 'Motor yağı';

  @override
  String get pickPhotoCamera => 'Kamera';

  @override
  String get pickPhotoGallery => 'Galeri';

  @override
  String get pickPhotoRemove => 'Fotoğrafı kaldır';
}
