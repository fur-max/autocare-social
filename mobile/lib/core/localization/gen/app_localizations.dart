import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr')
  ];

  /// No description provided for @appName.
  ///
  /// In tr, this message translates to:
  /// **'AutoCare Social'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In tr, this message translates to:
  /// **'Aracın için bakım, topluluk ve güven.'**
  String get tagline;

  /// No description provided for @commonContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get commonContinue;

  /// No description provided for @commonSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get commonEdit;

  /// No description provided for @commonDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get commonDone;

  /// No description provided for @commonRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get commonRetry;

  /// No description provided for @commonClose.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get commonClose;

  /// No description provided for @commonBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get commonBack;

  /// No description provided for @commonNext.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get commonNext;

  /// No description provided for @commonSkip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get commonSkip;

  /// No description provided for @commonSearch.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get commonSearch;

  /// No description provided for @commonClear.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get commonClear;

  /// No description provided for @commonApply.
  ///
  /// In tr, this message translates to:
  /// **'Uygula'**
  String get commonApply;

  /// No description provided for @commonAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get commonAll;

  /// No description provided for @commonOptional.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe bağlı'**
  String get commonOptional;

  /// No description provided for @commonSeeAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü gör'**
  String get commonSeeAll;

  /// No description provided for @commonLoading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor'**
  String get commonLoading;

  /// No description provided for @commonYes.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get commonNo;

  /// No description provided for @commonConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get commonConfirm;

  /// No description provided for @commonShare.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get commonShare;

  /// No description provided for @commonKm.
  ///
  /// In tr, this message translates to:
  /// **'{value} km'**
  String commonKm(String value);

  /// No description provided for @commonDays.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{bugün} =1{1 gün} other{{count} gün}}'**
  String commonDays(int count);

  /// No description provided for @commonDemoBadge.
  ///
  /// In tr, this message translates to:
  /// **'Demo içerik'**
  String get commonDemoBadge;

  /// No description provided for @commonOfflineBanner.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışısın — son kaydedilen veriler gösteriliyor.'**
  String get commonOfflineBanner;

  /// No description provided for @commonSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi'**
  String get commonSaved;

  /// No description provided for @commonDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Silindi'**
  String get commonDeleted;

  /// No description provided for @commonUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Güncellendi'**
  String get commonUpdated;

  /// No description provided for @errorNetwork.
  ///
  /// In tr, this message translates to:
  /// **'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu zamanında yanıt vermedi. Tekrar dene.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthenticated.
  ///
  /// In tr, this message translates to:
  /// **'Oturumun sona erdi. Lütfen tekrar giriş yap.'**
  String get errorUnauthenticated;

  /// No description provided for @errorForbidden.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem için yetkin yok.'**
  String get errorForbidden;

  /// No description provided for @errorRestricted.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın topluluk paylaşımlarına geçici olarak kapatıldı.'**
  String get errorRestricted;

  /// No description provided for @errorNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Aradığın içerik bulunamadı ya da kaldırıldı.'**
  String get errorNotFound;

  /// No description provided for @errorValidation.
  ///
  /// In tr, this message translates to:
  /// **'Bazı alanlar hatalı. Lütfen kontrol et.'**
  String get errorValidation;

  /// No description provided for @errorConflict.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem mevcut verilerle çakışıyor.'**
  String get errorConflict;

  /// No description provided for @errorRateLimited.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla istek gönderdin. Biraz bekleyip tekrar dene.'**
  String get errorRateLimited;

  /// No description provided for @errorTooLarge.
  ///
  /// In tr, this message translates to:
  /// **'Dosya çok büyük (en fazla 5 MB).'**
  String get errorTooLarge;

  /// No description provided for @errorUnsupportedFile.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosya türü desteklenmiyor.'**
  String get errorUnsupportedFile;

  /// No description provided for @errorServer.
  ///
  /// In tr, this message translates to:
  /// **'Sunucuda bir sorun oluştu. Birazdan tekrar dene.'**
  String get errorServer;

  /// No description provided for @errorEmailExists.
  ///
  /// In tr, this message translates to:
  /// **'Bu e-posta adresiyle zaten bir hesap var.'**
  String get errorEmailExists;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In tr, this message translates to:
  /// **'E-posta veya şifre hatalı.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorWeakPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifre çok zayıf.'**
  String get errorWeakPassword;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme yapıldı. Bir süre sonra tekrar dene.'**
  String get errorTooManyAttempts;

  /// No description provided for @errorUserDisabled.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesap devre dışı bırakılmış.'**
  String get errorUserDisabled;

  /// No description provided for @errorEmailNotVerified.
  ///
  /// In tr, this message translates to:
  /// **'Toplulukta paylaşım yapmak için e-posta adresini doğrulamalısın.'**
  String get errorEmailNotVerified;

  /// No description provided for @errorUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Beklenmeyen bir hata oluştu.'**
  String get errorUnknown;

  /// No description provided for @errorUsernameTaken.
  ///
  /// In tr, this message translates to:
  /// **'Bu kullanıcı adı alınmış.'**
  String get errorUsernameTaken;

  /// No description provided for @errorDuplicateRecord.
  ///
  /// In tr, this message translates to:
  /// **'Aynı gün, aynı kilometre ve kategoride bir kayıt zaten var.'**
  String get errorDuplicateRecord;

  /// No description provided for @errorFutureDate.
  ///
  /// In tr, this message translates to:
  /// **'Bakım tarihi gelecekte olamaz.'**
  String get errorFutureDate;

  /// No description provided for @errorMileageInconsistent.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarihteki kilometre, daha sonra girilen kilometreden ({current} km) yüksek olamaz.'**
  String errorMileageInconsistent(String current);

  /// No description provided for @errorMileageDecrease.
  ///
  /// In tr, this message translates to:
  /// **'Yeni değer mevcut kilometreden ({current} km) düşük.'**
  String errorMileageDecrease(String current);

  /// No description provided for @stateEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Burada henüz bir şey yok'**
  String get stateEmptyTitle;

  /// No description provided for @stateErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyler ters gitti'**
  String get stateErrorTitle;

  /// No description provided for @splashLoading.
  ///
  /// In tr, this message translates to:
  /// **'Garajın hazırlanıyor'**
  String get splashLoading;

  /// No description provided for @onboarding1Title.
  ///
  /// In tr, this message translates to:
  /// **'Aracının tüm bakım geçmişi cebinde.'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In tr, this message translates to:
  /// **'Yağdan lastiğe, muayeneden faturaya kadar her işlemi tek bir zaman çizelgesinde sakla.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan bakımlarını zamanında öğren.'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre ve tarih birlikte izlenir; belirlediğin aralıklar dolmadan haberin olur.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In tr, this message translates to:
  /// **'Benzer araç sahiplerinin deneyimlerinden yararlan.'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In tr, this message translates to:
  /// **'Aynı model ve benzer kilometredeki sürücülerin yaşadığı sorunları ve çözümlerini gör.'**
  String get onboarding3Body;

  /// No description provided for @onboardingStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get onboardingStart;

  /// No description provided for @authWelcomeBack.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar hoş geldin'**
  String get authWelcomeBack;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Garajına ve topluluğa erişmek için giriş yap.'**
  String get authLoginSubtitle;

  /// No description provided for @authEmail.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get authPassword;

  /// No description provided for @authPasswordRepeat.
  ///
  /// In tr, this message translates to:
  /// **'Şifre tekrar'**
  String get authPasswordRepeat;

  /// No description provided for @authLogin.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get authLogin;

  /// No description provided for @authNoAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın yok mu?'**
  String get authNoAccount;

  /// No description provided for @authCreateAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap oluştur'**
  String get authCreateAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In tr, this message translates to:
  /// **'Zaten hesabın var mı?'**
  String get authHaveAccount;

  /// No description provided for @authForgotPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi unuttum'**
  String get authForgotPassword;

  /// No description provided for @authRegisterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabını oluştur'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir dakikadan kısa sürer. Şifren yalnızca Firebase Authentication tarafından saklanır.'**
  String get authRegisterSubtitle;

  /// No description provided for @authFirstName.
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get authFirstName;

  /// No description provided for @authLastName.
  ///
  /// In tr, this message translates to:
  /// **'Soyad'**
  String get authLastName;

  /// No description provided for @authUsername.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı adı'**
  String get authUsername;

  /// No description provided for @authUsernameHelp.
  ///
  /// In tr, this message translates to:
  /// **'3–20 karakter: küçük harf, rakam, _ veya .'**
  String get authUsernameHelp;

  /// No description provided for @authUsernameAvailable.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılabilir'**
  String get authUsernameAvailable;

  /// No description provided for @authAcceptTerms.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı sözleşmesini okudum ve kabul ediyorum.'**
  String get authAcceptTerms;

  /// No description provided for @authAcceptPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik bilgilendirmesini okudum.'**
  String get authAcceptPrivacy;

  /// No description provided for @authRead.
  ///
  /// In tr, this message translates to:
  /// **'Oku'**
  String get authRead;

  /// No description provided for @authPasswordRules.
  ///
  /// In tr, this message translates to:
  /// **'En az 8 karakter, bir harf ve bir rakam.'**
  String get authPasswordRules;

  /// No description provided for @authResetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şifreni sıfırla'**
  String get authResetTitle;

  /// No description provided for @authResetSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabına bağlı e-posta adresini yaz, sıfırlama bağlantısını gönderelim.'**
  String get authResetSubtitle;

  /// No description provided for @authResetSend.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı gönder'**
  String get authResetSend;

  /// No description provided for @authResetSent.
  ///
  /// In tr, this message translates to:
  /// **'Bu adrese kayıtlı bir hesap varsa sıfırlama bağlantısı gönderildi.'**
  String get authResetSent;

  /// No description provided for @authVerifyTitle.
  ///
  /// In tr, this message translates to:
  /// **'E-postanı doğrula'**
  String get authVerifyTitle;

  /// No description provided for @authVerifyBody.
  ///
  /// In tr, this message translates to:
  /// **'{email} adresine bir doğrulama bağlantısı gönderdik. Bağlantıya tıkladıktan sonra aşağıdan kontrol et.'**
  String authVerifyBody(String email);

  /// No description provided for @authVerifyCheck.
  ///
  /// In tr, this message translates to:
  /// **'Doğruladım'**
  String get authVerifyCheck;

  /// No description provided for @authVerifyResend.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı tekrar gönder'**
  String get authVerifyResend;

  /// No description provided for @authVerifyResent.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama bağlantısı tekrar gönderildi.'**
  String get authVerifyResent;

  /// No description provided for @authVerifyLater.
  ///
  /// In tr, this message translates to:
  /// **'Daha sonra'**
  String get authVerifyLater;

  /// No description provided for @authVerifyNotYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz doğrulanmamış görünüyor.'**
  String get authVerifyNotYet;

  /// No description provided for @authVerifyDone.
  ///
  /// In tr, this message translates to:
  /// **'E-posta adresin doğrulandı.'**
  String get authVerifyDone;

  /// No description provided for @authVerifyEmulatorHint.
  ///
  /// In tr, this message translates to:
  /// **'Geliştirme modu: doğrulama bağlantısı Firebase Emulator arayüzünde/loglarında görünür.'**
  String get authVerifyEmulatorHint;

  /// No description provided for @authProfileSetupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profilini tamamla'**
  String get authProfileSetupTitle;

  /// No description provided for @authProfileSetupSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın oluşturuldu. Toplulukta görünecek bilgileri belirle.'**
  String get authProfileSetupSubtitle;

  /// No description provided for @authSignOut.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get authSignOut;

  /// No description provided for @authSignOutConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazda oturumun kapatılacak.'**
  String get authSignOutConfirm;

  /// No description provided for @validationRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bu alan zorunlu.'**
  String get validationRequired;

  /// No description provided for @validationEmail.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi gir.'**
  String get validationEmail;

  /// No description provided for @validationPasswordShort.
  ///
  /// In tr, this message translates to:
  /// **'En az 8 karakter olmalı.'**
  String get validationPasswordShort;

  /// No description provided for @validationPasswordWeak.
  ///
  /// In tr, this message translates to:
  /// **'En az bir harf ve bir rakam içermeli.'**
  String get validationPasswordWeak;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In tr, this message translates to:
  /// **'Şifreler eşleşmiyor.'**
  String get validationPasswordMismatch;

  /// No description provided for @validationUsername.
  ///
  /// In tr, this message translates to:
  /// **'3–20 karakter; küçük harf, rakam, _ veya . kullan.'**
  String get validationUsername;

  /// No description provided for @validationNumber.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir sayı gir.'**
  String get validationNumber;

  /// No description provided for @validationMileageRange.
  ///
  /// In tr, this message translates to:
  /// **'0 ile 2.000.000 arasında olmalı.'**
  String get validationMileageRange;

  /// No description provided for @validationMinLength.
  ///
  /// In tr, this message translates to:
  /// **'En az {min} karakter olmalı.'**
  String validationMinLength(int min);

  /// No description provided for @validationConsent.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için onay vermelisin.'**
  String get validationConsent;

  /// No description provided for @validationYear.
  ///
  /// In tr, this message translates to:
  /// **'{min}–{max} arasında bir yıl gir.'**
  String validationYear(int min, int max);

  /// No description provided for @navHome.
  ///
  /// In tr, this message translates to:
  /// **'Ana Sayfa'**
  String get navHome;

  /// No description provided for @navGarage.
  ///
  /// In tr, this message translates to:
  /// **'Garajım'**
  String get navGarage;

  /// No description provided for @navCommunity.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk'**
  String get navCommunity;

  /// No description provided for @navNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In tr, this message translates to:
  /// **'Günaydın, {name}'**
  String homeGreetingMorning(String name);

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In tr, this message translates to:
  /// **'İyi günler, {name}'**
  String homeGreetingAfternoon(String name);

  /// No description provided for @homeGreetingEvening.
  ///
  /// In tr, this message translates to:
  /// **'İyi akşamlar, {name}'**
  String homeGreetingEvening(String name);

  /// No description provided for @homeMileageUpdated.
  ///
  /// In tr, this message translates to:
  /// **'{when} güncellendi'**
  String homeMileageUpdated(String when);

  /// No description provided for @homeTrackingScore.
  ///
  /// In tr, this message translates to:
  /// **'Bakım takibi'**
  String get homeTrackingScore;

  /// No description provided for @homeTrackingScoreHint.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı bakım planlarının güncelliği'**
  String get homeTrackingScoreHint;

  /// No description provided for @homeNextService.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki bakım'**
  String get homeNextService;

  /// No description provided for @homeNoPlans.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bakım planı yok'**
  String get homeNoPlans;

  /// No description provided for @homeNoPlansBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir bakım kaydı ekle ve aralığını belirle; sıradaki bakımı burada görürsün.'**
  String get homeNoPlansBody;

  /// No description provided for @homeOverdueCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 gecikmiş bakım} other{{count} gecikmiş bakım}}'**
  String homeOverdueCount(int count);

  /// No description provided for @homeAllGood.
  ///
  /// In tr, this message translates to:
  /// **'Tüm planlar güncel'**
  String get homeAllGood;

  /// No description provided for @homeQuickMileage.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre'**
  String get homeQuickMileage;

  /// No description provided for @homeQuickMaintenance.
  ///
  /// In tr, this message translates to:
  /// **'Bakım ekle'**
  String get homeQuickMaintenance;

  /// No description provided for @homeQuickIssue.
  ///
  /// In tr, this message translates to:
  /// **'Sorun paylaş'**
  String get homeQuickIssue;

  /// No description provided for @homeQuickReminders.
  ///
  /// In tr, this message translates to:
  /// **'Takvim'**
  String get homeQuickReminders;

  /// No description provided for @homeRecentActivity.
  ///
  /// In tr, this message translates to:
  /// **'Son işlemler'**
  String get homeRecentActivity;

  /// No description provided for @homeNoActivity.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bakım kaydı yok.'**
  String get homeNoActivity;

  /// No description provided for @homeCommunityForYou.
  ///
  /// In tr, this message translates to:
  /// **'{model} sahiplerinden'**
  String homeCommunityForYou(String model);

  /// No description provided for @homeNoCommunity.
  ///
  /// In tr, this message translates to:
  /// **'Aracınla ilgili henüz paylaşım yok. İlk soruyu sen sor.'**
  String get homeNoCommunity;

  /// No description provided for @homeEmptyGarageTitle.
  ///
  /// In tr, this message translates to:
  /// **'Garajın seni bekliyor'**
  String get homeEmptyGarageTitle;

  /// No description provided for @homeEmptyGarageBody.
  ///
  /// In tr, this message translates to:
  /// **'İlk aracını ekle; bakım geçmişini, hatırlatmaları ve sana uygun topluluk paylaşımlarını burada gör.'**
  String get homeEmptyGarageBody;

  /// No description provided for @homeAddFirstVehicle.
  ///
  /// In tr, this message translates to:
  /// **'İlk aracını ekle'**
  String get homeAddFirstVehicle;

  /// No description provided for @homeStaleMileage.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre {days} gündür güncellenmedi. Hatırlatmaların doğruluğu için güncelle.'**
  String homeStaleMileage(int days);

  /// No description provided for @homeUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Güncelle'**
  String get homeUpdate;

  /// No description provided for @homeVerifyBanner.
  ///
  /// In tr, this message translates to:
  /// **'Toplulukta paylaşım yapmak için e-postanı doğrula.'**
  String get homeVerifyBanner;

  /// No description provided for @scoreExplainTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bakım takip puanı nasıl hesaplanır?'**
  String get scoreExplainTitle;

  /// No description provided for @scoreExplainBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu puan aracının mekanik sağlığını veya arıza olasılığını göstermez. Yalnızca kayıtlı bakım planlarının ne kadar güncel olduğunu özetler.'**
  String get scoreExplainBody;

  /// No description provided for @scoreExplainFormula.
  ///
  /// In tr, this message translates to:
  /// **'Her plan durumuna göre puanlanır ve ortalaması alınır:'**
  String get scoreExplainFormula;

  /// No description provided for @scoreExplainExcluded.
  ///
  /// In tr, this message translates to:
  /// **'Yetersiz verili {count} plan hesaba katılmadı.'**
  String scoreExplainExcluded(int count);

  /// No description provided for @scoreExplainNone.
  ///
  /// In tr, this message translates to:
  /// **'Puan hesaplamak için en az bir planın son bakım bilgisi olmalı.'**
  String get scoreExplainNone;

  /// No description provided for @statusOk.
  ///
  /// In tr, this message translates to:
  /// **'Güncel'**
  String get statusOk;

  /// No description provided for @statusUpcoming.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşıyor'**
  String get statusUpcoming;

  /// No description provided for @statusDue.
  ///
  /// In tr, this message translates to:
  /// **'Zamanı geldi'**
  String get statusDue;

  /// No description provided for @statusOverdue.
  ///
  /// In tr, this message translates to:
  /// **'Gecikmiş'**
  String get statusOverdue;

  /// No description provided for @statusInsufficient.
  ///
  /// In tr, this message translates to:
  /// **'Yetersiz veri'**
  String get statusInsufficient;

  /// No description provided for @reminderKmLeft.
  ///
  /// In tr, this message translates to:
  /// **'{km} km kaldı'**
  String reminderKmLeft(String km);

  /// No description provided for @reminderKmOver.
  ///
  /// In tr, this message translates to:
  /// **'{km} km geçti'**
  String reminderKmOver(String km);

  /// No description provided for @reminderDaysLeft.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{bugün} =1{1 gün kaldı} other{{count} gün kaldı}}'**
  String reminderDaysLeft(int count);

  /// No description provided for @reminderDaysOver.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 gün geçti} other{{count} gün geçti}}'**
  String reminderDaysOver(int count);

  /// No description provided for @reminderTriggeredMileage.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre eşiği'**
  String get reminderTriggeredMileage;

  /// No description provided for @reminderTriggeredDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih eşiği'**
  String get reminderTriggeredDate;

  /// No description provided for @reminderTriggeredBoth.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre ve tarih eşiği'**
  String get reminderTriggeredBoth;

  /// No description provided for @reminderEstimated.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini: {date} civarı'**
  String reminderEstimated(String date);

  /// No description provided for @reminderEstimatedHint.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama günlük kilometrene göre tahmin.'**
  String get reminderEstimatedHint;

  /// No description provided for @reminderLastService.
  ///
  /// In tr, this message translates to:
  /// **'Son bakım: {date} · {km}'**
  String reminderLastService(String date, String km);

  /// No description provided for @reminderNoLastService.
  ///
  /// In tr, this message translates to:
  /// **'Son bakım kaydı yok'**
  String get reminderNoLastService;

  /// No description provided for @reminderInterval.
  ///
  /// In tr, this message translates to:
  /// **'Aralık: {value}'**
  String reminderInterval(String value);

  /// No description provided for @reminderEveryKm.
  ///
  /// In tr, this message translates to:
  /// **'{km} km'**
  String reminderEveryKm(String km);

  /// No description provided for @reminderEveryMonths.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 ay} other{{count} ay}}'**
  String reminderEveryMonths(int count);

  /// No description provided for @reminderWarnStale.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre bilgisi eski olabilir.'**
  String get reminderWarnStale;

  /// No description provided for @reminderWarnMissingMileage.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre bilgisi eksik.'**
  String get reminderWarnMissingMileage;

  /// No description provided for @reminderWarnNoLast.
  ///
  /// In tr, this message translates to:
  /// **'Bu kategori için bakım kaydı ekle.'**
  String get reminderWarnNoLast;

  /// No description provided for @remindersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bakım takvimi'**
  String get remindersTitle;

  /// No description provided for @remindersEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Takip edilen bakım planı yok'**
  String get remindersEmpty;

  /// No description provided for @remindersEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir kategori için aralık belirle; tarih ve kilometreye göre birlikte izleyelim.'**
  String get remindersEmptyBody;

  /// No description provided for @remindersAddPlan.
  ///
  /// In tr, this message translates to:
  /// **'Plan ekle'**
  String get remindersAddPlan;

  /// No description provided for @remindersSectionAttention.
  ///
  /// In tr, this message translates to:
  /// **'Dikkat gerektirenler'**
  String get remindersSectionAttention;

  /// No description provided for @remindersSectionUpcoming.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşanlar'**
  String get remindersSectionUpcoming;

  /// No description provided for @remindersSectionOk.
  ///
  /// In tr, this message translates to:
  /// **'Güncel olanlar'**
  String get remindersSectionOk;

  /// No description provided for @remindersSectionUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Yetersiz veri'**
  String get remindersSectionUnknown;

  /// No description provided for @planTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bakım aralığı'**
  String get planTitle;

  /// No description provided for @planSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Aralıkları sen belirlersin. Öneriler genel başlangıç değerleridir, üretici verisi değildir — kullanım kılavuzunu kontrol et.'**
  String get planSubtitle;

  /// No description provided for @planIntervalKm.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre aralığı'**
  String get planIntervalKm;

  /// No description provided for @planIntervalMonths.
  ///
  /// In tr, this message translates to:
  /// **'Zaman aralığı (ay)'**
  String get planIntervalMonths;

  /// No description provided for @planSuggested.
  ///
  /// In tr, this message translates to:
  /// **'Genel öneri: {value}'**
  String planSuggested(String value);

  /// No description provided for @planUseSuggested.
  ///
  /// In tr, this message translates to:
  /// **'Öneriyi kullan'**
  String get planUseSuggested;

  /// No description provided for @planNeedOne.
  ///
  /// In tr, this message translates to:
  /// **'En az bir aralık belirle.'**
  String get planNeedOne;

  /// No description provided for @planRemove.
  ///
  /// In tr, this message translates to:
  /// **'Planı kaldır'**
  String get planRemove;

  /// No description provided for @planCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get planCategory;

  /// No description provided for @planSaved.
  ///
  /// In tr, this message translates to:
  /// **'Bakım planı kaydedildi'**
  String get planSaved;

  /// No description provided for @garageTitle.
  ///
  /// In tr, this message translates to:
  /// **'Garajım'**
  String get garageTitle;

  /// No description provided for @garageAdd.
  ///
  /// In tr, this message translates to:
  /// **'Araç ekle'**
  String get garageAdd;

  /// No description provided for @garageActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif araç'**
  String get garageActive;

  /// No description provided for @garageMakeActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif yap'**
  String get garageMakeActive;

  /// No description provided for @garageEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Garajında henüz araç yok'**
  String get garageEmpty;

  /// No description provided for @garageEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Araç eklemek yaklaşık bir dakika sürer. Plaka gibi bilgiler sadece sana görünür.'**
  String get garageEmptyBody;

  /// No description provided for @garageDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aracı sil'**
  String get garageDeleteTitle;

  /// No description provided for @garageDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} ve ona ait tüm bakım kayıtları, planlar ve kilometre geçmişi kalıcı olarak silinecek. Topluluk gönderilerin kalır.'**
  String garageDeleteBody(String name);

  /// No description provided for @garageVehicleDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Araç silindi'**
  String get garageVehicleDeleted;

  /// No description provided for @vehicleDetails.
  ///
  /// In tr, this message translates to:
  /// **'Araç bilgileri'**
  String get vehicleDetails;

  /// No description provided for @vehicleMileage.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre'**
  String get vehicleMileage;

  /// No description provided for @vehicleYear.
  ///
  /// In tr, this message translates to:
  /// **'Model yılı'**
  String get vehicleYear;

  /// No description provided for @vehicleTrim.
  ///
  /// In tr, this message translates to:
  /// **'Donanım paketi'**
  String get vehicleTrim;

  /// No description provided for @vehicleEngine.
  ///
  /// In tr, this message translates to:
  /// **'Motor'**
  String get vehicleEngine;

  /// No description provided for @vehicleFuel.
  ///
  /// In tr, this message translates to:
  /// **'Yakıt'**
  String get vehicleFuel;

  /// No description provided for @vehicleTransmission.
  ///
  /// In tr, this message translates to:
  /// **'Şanzıman'**
  String get vehicleTransmission;

  /// No description provided for @vehicleColor.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get vehicleColor;

  /// No description provided for @vehiclePlate.
  ///
  /// In tr, this message translates to:
  /// **'Plaka'**
  String get vehiclePlate;

  /// No description provided for @vehicleNotes.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel not'**
  String get vehicleNotes;

  /// No description provided for @vehiclePrivate.
  ///
  /// In tr, this message translates to:
  /// **'Sadece sen görürsün'**
  String get vehiclePrivate;

  /// No description provided for @vehiclePhotoChange.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı değiştir'**
  String get vehiclePhotoChange;

  /// No description provided for @vehiclePhotoAdd.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get vehiclePhotoAdd;

  /// No description provided for @vehiclePhotoUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf güncellendi'**
  String get vehiclePhotoUpdated;

  /// No description provided for @vehicleMaintenance.
  ///
  /// In tr, this message translates to:
  /// **'Bakım geçmişi'**
  String get vehicleMaintenance;

  /// No description provided for @vehicleReminders.
  ///
  /// In tr, this message translates to:
  /// **'Bakım takvimi'**
  String get vehicleReminders;

  /// No description provided for @vehicleMileageHistory.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre geçmişi'**
  String get vehicleMileageHistory;

  /// No description provided for @vehicleCosts.
  ///
  /// In tr, this message translates to:
  /// **'Giderler'**
  String get vehicleCosts;

  /// No description provided for @fuelGasoline.
  ///
  /// In tr, this message translates to:
  /// **'Benzin'**
  String get fuelGasoline;

  /// No description provided for @fuelDiesel.
  ///
  /// In tr, this message translates to:
  /// **'Dizel'**
  String get fuelDiesel;

  /// No description provided for @fuelLpg.
  ///
  /// In tr, this message translates to:
  /// **'LPG'**
  String get fuelLpg;

  /// No description provided for @fuelHybrid.
  ///
  /// In tr, this message translates to:
  /// **'Hibrit'**
  String get fuelHybrid;

  /// No description provided for @fuelElectric.
  ///
  /// In tr, this message translates to:
  /// **'Elektrik'**
  String get fuelElectric;

  /// No description provided for @fuelOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get fuelOther;

  /// No description provided for @transManual.
  ///
  /// In tr, this message translates to:
  /// **'Manuel'**
  String get transManual;

  /// No description provided for @transAutomatic.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik'**
  String get transAutomatic;

  /// No description provided for @transDct.
  ///
  /// In tr, this message translates to:
  /// **'Çift kavrama'**
  String get transDct;

  /// No description provided for @transCvt.
  ///
  /// In tr, this message translates to:
  /// **'CVT'**
  String get transCvt;

  /// No description provided for @transOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get transOther;

  /// No description provided for @wizardStepMake.
  ///
  /// In tr, this message translates to:
  /// **'Marka'**
  String get wizardStepMake;

  /// No description provided for @wizardStepModel.
  ///
  /// In tr, this message translates to:
  /// **'Model'**
  String get wizardStepModel;

  /// No description provided for @wizardStepSpecs.
  ///
  /// In tr, this message translates to:
  /// **'Özellikler'**
  String get wizardStepSpecs;

  /// No description provided for @wizardStepMileage.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre'**
  String get wizardStepMileage;

  /// No description provided for @wizardStepSummary.
  ///
  /// In tr, this message translates to:
  /// **'Özet'**
  String get wizardStepSummary;

  /// No description provided for @wizardMakeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aracının markası'**
  String get wizardMakeTitle;

  /// No description provided for @wizardModelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hangi model?'**
  String get wizardModelTitle;

  /// No description provided for @wizardSpecsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yıl ve teknik özellikler'**
  String get wizardSpecsTitle;

  /// No description provided for @wizardMileageTitle.
  ///
  /// In tr, this message translates to:
  /// **'Güncel kilometre'**
  String get wizardMileageTitle;

  /// No description provided for @wizardMileageBody.
  ///
  /// In tr, this message translates to:
  /// **'Göstergedeki değeri gir. Uygulama kilometreyi kendisi okuyamaz; düzenli güncellemen hatırlatmaların doğruluğunu artırır.'**
  String get wizardMileageBody;

  /// No description provided for @wizardSummaryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ve özet'**
  String get wizardSummaryTitle;

  /// No description provided for @wizardSearchMake.
  ///
  /// In tr, this message translates to:
  /// **'Marka ara'**
  String get wizardSearchMake;

  /// No description provided for @wizardSearchModel.
  ///
  /// In tr, this message translates to:
  /// **'Model ara'**
  String get wizardSearchModel;

  /// No description provided for @wizardManualMake.
  ///
  /// In tr, this message translates to:
  /// **'Listede yok — markayı kendim yazacağım'**
  String get wizardManualMake;

  /// No description provided for @wizardManualModel.
  ///
  /// In tr, this message translates to:
  /// **'Listede yok — modeli kendim yazacağım'**
  String get wizardManualModel;

  /// No description provided for @wizardCatalogNote.
  ///
  /// In tr, this message translates to:
  /// **'Katalog, Türkiye\'de yaygın binek araçlardan oluşan bir başlangıç listesidir; doğrulanmış üretici verisi değildir.'**
  String get wizardCatalogNote;

  /// No description provided for @wizardMakeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Marka adı'**
  String get wizardMakeLabel;

  /// No description provided for @wizardModelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Model adı'**
  String get wizardModelLabel;

  /// No description provided for @wizardPrivacyNote.
  ///
  /// In tr, this message translates to:
  /// **'Plaka ve kişisel not yalnızca sana görünür; toplulukta paylaşılmaz.'**
  String get wizardPrivacyNote;

  /// No description provided for @wizardSave.
  ///
  /// In tr, this message translates to:
  /// **'Aracı kaydet'**
  String get wizardSave;

  /// No description provided for @wizardSaved.
  ///
  /// In tr, this message translates to:
  /// **'Araç garajına eklendi'**
  String get wizardSaved;

  /// No description provided for @wizardEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aracı düzenle'**
  String get wizardEditTitle;

  /// No description provided for @mileageSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kilometreyi güncelle'**
  String get mileageSheetTitle;

  /// No description provided for @mileageSheetCurrent.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut: {km}'**
  String mileageSheetCurrent(String km);

  /// No description provided for @mileageSheetCorrection.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir düzeltme (yanlış girilmiş değeri düzeltiyorum)'**
  String get mileageSheetCorrection;

  /// No description provided for @mileageSheetUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre güncellendi'**
  String get mileageSheetUpdated;

  /// No description provided for @mileageSheetLowerWarn.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre normalde azalmaz. Önceki değer yanlış girildiyse düzeltme olarak işaretle.'**
  String get mileageSheetLowerWarn;

  /// No description provided for @mileageSourceManual.
  ///
  /// In tr, this message translates to:
  /// **'Manuel'**
  String get mileageSourceManual;

  /// No description provided for @mileageSourceMaintenance.
  ///
  /// In tr, this message translates to:
  /// **'Bakım kaydı'**
  String get mileageSourceMaintenance;

  /// No description provided for @mileageSourceCorrection.
  ///
  /// In tr, this message translates to:
  /// **'Düzeltme'**
  String get mileageSourceCorrection;

  /// No description provided for @mileageSourceInitial.
  ///
  /// In tr, this message translates to:
  /// **'İlk kayıt'**
  String get mileageSourceInitial;

  /// No description provided for @mileageSourceDemo.
  ///
  /// In tr, this message translates to:
  /// **'Demo'**
  String get mileageSourceDemo;

  /// No description provided for @maintenanceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bakım geçmişi'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceAdd.
  ///
  /// In tr, this message translates to:
  /// **'Bakım ekle'**
  String get maintenanceAdd;

  /// No description provided for @maintenanceEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bakımı düzenle'**
  String get maintenanceEditTitle;

  /// No description provided for @maintenanceNewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bakım kaydı'**
  String get maintenanceNewTitle;

  /// No description provided for @maintenanceEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bakım kaydı yok'**
  String get maintenanceEmpty;

  /// No description provided for @maintenanceEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş bakımlarını da ekleyebilirsin; hatırlatmalar son kayda göre hesaplanır.'**
  String get maintenanceEmptyBody;

  /// No description provided for @maintenanceFilter.
  ///
  /// In tr, this message translates to:
  /// **'Filtrele'**
  String get maintenanceFilter;

  /// No description provided for @maintenanceFilterCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get maintenanceFilterCategory;

  /// No description provided for @maintenanceFilterDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih aralığı'**
  String get maintenanceFilterDate;

  /// No description provided for @maintenanceFilterMileage.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre aralığı'**
  String get maintenanceFilterMileage;

  /// No description provided for @maintenanceFilterMin.
  ///
  /// In tr, this message translates to:
  /// **'En az'**
  String get maintenanceFilterMin;

  /// No description provided for @maintenanceFilterMax.
  ///
  /// In tr, this message translates to:
  /// **'En çok'**
  String get maintenanceFilterMax;

  /// No description provided for @maintenanceFilterNoResults.
  ///
  /// In tr, this message translates to:
  /// **'Filtrelere uyan kayıt yok.'**
  String get maintenanceFilterNoResults;

  /// No description provided for @maintenanceCategory.
  ///
  /// In tr, this message translates to:
  /// **'İşlem türü'**
  String get maintenanceCategory;

  /// No description provided for @maintenanceDate.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tarihi'**
  String get maintenanceDate;

  /// No description provided for @maintenanceMileage.
  ///
  /// In tr, this message translates to:
  /// **'İşlem kilometresi'**
  String get maintenanceMileage;

  /// No description provided for @maintenanceService.
  ///
  /// In tr, this message translates to:
  /// **'Servis'**
  String get maintenanceService;

  /// No description provided for @maintenanceServiceHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. yetkili servis, usta adı'**
  String get maintenanceServiceHint;

  /// No description provided for @maintenanceCost.
  ///
  /// In tr, this message translates to:
  /// **'Ücret'**
  String get maintenanceCost;

  /// No description provided for @maintenanceNotes.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get maintenanceNotes;

  /// No description provided for @maintenanceDocument.
  ///
  /// In tr, this message translates to:
  /// **'Fatura / belge'**
  String get maintenanceDocument;

  /// No description provided for @maintenanceDocumentAdd.
  ///
  /// In tr, this message translates to:
  /// **'Belge ekle'**
  String get maintenanceDocumentAdd;

  /// No description provided for @maintenanceDocumentAttached.
  ///
  /// In tr, this message translates to:
  /// **'Belge eklendi'**
  String get maintenanceDocumentAttached;

  /// No description provided for @maintenanceDocumentOpen.
  ///
  /// In tr, this message translates to:
  /// **'Belgeyi görüntüle'**
  String get maintenanceDocumentOpen;

  /// No description provided for @maintenanceNextDue.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki bakım (isteğe bağlı)'**
  String get maintenanceNextDue;

  /// No description provided for @maintenanceNextDueHint.
  ///
  /// In tr, this message translates to:
  /// **'Servisin belirttiği bir değer varsa gir; yoksa planın aralığı kullanılır.'**
  String get maintenanceNextDueHint;

  /// No description provided for @maintenanceNextDate.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki tarih'**
  String get maintenanceNextDate;

  /// No description provided for @maintenanceNextMileage.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki kilometre'**
  String get maintenanceNextMileage;

  /// No description provided for @maintenanceSource.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt kaynağı'**
  String get maintenanceSource;

  /// No description provided for @maintenanceSourceManual.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı girişi'**
  String get maintenanceSourceManual;

  /// No description provided for @maintenanceSourceDemo.
  ///
  /// In tr, this message translates to:
  /// **'Demo verisi'**
  String get maintenanceSourceDemo;

  /// No description provided for @maintenanceSourceImport.
  ///
  /// In tr, this message translates to:
  /// **'İçe aktarma'**
  String get maintenanceSourceImport;

  /// No description provided for @maintenanceCreated.
  ///
  /// In tr, this message translates to:
  /// **'Oluşturulma: {date}'**
  String maintenanceCreated(String date);

  /// No description provided for @maintenanceUpdatedAt.
  ///
  /// In tr, this message translates to:
  /// **'Güncellenme: {date}'**
  String maintenanceUpdatedAt(String date);

  /// No description provided for @maintenanceSaved.
  ///
  /// In tr, this message translates to:
  /// **'Bakım kaydedildi'**
  String get maintenanceSaved;

  /// No description provided for @maintenanceDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı sil'**
  String get maintenanceDeleteTitle;

  /// No description provided for @maintenanceDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu bakım kaydı silinecek ve hatırlatmalar kalan kayıtlara göre yeniden hesaplanacak.'**
  String get maintenanceDeleteBody;

  /// No description provided for @maintenanceDetail.
  ///
  /// In tr, this message translates to:
  /// **'Bakım detayı'**
  String get maintenanceDetail;

  /// No description provided for @maintenanceSetReminder.
  ///
  /// In tr, this message translates to:
  /// **'Bu kategori için hatırlatma kur'**
  String get maintenanceSetReminder;

  /// No description provided for @maintenanceSaveAnyway.
  ///
  /// In tr, this message translates to:
  /// **'Yine de kaydet'**
  String get maintenanceSaveAnyway;

  /// No description provided for @maintenanceWarnOrder.
  ///
  /// In tr, this message translates to:
  /// **'Bu kaydın kilometresi, tarih sırasına göre diğer kayıtlarla tutarsız görünüyor.'**
  String get maintenanceWarnOrder;

  /// No description provided for @maintenanceWarnBumped.
  ///
  /// In tr, this message translates to:
  /// **'Aracın kilometresi bu kayda göre güncellendi.'**
  String get maintenanceWarnBumped;

  /// No description provided for @maintenanceCustomCategory.
  ///
  /// In tr, this message translates to:
  /// **'Özel kategori oluştur'**
  String get maintenanceCustomCategory;

  /// No description provided for @maintenanceCustomCategoryLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kategori adı'**
  String get maintenanceCustomCategoryLabel;

  /// No description provided for @maintenanceTotalCost.
  ///
  /// In tr, this message translates to:
  /// **'Toplam gider'**
  String get maintenanceTotalCost;

  /// No description provided for @maintenanceCostLast12.
  ///
  /// In tr, this message translates to:
  /// **'Son 12 ay'**
  String get maintenanceCostLast12;

  /// No description provided for @maintenanceCostRecords.
  ///
  /// In tr, this message translates to:
  /// **'{count} kayıtta ücret girildi'**
  String maintenanceCostRecords(int count);

  /// No description provided for @maintenanceCostEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Ücret girilmiş kayıt yok.'**
  String get maintenanceCostEmpty;

  /// No description provided for @communityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk'**
  String get communityTitle;

  /// No description provided for @communityForMyCar.
  ///
  /// In tr, this message translates to:
  /// **'Aracım için'**
  String get communityForMyCar;

  /// No description provided for @communityAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get communityAll;

  /// No description provided for @communitySaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilenler'**
  String get communitySaved;

  /// No description provided for @communityMine.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşımlarım'**
  String get communityMine;

  /// No description provided for @communityRecent.
  ///
  /// In tr, this message translates to:
  /// **'En yeni'**
  String get communityRecent;

  /// No description provided for @communityActivity.
  ///
  /// In tr, this message translates to:
  /// **'Son hareket'**
  String get communityActivity;

  /// No description provided for @communityHelpful.
  ///
  /// In tr, this message translates to:
  /// **'En faydalı'**
  String get communityHelpful;

  /// No description provided for @communitySolved.
  ///
  /// In tr, this message translates to:
  /// **'Çözülen'**
  String get communitySolved;

  /// No description provided for @communityOpen.
  ///
  /// In tr, this message translates to:
  /// **'Cevap bekleyen'**
  String get communityOpen;

  /// No description provided for @communitySearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Belirti, model veya sorun ara'**
  String get communitySearchHint;

  /// No description provided for @communityFilters.
  ///
  /// In tr, this message translates to:
  /// **'Filtreler'**
  String get communityFilters;

  /// No description provided for @communityFilterMake.
  ///
  /// In tr, this message translates to:
  /// **'Marka'**
  String get communityFilterMake;

  /// No description provided for @communityFilterCategory.
  ///
  /// In tr, this message translates to:
  /// **'Belirti kategorisi'**
  String get communityFilterCategory;

  /// No description provided for @communityFilterTag.
  ///
  /// In tr, this message translates to:
  /// **'Belirti'**
  String get communityFilterTag;

  /// No description provided for @communityFilterType.
  ///
  /// In tr, this message translates to:
  /// **'Gönderi türü'**
  String get communityFilterType;

  /// No description provided for @communityEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu filtrelere uygun paylaşım yok'**
  String get communityEmpty;

  /// No description provided for @communityEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Filtreleri değiştir ya da deneyimini ilk sen paylaş.'**
  String get communityEmptyBody;

  /// No description provided for @communityNoActiveVehicle.
  ///
  /// In tr, this message translates to:
  /// **'Aracına uygun paylaşımları görmek için önce garajına bir araç ekle.'**
  String get communityNoActiveVehicle;

  /// No description provided for @communityNewPost.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get communityNewPost;

  /// No description provided for @communityDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk deneyimleri profesyonel servis teşhisinin yerine geçmez. Fren, direksiyon ve diğer güvenlik sistemlerindeki sorunlarda aracını yetkin bir servise kontrol ettir.'**
  String get communityDisclaimer;

  /// No description provided for @postTypeIssue.
  ///
  /// In tr, this message translates to:
  /// **'Arıza / sorun'**
  String get postTypeIssue;

  /// No description provided for @postTypeSolution.
  ///
  /// In tr, this message translates to:
  /// **'Çözüm deneyimi'**
  String get postTypeSolution;

  /// No description provided for @postTypeMaintenance.
  ///
  /// In tr, this message translates to:
  /// **'Bakım deneyimi'**
  String get postTypeMaintenance;

  /// No description provided for @postTypeQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Genel soru'**
  String get postTypeQuestion;

  /// No description provided for @postSolved.
  ///
  /// In tr, this message translates to:
  /// **'Çözüldü'**
  String get postSolved;

  /// No description provided for @postOpen.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get postOpen;

  /// No description provided for @postReplies.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Yanıt yok} =1{1 yanıt} other{{count} yanıt}}'**
  String postReplies(int count);

  /// No description provided for @postHelpful.
  ///
  /// In tr, this message translates to:
  /// **'Faydalı'**
  String get postHelpful;

  /// No description provided for @postSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get postSave;

  /// No description provided for @postSavedState.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi'**
  String get postSavedState;

  /// No description provided for @postReport.
  ///
  /// In tr, this message translates to:
  /// **'Bildir'**
  String get postReport;

  /// No description provided for @postAtMileage.
  ///
  /// In tr, this message translates to:
  /// **'{km} km\'de'**
  String postAtMileage(String km);

  /// No description provided for @postConditions.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman oluyor'**
  String get postConditions;

  /// No description provided for @postServiceAction.
  ///
  /// In tr, this message translates to:
  /// **'Yapılan işlem'**
  String get postServiceAction;

  /// No description provided for @postOutcome.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç'**
  String get postOutcome;

  /// No description provided for @postSolution.
  ///
  /// In tr, this message translates to:
  /// **'Çözüm'**
  String get postSolution;

  /// No description provided for @postMarkSolved.
  ///
  /// In tr, this message translates to:
  /// **'Çözüldü olarak işaretle'**
  String get postMarkSolved;

  /// No description provided for @postReopen.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden aç'**
  String get postReopen;

  /// No description provided for @postSolveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sorun nasıl çözüldü?'**
  String get postSolveTitle;

  /// No description provided for @postSolveHint.
  ///
  /// In tr, this message translates to:
  /// **'Yapılan işlemi ve sonucu kısaca anlat; benzer sorunu yaşayanlara yol gösterir.'**
  String get postSolveHint;

  /// No description provided for @postSolveAccepted.
  ///
  /// In tr, this message translates to:
  /// **'Bu yanıt çözüme götürdü'**
  String get postSolveAccepted;

  /// No description provided for @postSimilar.
  ///
  /// In tr, this message translates to:
  /// **'Benzer sorunlar'**
  String get postSimilar;

  /// No description provided for @postSimilarSeeAll.
  ///
  /// In tr, this message translates to:
  /// **'Neden önerildi?'**
  String get postSimilarSeeAll;

  /// No description provided for @postWriteReply.
  ///
  /// In tr, this message translates to:
  /// **'Yanıt yaz'**
  String get postWriteReply;

  /// No description provided for @postReplySend.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get postReplySend;

  /// No description provided for @postNoReplies.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yanıt yok. Deneyimin varsa ilk yanıtı sen yaz.'**
  String get postNoReplies;

  /// No description provided for @postDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gönderiyi sil'**
  String get postDeleteTitle;

  /// No description provided for @postDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'Gönderi ve altındaki tüm yanıtlar kalıcı olarak silinecek.'**
  String get postDeleteBody;

  /// No description provided for @postDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Gönderi silindi'**
  String get postDeleted;

  /// No description provided for @postReplyDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Yanıt silindi'**
  String get postReplyDeleted;

  /// No description provided for @postAcceptedReply.
  ///
  /// In tr, this message translates to:
  /// **'Çözüme götüren yanıt'**
  String get postAcceptedReply;

  /// No description provided for @postCannotHelpOwn.
  ///
  /// In tr, this message translates to:
  /// **'Kendi içeriğini faydalı olarak işaretleyemezsin.'**
  String get postCannotHelpOwn;

  /// No description provided for @postReportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Neden bildiriyorsun?'**
  String get postReportTitle;

  /// No description provided for @postReportSpam.
  ///
  /// In tr, this message translates to:
  /// **'Spam veya reklam'**
  String get postReportSpam;

  /// No description provided for @postReportAbuse.
  ///
  /// In tr, this message translates to:
  /// **'Hakaret veya taciz'**
  String get postReportAbuse;

  /// No description provided for @postReportPersonal.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel bilgi içeriyor'**
  String get postReportPersonal;

  /// No description provided for @postReportDangerous.
  ///
  /// In tr, this message translates to:
  /// **'Tehlikeli tavsiye'**
  String get postReportDangerous;

  /// No description provided for @postReportOffTopic.
  ///
  /// In tr, this message translates to:
  /// **'Konu dışı'**
  String get postReportOffTopic;

  /// No description provided for @postReportOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get postReportOther;

  /// No description provided for @postReportDetails.
  ///
  /// In tr, this message translates to:
  /// **'Ek açıklama'**
  String get postReportDetails;

  /// No description provided for @postReportSent.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimin moderatörlere iletildi. Teşekkürler.'**
  String get postReportSent;

  /// No description provided for @postReportDuplicate.
  ///
  /// In tr, this message translates to:
  /// **'Bu içeriği daha önce bildirmiştin.'**
  String get postReportDuplicate;

  /// No description provided for @postPersonalMasked.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşımındaki kişisel bilgiler (telefon, e-posta, plaka, şasi no) otomatik olarak gizlendi.'**
  String get postPersonalMasked;

  /// No description provided for @composeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Deneyimini paylaş'**
  String get composeTitle;

  /// No description provided for @composeVehicle.
  ///
  /// In tr, this message translates to:
  /// **'İlgili araç'**
  String get composeVehicle;

  /// No description provided for @composeType.
  ///
  /// In tr, this message translates to:
  /// **'Gönderi türü'**
  String get composeType;

  /// No description provided for @composeTitleField.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get composeTitleField;

  /// No description provided for @composeTitleHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Fren yaparken direksiyonda titreşim'**
  String get composeTitleHint;

  /// No description provided for @composeBody.
  ///
  /// In tr, this message translates to:
  /// **'Sorunu anlat'**
  String get composeBody;

  /// No description provided for @composeBodyHint.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman başladı, nasıl hissettiriyor, neler denedin?'**
  String get composeBodyHint;

  /// No description provided for @composeCategory.
  ///
  /// In tr, this message translates to:
  /// **'Belirti kategorisi'**
  String get composeCategory;

  /// No description provided for @composeTags.
  ///
  /// In tr, this message translates to:
  /// **'Belirtiler'**
  String get composeTags;

  /// No description provided for @composeConditions.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman oluyor?'**
  String get composeConditions;

  /// No description provided for @composeMileage.
  ///
  /// In tr, this message translates to:
  /// **'Sorunun yaşandığı kilometre'**
  String get composeMileage;

  /// No description provided for @composeServiceAction.
  ///
  /// In tr, this message translates to:
  /// **'Yapılan servis işlemi'**
  String get composeServiceAction;

  /// No description provided for @composeOutcome.
  ///
  /// In tr, this message translates to:
  /// **'Elde edilen sonuç'**
  String get composeOutcome;

  /// No description provided for @composePhotos.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar'**
  String get composePhotos;

  /// No description provided for @composeAddPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get composeAddPhoto;

  /// No description provided for @composeShared.
  ///
  /// In tr, this message translates to:
  /// **'Toplulukta görünecek araç bilgileri'**
  String get composeShared;

  /// No description provided for @composeSharedHidden.
  ///
  /// In tr, this message translates to:
  /// **'Plaka, kişisel not ve iletişim bilgileri asla paylaşılmaz.'**
  String get composeSharedHidden;

  /// No description provided for @composeMileageHidden.
  ///
  /// In tr, this message translates to:
  /// **'Kilometren gizlilik ayarın nedeniyle diğer kullanıcılara gösterilmeyecek.'**
  String get composeMileageHidden;

  /// No description provided for @composePublish.
  ///
  /// In tr, this message translates to:
  /// **'Yayınla'**
  String get composePublish;

  /// No description provided for @composePublished.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşımın yayınlandı'**
  String get composePublished;

  /// No description provided for @composeSimilarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşmadan önce: benzer sorunlar'**
  String get composeSimilarTitle;

  /// No description provided for @composeSimilarBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu gönderiler aracına ve belirtilerine benziyor. Belki çözüm zaten paylaşılmıştır.'**
  String get composeSimilarBody;

  /// No description provided for @composeSimilarNone.
  ///
  /// In tr, this message translates to:
  /// **'Benzer bir paylaşım bulunamadı.'**
  String get composeSimilarNone;

  /// No description provided for @composeCheckSimilar.
  ///
  /// In tr, this message translates to:
  /// **'Benzer sorunları gör'**
  String get composeCheckSimilar;

  /// No description provided for @composeStepVehicle.
  ///
  /// In tr, this message translates to:
  /// **'Araç'**
  String get composeStepVehicle;

  /// No description provided for @composeStepProblem.
  ///
  /// In tr, this message translates to:
  /// **'Sorun'**
  String get composeStepProblem;

  /// No description provided for @composeStepDetails.
  ///
  /// In tr, this message translates to:
  /// **'Detaylar'**
  String get composeStepDetails;

  /// No description provided for @composeMaxPhotos.
  ///
  /// In tr, this message translates to:
  /// **'En fazla 4 fotoğraf ekleyebilirsin.'**
  String get composeMaxPhotos;

  /// No description provided for @similarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Benzer sorunlar'**
  String get similarTitle;

  /// No description provided for @similarScore.
  ///
  /// In tr, this message translates to:
  /// **'Benzerlik %{value}'**
  String similarScore(int value);

  /// No description provided for @similarDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Benzerlik puanı yalnızca sıralama içindir; kesin arıza teşhisi veya çözümün işe yarama ihtimali değildir.'**
  String get similarDisclaimer;

  /// No description provided for @similarWhy.
  ///
  /// In tr, this message translates to:
  /// **'Neden önerildi?'**
  String get similarWhy;

  /// No description provided for @similarReasonSameModel.
  ///
  /// In tr, this message translates to:
  /// **'Aynı marka ve model'**
  String get similarReasonSameModel;

  /// No description provided for @similarReasonSameMake.
  ///
  /// In tr, this message translates to:
  /// **'Aynı marka'**
  String get similarReasonSameMake;

  /// No description provided for @similarReasonMileage.
  ///
  /// In tr, this message translates to:
  /// **'Benzer kilometre (fark ~{km})'**
  String similarReasonMileage(String km);

  /// No description provided for @similarReasonMileageUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre bilgisi yok'**
  String get similarReasonMileageUnknown;

  /// No description provided for @similarReasonSymptoms.
  ///
  /// In tr, this message translates to:
  /// **'Ortak belirtiler: {tags}'**
  String similarReasonSymptoms(String tags);

  /// No description provided for @similarReasonConditions.
  ///
  /// In tr, this message translates to:
  /// **'Benzer koşullar: {conditions}'**
  String similarReasonConditions(String conditions);

  /// No description provided for @similarReasonText.
  ///
  /// In tr, this message translates to:
  /// **'Benzer anlatım'**
  String get similarReasonText;

  /// No description provided for @similarReasonEngine.
  ///
  /// In tr, this message translates to:
  /// **'Aynı motor'**
  String get similarReasonEngine;

  /// No description provided for @similarReasonYear.
  ///
  /// In tr, this message translates to:
  /// **'Yakın model yılı'**
  String get similarReasonYear;

  /// No description provided for @similarEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Benzer sorun bulunamadı'**
  String get similarEmpty;

  /// No description provided for @similarEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşme için marka, model, kilometre ve belirtiler birlikte değerlendirilir.'**
  String get similarEmptyBody;

  /// No description provided for @similarExpanded.
  ///
  /// In tr, this message translates to:
  /// **'Aynı modelde yeterli sonuç olmadığı için arama genişletildi.'**
  String get similarExpanded;

  /// No description provided for @similarComponents.
  ///
  /// In tr, this message translates to:
  /// **'Puan bileşenleri'**
  String get similarComponents;

  /// No description provided for @similarCompMake.
  ///
  /// In tr, this message translates to:
  /// **'Marka'**
  String get similarCompMake;

  /// No description provided for @similarCompModel.
  ///
  /// In tr, this message translates to:
  /// **'Model'**
  String get similarCompModel;

  /// No description provided for @similarCompMileage.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre'**
  String get similarCompMileage;

  /// No description provided for @similarCompSymptom.
  ///
  /// In tr, this message translates to:
  /// **'Belirti'**
  String get similarCompSymptom;

  /// No description provided for @similarSentence.
  ///
  /// In tr, this message translates to:
  /// **'Bu gönderi {parts} nedeniyle önerildi.'**
  String similarSentence(String parts);

  /// No description provided for @notificationsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü okundu yap'**
  String get notificationsMarkAll;

  /// No description provided for @notificationsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim yok'**
  String get notificationsEmpty;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bakım hatırlatmaları ve gönderilerine gelen yanıtlar burada görünür.'**
  String get notificationsEmptyBody;

  /// No description provided for @notifMaintenanceUpcoming.
  ///
  /// In tr, this message translates to:
  /// **'{vehicle}: {category} yaklaşıyor'**
  String notifMaintenanceUpcoming(String vehicle, String category);

  /// No description provided for @notifMaintenanceDue.
  ///
  /// In tr, this message translates to:
  /// **'{vehicle}: {category} zamanı geldi'**
  String notifMaintenanceDue(String vehicle, String category);

  /// No description provided for @notifMaintenanceOverdue.
  ///
  /// In tr, this message translates to:
  /// **'{vehicle}: {category} gecikti'**
  String notifMaintenanceOverdue(String vehicle, String category);

  /// No description provided for @notifMileage.
  ///
  /// In tr, this message translates to:
  /// **'{vehicle} için kilometre {days} gündür güncellenmedi'**
  String notifMileage(String vehicle, String days);

  /// No description provided for @notifReply.
  ///
  /// In tr, this message translates to:
  /// **'@{username} gönderine yanıt verdi: “{title}”'**
  String notifReply(String username, String title);

  /// No description provided for @notifSavedSolved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydettiğin “{title}” çözüldü olarak işaretlendi'**
  String notifSavedSolved(String title);

  /// No description provided for @notifSecurity.
  ///
  /// In tr, this message translates to:
  /// **'Hesap güvenliği bildirimi'**
  String get notifSecurity;

  /// No description provided for @notifToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get notifToday;

  /// No description provided for @notifEarlier.
  ///
  /// In tr, this message translates to:
  /// **'Daha önce'**
  String get notifEarlier;

  /// No description provided for @profileTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @profileEdit.
  ///
  /// In tr, this message translates to:
  /// **'Profili düzenle'**
  String get profileEdit;

  /// No description provided for @profilePosts.
  ///
  /// In tr, this message translates to:
  /// **'Gönderi'**
  String get profilePosts;

  /// No description provided for @profileSolved.
  ///
  /// In tr, this message translates to:
  /// **'Çözülen'**
  String get profileSolved;

  /// No description provided for @profileReplies.
  ///
  /// In tr, this message translates to:
  /// **'Yanıt'**
  String get profileReplies;

  /// No description provided for @profileHelpful.
  ///
  /// In tr, this message translates to:
  /// **'Faydalı'**
  String get profileHelpful;

  /// No description provided for @profileVehicles.
  ///
  /// In tr, this message translates to:
  /// **'Araçlar'**
  String get profileVehicles;

  /// No description provided for @profileMyPosts.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşımlarım'**
  String get profileMyPosts;

  /// No description provided for @profileSavedPosts.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilen gönderiler'**
  String get profileSavedPosts;

  /// No description provided for @profileContributions.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk katkıları'**
  String get profileContributions;

  /// No description provided for @profileMemberSince.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinden beri üye'**
  String profileMemberSince(String date);

  /// No description provided for @profilePublicInfo.
  ///
  /// In tr, this message translates to:
  /// **'Toplulukta görünen bilgiler'**
  String get profilePublicInfo;

  /// No description provided for @profilePrivateInfo.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca sana görünen hesap bilgileri'**
  String get profilePrivateInfo;

  /// No description provided for @profileBio.
  ///
  /// In tr, this message translates to:
  /// **'Biyografi'**
  String get profileBio;

  /// No description provided for @profileBioHint.
  ///
  /// In tr, this message translates to:
  /// **'Aracın, sürüş alışkanlıkların…'**
  String get profileBioHint;

  /// No description provided for @profilePhotoChange.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı değiştir'**
  String get profilePhotoChange;

  /// No description provided for @profileSaved.
  ///
  /// In tr, this message translates to:
  /// **'Profil güncellendi'**
  String get profileSaved;

  /// No description provided for @profileModeration.
  ///
  /// In tr, this message translates to:
  /// **'Moderasyon paneli'**
  String get profileModeration;

  /// No description provided for @profileRoleModerator.
  ///
  /// In tr, this message translates to:
  /// **'Moderatör'**
  String get profileRoleModerator;

  /// No description provided for @profileRoleAdmin.
  ///
  /// In tr, this message translates to:
  /// **'Yönetici'**
  String get profileRoleAdmin;

  /// No description provided for @profileRestricted.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın topluluk paylaşımlarına kısıtlı.'**
  String get profileRestricted;

  /// No description provided for @profileNoPosts.
  ///
  /// In tr, this message translates to:
  /// **'Henüz paylaşım yok.'**
  String get profileNoPosts;

  /// No description provided for @profileNoVehicles.
  ///
  /// In tr, this message translates to:
  /// **'Araç bilgisi paylaşılmıyor.'**
  String get profileNoVehicles;

  /// No description provided for @settingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistemi takip et'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get settingsLanguage;

  /// No description provided for @settingsNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim tercihleri'**
  String get settingsNotifications;

  /// No description provided for @settingsPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik'**
  String get settingsPrivacy;

  /// No description provided for @settingsAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap'**
  String get settingsAccount;

  /// No description provided for @settingsChangePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi değiştir'**
  String get settingsChangePassword;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı sil'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsHelp.
  ///
  /// In tr, this message translates to:
  /// **'Yardım ve destek'**
  String get settingsHelp;

  /// No description provided for @settingsAbout.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get settingsAbout;

  /// No description provided for @settingsTerms.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı sözleşmesi'**
  String get settingsTerms;

  /// No description provided for @settingsPrivacyNotice.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik bilgilendirmesi'**
  String get settingsPrivacyNotice;

  /// No description provided for @prefsMaintenance.
  ///
  /// In tr, this message translates to:
  /// **'Bakım hatırlatmaları'**
  String get prefsMaintenance;

  /// No description provided for @prefsMaintenanceSub.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan, zamanı gelen ve geciken bakımlar'**
  String get prefsMaintenanceSub;

  /// No description provided for @prefsMileage.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre güncelleme hatırlatması'**
  String get prefsMileage;

  /// No description provided for @prefsMileageSub.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre 30 günden uzun süre güncellenmediğinde'**
  String get prefsMileageSub;

  /// No description provided for @prefsReplies.
  ///
  /// In tr, this message translates to:
  /// **'Gönderilerime gelen yanıtlar'**
  String get prefsReplies;

  /// No description provided for @prefsSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydettiğim gönderilerdeki gelişmeler'**
  String get prefsSaved;

  /// No description provided for @prefsSavedSub.
  ///
  /// In tr, this message translates to:
  /// **'Kaydettiğin bir sorun çözüldüğünde'**
  String get prefsSavedSub;

  /// No description provided for @prefsSecurity.
  ///
  /// In tr, this message translates to:
  /// **'Hesap ve güvenlik'**
  String get prefsSecurity;

  /// No description provided for @prefsPush.
  ///
  /// In tr, this message translates to:
  /// **'Anlık bildirimler'**
  String get prefsPush;

  /// No description provided for @prefsPushSub.
  ///
  /// In tr, this message translates to:
  /// **'Kapalıyken bildirimler yalnızca uygulama içinde görünür'**
  String get prefsPushSub;

  /// No description provided for @prefsQuietHours.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saatler'**
  String get prefsQuietHours;

  /// No description provided for @prefsQuietHoursSub.
  ///
  /// In tr, this message translates to:
  /// **'Bu saatlerde anlık bildirim gönderilmez ({start}–{end})'**
  String prefsQuietHoursSub(String start, String end);

  /// No description provided for @prefsPushNotConfigured.
  ///
  /// In tr, this message translates to:
  /// **'Anlık bildirim (FCM) bu derlemede yapılandırılmadı; bildirimler uygulama içinde görünür.'**
  String get prefsPushNotConfigured;

  /// No description provided for @privacyShowVehicles.
  ///
  /// In tr, this message translates to:
  /// **'Araçlarımı profilimde göster'**
  String get privacyShowVehicles;

  /// No description provided for @privacyShowVehiclesSub.
  ///
  /// In tr, this message translates to:
  /// **'Sadece marka, model, yıl ve motor; plaka asla gösterilmez'**
  String get privacyShowVehiclesSub;

  /// No description provided for @privacyShowMileage.
  ///
  /// In tr, this message translates to:
  /// **'Gönderilerimde kilometreyi göster'**
  String get privacyShowMileage;

  /// No description provided for @privacyShowMileageSub.
  ///
  /// In tr, this message translates to:
  /// **'Kapalıyken kilometre yalnızca benzer sorun eşleştirmesinde kullanılır'**
  String get privacyShowMileageSub;

  /// No description provided for @privacyDataTitle.
  ///
  /// In tr, this message translates to:
  /// **'Verilerin'**
  String get privacyDataTitle;

  /// No description provided for @privacyDataBody.
  ///
  /// In tr, this message translates to:
  /// **'Bakım kayıtların, araç bilgilerin ve kilometre geçmişin yalnızca sana aittir; diğer kullanıcılar bunları göremez. Hesabını sildiğinde bu veriler kalıcı olarak silinir.'**
  String get privacyDataBody;

  /// No description provided for @passwordTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi değiştir'**
  String get passwordTitle;

  /// No description provided for @passwordCurrent.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut şifre'**
  String get passwordCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre'**
  String get passwordNew;

  /// No description provided for @passwordChanged.
  ///
  /// In tr, this message translates to:
  /// **'Şifren değiştirildi'**
  String get passwordChanged;

  /// No description provided for @deleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı sil'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In tr, this message translates to:
  /// **'Hesabını sildiğinde araçların, bakım kayıtların, kilometre geçmişin, bildirimlerin ve kendi gönderilerin kalıcı olarak silinir. Başkalarının gönderilerine yazdığın yanıtlar anonimleştirilir. Bu işlem geri alınamaz.'**
  String get deleteBody;

  /// No description provided for @deleteConfirmLabel.
  ///
  /// In tr, this message translates to:
  /// **'Onaylamak için SİL yaz'**
  String get deleteConfirmLabel;

  /// No description provided for @deleteConfirmWord.
  ///
  /// In tr, this message translates to:
  /// **'SİL'**
  String get deleteConfirmWord;

  /// No description provided for @deleteButton.
  ///
  /// In tr, this message translates to:
  /// **'Hesabımı kalıcı olarak sil'**
  String get deleteButton;

  /// No description provided for @deleteDone.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın silindi'**
  String get deleteDone;

  /// No description provided for @helpTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yardım ve destek'**
  String get helpTitle;

  /// No description provided for @helpQ1.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatmalar nasıl hesaplanıyor?'**
  String get helpQ1;

  /// No description provided for @helpA1.
  ///
  /// In tr, this message translates to:
  /// **'Her plan için son bakım kaydının tarihi ve kilometresine senin belirlediğin aralık eklenir. Tarih veya kilometre eşiklerinden hangisi önce dolarsa durum ona göre değişir.'**
  String get helpA1;

  /// No description provided for @helpQ2.
  ///
  /// In tr, this message translates to:
  /// **'Kilometremi uygulama otomatik okuyor mu?'**
  String get helpQ2;

  /// No description provided for @helpA2.
  ///
  /// In tr, this message translates to:
  /// **'Hayır. Kilometreyi göstergeden bakarak sen girersin. 30 günden eski değerler için uyarı gösteririz.'**
  String get helpA2;

  /// No description provided for @helpQ3.
  ///
  /// In tr, this message translates to:
  /// **'Benzer sorun önerileri teşhis mi?'**
  String get helpQ3;

  /// No description provided for @helpA3.
  ///
  /// In tr, this message translates to:
  /// **'Hayır. Öneriler marka, model, kilometre ve belirti benzerliğine göre sıralanır. Kesin teşhis için yetkin bir servise başvur.'**
  String get helpA3;

  /// No description provided for @helpQ4.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel bilgilerim toplulukta görünür mü?'**
  String get helpQ4;

  /// No description provided for @helpA4.
  ///
  /// In tr, this message translates to:
  /// **'Plaka, not ve iletişim bilgilerin asla paylaşılmaz. Gönderi metinlerindeki telefon, e-posta, plaka ve şasi numaraları otomatik gizlenir.'**
  String get helpA4;

  /// No description provided for @helpContact.
  ///
  /// In tr, this message translates to:
  /// **'Bize ulaş'**
  String get helpContact;

  /// No description provided for @helpContactBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir lisans projesidir. Geri bildirimlerini proje ekibine iletebilirsin.'**
  String get helpContactBody;

  /// No description provided for @aboutTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In tr, this message translates to:
  /// **'AutoCare Social, araç sahiplerinin bakım geçmişini yönetmesini, yaklaşan bakımları takip etmesini ve benzer araç sahiplerinin deneyimlerinden yararlanmasını sağlayan bir platformdur.'**
  String get aboutBody;

  /// No description provided for @aboutProject.
  ///
  /// In tr, this message translates to:
  /// **'İstanbul Beykent Üniversitesi · Bilgisayar Mühendisliği lisans projesi'**
  String get aboutProject;

  /// No description provided for @aboutTeam.
  ///
  /// In tr, this message translates to:
  /// **'Proje ekibi'**
  String get aboutTeam;

  /// No description provided for @aboutAdvisor.
  ///
  /// In tr, this message translates to:
  /// **'Danışman'**
  String get aboutAdvisor;

  /// No description provided for @aboutVersion.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutLicenses.
  ///
  /// In tr, this message translates to:
  /// **'Açık kaynak lisansları'**
  String get aboutLicenses;

  /// No description provided for @aboutDemoNote.
  ///
  /// In tr, this message translates to:
  /// **'Demo modundaki kullanıcılar, araçlar, bakım kayıtları ve gönderiler sentetiktir; gerçek kişi veya doğrulanmış servis verisi değildir.'**
  String get aboutDemoNote;

  /// No description provided for @termsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı sözleşmesi'**
  String get termsTitle;

  /// No description provided for @termsBody.
  ///
  /// In tr, this message translates to:
  /// **'1. AutoCare Social\'ı kişisel araç bakım takibi ve araç sahipleri arasında bilgi paylaşımı amacıyla kullanırsın.\n\n2. Toplulukta paylaştığın içerikten sen sorumlusun. Hakaret, spam, başkalarına ait kişisel veriler ve tehlikeli tavsiyeler yasaktır; moderatörler bu içerikleri kaldırabilir ve hesabını kısıtlayabilir.\n\n3. Topluluk deneyimleri ve benzer sorun önerileri profesyonel servis teşhisinin yerine geçmez. Özellikle fren, direksiyon, lastik ve diğer güvenlik sistemleriyle ilgili sorunlarda aracını yetkin bir servise kontrol ettir.\n\n4. Bakım hatırlatmaları senin girdiğin verilere ve belirlediğin aralıklara dayanır. Üretici bakım programının yerine geçmez.\n\n5. Hesabını istediğin zaman uygulama içinden silebilirsin.\n\nBu metin bir lisans projesi kapsamında hazırlanmıştır ve hukuki inceleme yapılmamıştır.'**
  String get termsBody;

  /// No description provided for @privacyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik bilgilendirmesi'**
  String get privacyTitle;

  /// No description provided for @privacyBody.
  ///
  /// In tr, this message translates to:
  /// **'Hangi verileri işliyoruz?\n• Hesap: ad, soyad, kullanıcı adı. E-posta ve şifre Firebase Authentication\'da tutulur; şifren uygulama veritabanında saklanmaz.\n• Araç ve bakım: marka, model, kilometre, bakım kayıtları, isteğe bağlı plaka ve notlar. Bunları yalnızca sen görürsün.\n• Topluluk: paylaştığın gönderi ve yanıtlar ile seçtiğin araç özellikleri (marka, model, yıl, motor, yakıt, şanzıman).\n• Cihaz: anlık bildirim için bildirim belirteci (token).\n\nVeri minimizasyonu\n• Plaka, şasi numarası, telefon, e-posta ve konum toplulukta paylaşılmaz; gönderi metinlerinde algılananlar otomatik gizlenir.\n• Sunucu kayıtlarında kişisel veriler maskelenir.\n\nHakların\n• Verilerini uygulamada görüntüleyebilir, düzeltebilir ve hesabını silerek kalıcı olarak kaldırabilirsin.\n\nBu bilgilendirme bir lisans projesi kapsamında hazırlanmıştır; uygulamanın KVKK\'ya tam uyumu hukuki olarak denetlenmemiştir.'**
  String get privacyBody;

  /// No description provided for @moderationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Moderasyon'**
  String get moderationTitle;

  /// No description provided for @moderationReports.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get moderationReports;

  /// No description provided for @moderationOpen.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get moderationOpen;

  /// No description provided for @moderationResolved.
  ///
  /// In tr, this message translates to:
  /// **'Çözülen'**
  String get moderationResolved;

  /// No description provided for @moderationDismissed.
  ///
  /// In tr, this message translates to:
  /// **'Reddedilen'**
  String get moderationDismissed;

  /// No description provided for @moderationLog.
  ///
  /// In tr, this message translates to:
  /// **'İşlem geçmişi'**
  String get moderationLog;

  /// No description provided for @moderationStats.
  ///
  /// In tr, this message translates to:
  /// **'Sistem istatistikleri'**
  String get moderationStats;

  /// No description provided for @moderationRemovePost.
  ///
  /// In tr, this message translates to:
  /// **'Gönderiyi kaldır'**
  String get moderationRemovePost;

  /// No description provided for @moderationRemoveReply.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtı kaldır'**
  String get moderationRemoveReply;

  /// No description provided for @moderationRestrictUser.
  ///
  /// In tr, this message translates to:
  /// **'Yazarı 7 gün kısıtla'**
  String get moderationRestrictUser;

  /// No description provided for @moderationDismiss.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimi reddet'**
  String get moderationDismiss;

  /// No description provided for @moderationReason.
  ///
  /// In tr, this message translates to:
  /// **'Gerekçe'**
  String get moderationReason;

  /// No description provided for @moderationDone.
  ///
  /// In tr, this message translates to:
  /// **'İşlem uygulandı'**
  String get moderationDone;

  /// No description provided for @moderationEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen bildirim yok'**
  String get moderationEmpty;

  /// No description provided for @moderationReportedReply.
  ///
  /// In tr, this message translates to:
  /// **'Bildirilen yanıt'**
  String get moderationReportedReply;

  /// No description provided for @moderationStatUsers.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı'**
  String get moderationStatUsers;

  /// No description provided for @moderationStatVehicles.
  ///
  /// In tr, this message translates to:
  /// **'Araç'**
  String get moderationStatVehicles;

  /// No description provided for @moderationStatPosts.
  ///
  /// In tr, this message translates to:
  /// **'Gönderi'**
  String get moderationStatPosts;

  /// No description provided for @moderationStatSolved.
  ///
  /// In tr, this message translates to:
  /// **'Çözülen'**
  String get moderationStatSolved;

  /// No description provided for @moderationStatRecords.
  ///
  /// In tr, this message translates to:
  /// **'Bakım kaydı'**
  String get moderationStatRecords;

  /// No description provided for @moderationStatReports.
  ///
  /// In tr, this message translates to:
  /// **'Açık bildirim'**
  String get moderationStatReports;

  /// No description provided for @moderationStatRestricted.
  ///
  /// In tr, this message translates to:
  /// **'Kısıtlı hesap'**
  String get moderationStatRestricted;

  /// No description provided for @timeJustNow.
  ///
  /// In tr, this message translates to:
  /// **'az önce'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In tr, this message translates to:
  /// **'{count} dk önce'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In tr, this message translates to:
  /// **'{count} sa önce'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{dün} other{{count} gün önce}}'**
  String timeDaysAgo(int count);

  /// No description provided for @catEngineOil.
  ///
  /// In tr, this message translates to:
  /// **'Motor yağı'**
  String get catEngineOil;

  /// No description provided for @pickPhotoCamera.
  ///
  /// In tr, this message translates to:
  /// **'Kamera'**
  String get pickPhotoCamera;

  /// No description provided for @pickPhotoGallery.
  ///
  /// In tr, this message translates to:
  /// **'Galeri'**
  String get pickPhotoGallery;

  /// No description provided for @pickPhotoRemove.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı kaldır'**
  String get pickPhotoRemove;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
