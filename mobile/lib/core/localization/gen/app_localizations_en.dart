// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AutoCare Social';

  @override
  String get tagline => 'Maintenance, community and confidence for your car.';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDone => 'Done';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonAll => 'All';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonShare => 'Share';

  @override
  String commonKm(String value) {
    return '$value km';
  }

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get commonDemoBadge => 'Demo content';

  @override
  String get commonOfflineBanner =>
      'You\'re offline — showing the last saved data.';

  @override
  String get commonSaved => 'Saved';

  @override
  String get commonDeleted => 'Deleted';

  @override
  String get commonUpdated => 'Updated';

  @override
  String get errorNetwork =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorTimeout => 'The server took too long to respond. Try again.';

  @override
  String get errorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorForbidden => 'You don\'t have permission to do this.';

  @override
  String get errorRestricted =>
      'Your account is temporarily restricted from posting.';

  @override
  String get errorNotFound => 'This content could not be found or was removed.';

  @override
  String get errorValidation => 'Some fields are invalid. Please check them.';

  @override
  String get errorConflict => 'This action conflicts with existing data.';

  @override
  String get errorRateLimited => 'Too many requests. Please wait a moment.';

  @override
  String get errorTooLarge => 'The file is too large (max 5 MB).';

  @override
  String get errorUnsupportedFile => 'This file type is not supported.';

  @override
  String get errorServer =>
      'Something went wrong on the server. Try again shortly.';

  @override
  String get errorEmailExists => 'An account with this e-mail already exists.';

  @override
  String get errorInvalidCredentials => 'Incorrect e-mail or password.';

  @override
  String get errorWeakPassword => 'The password is too weak.';

  @override
  String get errorTooManyAttempts => 'Too many attempts. Try again later.';

  @override
  String get errorUserDisabled => 'This account has been disabled.';

  @override
  String get errorEmailNotVerified =>
      'Verify your e-mail address to post in the community.';

  @override
  String get errorUnknown => 'An unexpected error occurred.';

  @override
  String get errorUsernameTaken => 'This username is taken.';

  @override
  String get errorDuplicateRecord =>
      'A record with the same day, mileage and category already exists.';

  @override
  String get errorFutureDate => 'The service date cannot be in the future.';

  @override
  String errorMileageInconsistent(String current) {
    return 'Mileage on this date cannot be higher than a later reading ($current km).';
  }

  @override
  String errorMileageDecrease(String current) {
    return 'The new value is lower than the current mileage ($current km).';
  }

  @override
  String get stateEmptyTitle => 'Nothing here yet';

  @override
  String get stateErrorTitle => 'Something went wrong';

  @override
  String get splashLoading => 'Preparing your garage';

  @override
  String get onboarding1Title =>
      'Your car\'s full service history, in your pocket.';

  @override
  String get onboarding1Body =>
      'Keep every job — from oil to tyres, inspections to invoices — on a single timeline.';

  @override
  String get onboarding2Title => 'Know about upcoming maintenance in time.';

  @override
  String get onboarding2Body =>
      'Mileage and dates are tracked together, so you hear about it before your intervals run out.';

  @override
  String get onboarding3Title => 'Learn from owners of similar cars.';

  @override
  String get onboarding3Body =>
      'See problems and fixes from drivers with the same model and similar mileage.';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authLoginSubtitle =>
      'Sign in to reach your garage and the community.';

  @override
  String get authEmail => 'E-mail';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordRepeat => 'Repeat password';

  @override
  String get authLogin => 'Sign in';

  @override
  String get authNoAccount => 'No account yet?';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authForgotPassword => 'Forgot password';

  @override
  String get authRegisterTitle => 'Create your account';

  @override
  String get authRegisterSubtitle =>
      'Takes less than a minute. Your password is stored only by Firebase Authentication.';

  @override
  String get authFirstName => 'First name';

  @override
  String get authLastName => 'Last name';

  @override
  String get authUsername => 'Username';

  @override
  String get authUsernameHelp =>
      '3–20 characters: lowercase letters, digits, _ or .';

  @override
  String get authUsernameAvailable => 'Available';

  @override
  String get authAcceptTerms => 'I have read and accept the terms of use.';

  @override
  String get authAcceptPrivacy => 'I have read the privacy notice.';

  @override
  String get authRead => 'Read';

  @override
  String get authPasswordRules =>
      'At least 8 characters, one letter and one digit.';

  @override
  String get authResetTitle => 'Reset your password';

  @override
  String get authResetSubtitle =>
      'Enter the e-mail linked to your account and we\'ll send a reset link.';

  @override
  String get authResetSend => 'Send link';

  @override
  String get authResetSent =>
      'If an account exists for this address, a reset link has been sent.';

  @override
  String get authVerifyTitle => 'Verify your e-mail';

  @override
  String authVerifyBody(String email) {
    return 'We sent a verification link to $email. After clicking it, check below.';
  }

  @override
  String get authVerifyCheck => 'I\'ve verified';

  @override
  String get authVerifyResend => 'Resend link';

  @override
  String get authVerifyResent => 'Verification link sent again.';

  @override
  String get authVerifyLater => 'Later';

  @override
  String get authVerifyNotYet => 'It doesn\'t look verified yet.';

  @override
  String get authVerifyDone => 'Your e-mail address is verified.';

  @override
  String get authVerifyEmulatorHint =>
      'Development mode: the verification link appears in the Firebase Emulator UI/logs.';

  @override
  String get authProfileSetupTitle => 'Complete your profile';

  @override
  String get authProfileSetupSubtitle =>
      'Your account was created. Choose what the community sees.';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authSignOutConfirm => 'You\'ll be signed out on this device.';

  @override
  String get validationRequired => 'This field is required.';

  @override
  String get validationEmail => 'Enter a valid e-mail address.';

  @override
  String get validationPasswordShort => 'Must be at least 8 characters.';

  @override
  String get validationPasswordWeak =>
      'Must contain at least one letter and one digit.';

  @override
  String get validationPasswordMismatch => 'Passwords don\'t match.';

  @override
  String get validationUsername =>
      '3–20 characters; use lowercase letters, digits, _ or .';

  @override
  String get validationNumber => 'Enter a valid number.';

  @override
  String get validationMileageRange => 'Must be between 0 and 2,000,000.';

  @override
  String validationMinLength(int min) {
    return 'Must be at least $min characters.';
  }

  @override
  String get validationConsent => 'You must agree to continue.';

  @override
  String validationYear(int min, int max) {
    return 'Enter a year between $min and $max.';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navGarage => 'Garage';

  @override
  String get navCommunity => 'Community';

  @override
  String get navNotifications => 'Alerts';

  @override
  String get navProfile => 'Profile';

  @override
  String homeGreetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String homeMileageUpdated(String when) {
    return 'updated $when';
  }

  @override
  String get homeTrackingScore => 'Maintenance tracking';

  @override
  String get homeTrackingScoreHint => 'How up to date your recorded plans are';

  @override
  String get homeNextService => 'Next service';

  @override
  String get homeNoPlans => 'No maintenance plans yet';

  @override
  String get homeNoPlansBody =>
      'Add a service record and set its interval to see your next service here.';

  @override
  String homeOverdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue services',
      one: '1 overdue service',
    );
    return '$_temp0';
  }

  @override
  String get homeAllGood => 'All plans up to date';

  @override
  String get homeQuickMileage => 'Mileage';

  @override
  String get homeQuickMaintenance => 'Add service';

  @override
  String get homeQuickIssue => 'Share issue';

  @override
  String get homeQuickReminders => 'Schedule';

  @override
  String get homeRecentActivity => 'Recent activity';

  @override
  String get homeNoActivity => 'No service records yet.';

  @override
  String homeCommunityForYou(String model) {
    return 'From $model owners';
  }

  @override
  String get homeNoCommunity =>
      'No posts about your car yet. Be the first to ask.';

  @override
  String get homeEmptyGarageTitle => 'Your garage is waiting';

  @override
  String get homeEmptyGarageBody =>
      'Add your first car to see its service history, reminders and community posts that fit it.';

  @override
  String get homeAddFirstVehicle => 'Add your first car';

  @override
  String homeStaleMileage(int days) {
    return 'Mileage hasn\'t been updated for $days days. Update it to keep reminders accurate.';
  }

  @override
  String get homeUpdate => 'Update';

  @override
  String get homeVerifyBanner => 'Verify your e-mail to post in the community.';

  @override
  String get scoreExplainTitle => 'How is the tracking score calculated?';

  @override
  String get scoreExplainBody =>
      'This score does not describe your car\'s mechanical health or the likelihood of a failure. It only summarises how up to date your recorded maintenance plans are.';

  @override
  String get scoreExplainFormula =>
      'Each plan is scored by its status and the average is taken:';

  @override
  String scoreExplainExcluded(int count) {
    return '$count plans with insufficient data were excluded.';
  }

  @override
  String get scoreExplainNone =>
      'At least one plan needs a last service record to calculate a score.';

  @override
  String get statusOk => 'Up to date';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get statusDue => 'Due';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusInsufficient => 'Insufficient data';

  @override
  String reminderKmLeft(String km) {
    return '$km km left';
  }

  @override
  String reminderKmOver(String km) {
    return '$km km over';
  }

  @override
  String reminderDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String reminderDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days over',
      one: '1 day over',
    );
    return '$_temp0';
  }

  @override
  String get reminderTriggeredMileage => 'Mileage threshold';

  @override
  String get reminderTriggeredDate => 'Date threshold';

  @override
  String get reminderTriggeredBoth => 'Mileage and date thresholds';

  @override
  String reminderEstimated(String date) {
    return 'Estimated: around $date';
  }

  @override
  String get reminderEstimatedHint =>
      'Estimated from your average daily mileage.';

  @override
  String reminderLastService(String date, String km) {
    return 'Last service: $date · $km';
  }

  @override
  String get reminderNoLastService => 'No previous service record';

  @override
  String reminderInterval(String value) {
    return 'Interval: $value';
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
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get reminderWarnStale => 'Mileage may be out of date.';

  @override
  String get reminderWarnMissingMileage => 'Mileage is missing.';

  @override
  String get reminderWarnNoLast => 'Add a service record for this category.';

  @override
  String get remindersTitle => 'Maintenance schedule';

  @override
  String get remindersEmpty => 'No tracked maintenance plans';

  @override
  String get remindersEmptyBody =>
      'Set an interval for a category and we\'ll track it by both date and mileage.';

  @override
  String get remindersAddPlan => 'Add plan';

  @override
  String get remindersSectionAttention => 'Needs attention';

  @override
  String get remindersSectionUpcoming => 'Upcoming';

  @override
  String get remindersSectionOk => 'Up to date';

  @override
  String get remindersSectionUnknown => 'Insufficient data';

  @override
  String get planTitle => 'Service interval';

  @override
  String get planSubtitle =>
      'You set the intervals. Suggestions are general starting points, not manufacturer data — check your owner\'s manual.';

  @override
  String get planIntervalKm => 'Distance interval';

  @override
  String get planIntervalMonths => 'Time interval (months)';

  @override
  String planSuggested(String value) {
    return 'General suggestion: $value';
  }

  @override
  String get planUseSuggested => 'Use suggestion';

  @override
  String get planNeedOne => 'Set at least one interval.';

  @override
  String get planRemove => 'Remove plan';

  @override
  String get planCategory => 'Category';

  @override
  String get planSaved => 'Maintenance plan saved';

  @override
  String get garageTitle => 'Garage';

  @override
  String get garageAdd => 'Add car';

  @override
  String get garageActive => 'Active car';

  @override
  String get garageMakeActive => 'Make active';

  @override
  String get garageEmpty => 'No cars in your garage yet';

  @override
  String get garageEmptyBody =>
      'Adding a car takes about a minute. Details like the plate are visible only to you.';

  @override
  String get garageDeleteTitle => 'Delete car';

  @override
  String garageDeleteBody(String name) {
    return '$name and all of its service records, plans and mileage history will be permanently deleted. Your community posts stay.';
  }

  @override
  String get garageVehicleDeleted => 'Car deleted';

  @override
  String get vehicleDetails => 'Car details';

  @override
  String get vehicleMileage => 'Mileage';

  @override
  String get vehicleYear => 'Model year';

  @override
  String get vehicleTrim => 'Trim';

  @override
  String get vehicleEngine => 'Engine';

  @override
  String get vehicleFuel => 'Fuel';

  @override
  String get vehicleTransmission => 'Transmission';

  @override
  String get vehicleColor => 'Colour';

  @override
  String get vehiclePlate => 'Plate';

  @override
  String get vehicleNotes => 'Personal note';

  @override
  String get vehiclePrivate => 'Only visible to you';

  @override
  String get vehiclePhotoChange => 'Change photo';

  @override
  String get vehiclePhotoAdd => 'Add photo';

  @override
  String get vehiclePhotoUpdated => 'Photo updated';

  @override
  String get vehicleMaintenance => 'Service history';

  @override
  String get vehicleReminders => 'Maintenance schedule';

  @override
  String get vehicleMileageHistory => 'Mileage history';

  @override
  String get vehicleCosts => 'Costs';

  @override
  String get fuelGasoline => 'Petrol';

  @override
  String get fuelDiesel => 'Diesel';

  @override
  String get fuelLpg => 'LPG';

  @override
  String get fuelHybrid => 'Hybrid';

  @override
  String get fuelElectric => 'Electric';

  @override
  String get fuelOther => 'Other';

  @override
  String get transManual => 'Manual';

  @override
  String get transAutomatic => 'Automatic';

  @override
  String get transDct => 'Dual clutch';

  @override
  String get transCvt => 'CVT';

  @override
  String get transOther => 'Other';

  @override
  String get wizardStepMake => 'Make';

  @override
  String get wizardStepModel => 'Model';

  @override
  String get wizardStepSpecs => 'Specs';

  @override
  String get wizardStepMileage => 'Mileage';

  @override
  String get wizardStepSummary => 'Summary';

  @override
  String get wizardMakeTitle => 'Your car\'s make';

  @override
  String get wizardModelTitle => 'Which model?';

  @override
  String get wizardSpecsTitle => 'Year and specifications';

  @override
  String get wizardMileageTitle => 'Current mileage';

  @override
  String get wizardMileageBody =>
      'Enter the value on your odometer. The app can\'t read it on its own; regular updates keep reminders accurate.';

  @override
  String get wizardSummaryTitle => 'Photo and summary';

  @override
  String get wizardSearchMake => 'Search make';

  @override
  String get wizardSearchModel => 'Search model';

  @override
  String get wizardManualMake => 'Not listed — I\'ll type the make';

  @override
  String get wizardManualModel => 'Not listed — I\'ll type the model';

  @override
  String get wizardCatalogNote =>
      'The catalogue is a starter list of common passenger cars in Turkey; it is not verified manufacturer data.';

  @override
  String get wizardMakeLabel => 'Make';

  @override
  String get wizardModelLabel => 'Model';

  @override
  String get wizardPrivacyNote =>
      'The plate and personal note are only visible to you and never shared in the community.';

  @override
  String get wizardSave => 'Save car';

  @override
  String get wizardSaved => 'Car added to your garage';

  @override
  String get wizardEditTitle => 'Edit car';

  @override
  String get mileageSheetTitle => 'Update mileage';

  @override
  String mileageSheetCurrent(String km) {
    return 'Current: $km';
  }

  @override
  String get mileageSheetCorrection =>
      'This is a correction (fixing a wrong value)';

  @override
  String get mileageSheetUpdated => 'Mileage updated';

  @override
  String get mileageSheetLowerWarn =>
      'Mileage doesn\'t normally go down. If the previous value was wrong, mark this as a correction.';

  @override
  String get mileageSourceManual => 'Manual';

  @override
  String get mileageSourceMaintenance => 'Service record';

  @override
  String get mileageSourceCorrection => 'Correction';

  @override
  String get mileageSourceInitial => 'Initial';

  @override
  String get mileageSourceDemo => 'Demo';

  @override
  String get maintenanceTitle => 'Service history';

  @override
  String get maintenanceAdd => 'Add service';

  @override
  String get maintenanceEditTitle => 'Edit service';

  @override
  String get maintenanceNewTitle => 'New service record';

  @override
  String get maintenanceEmpty => 'No service records yet';

  @override
  String get maintenanceEmptyBody =>
      'You can add past services too; reminders are based on the latest record.';

  @override
  String get maintenanceFilter => 'Filter';

  @override
  String get maintenanceFilterCategory => 'Category';

  @override
  String get maintenanceFilterDate => 'Date range';

  @override
  String get maintenanceFilterMileage => 'Mileage range';

  @override
  String get maintenanceFilterMin => 'Min';

  @override
  String get maintenanceFilterMax => 'Max';

  @override
  String get maintenanceFilterNoResults => 'No records match these filters.';

  @override
  String get maintenanceCategory => 'Service type';

  @override
  String get maintenanceDate => 'Service date';

  @override
  String get maintenanceMileage => 'Service mileage';

  @override
  String get maintenanceService => 'Workshop';

  @override
  String get maintenanceServiceHint => 'e.g. dealer, mechanic\'s name';

  @override
  String get maintenanceCost => 'Cost';

  @override
  String get maintenanceNotes => 'Description';

  @override
  String get maintenanceDocument => 'Invoice / document';

  @override
  String get maintenanceDocumentAdd => 'Attach document';

  @override
  String get maintenanceDocumentAttached => 'Document attached';

  @override
  String get maintenanceDocumentOpen => 'View document';

  @override
  String get maintenanceNextDue => 'Next service (optional)';

  @override
  String get maintenanceNextDueHint =>
      'Enter it if the workshop gave you a value; otherwise the plan interval is used.';

  @override
  String get maintenanceNextDate => 'Next date';

  @override
  String get maintenanceNextMileage => 'Next mileage';

  @override
  String get maintenanceSource => 'Record source';

  @override
  String get maintenanceSourceManual => 'User entry';

  @override
  String get maintenanceSourceDemo => 'Demo data';

  @override
  String get maintenanceSourceImport => 'Import';

  @override
  String maintenanceCreated(String date) {
    return 'Created: $date';
  }

  @override
  String maintenanceUpdatedAt(String date) {
    return 'Updated: $date';
  }

  @override
  String get maintenanceSaved => 'Service saved';

  @override
  String get maintenanceDeleteTitle => 'Delete record';

  @override
  String get maintenanceDeleteBody =>
      'This service record will be deleted and reminders will be recalculated from the remaining records.';

  @override
  String get maintenanceDetail => 'Service detail';

  @override
  String get maintenanceSetReminder => 'Set a reminder for this category';

  @override
  String get maintenanceSaveAnyway => 'Save anyway';

  @override
  String get maintenanceWarnOrder =>
      'This record\'s mileage looks inconsistent with other records in date order.';

  @override
  String get maintenanceWarnBumped =>
      'Your car\'s mileage was updated from this record.';

  @override
  String get maintenanceCustomCategory => 'Create custom category';

  @override
  String get maintenanceCustomCategoryLabel => 'Category name';

  @override
  String get maintenanceTotalCost => 'Total spent';

  @override
  String get maintenanceCostLast12 => 'Last 12 months';

  @override
  String maintenanceCostRecords(int count) {
    return 'Cost entered on $count records';
  }

  @override
  String get maintenanceCostEmpty => 'No records with a cost.';

  @override
  String get communityTitle => 'Community';

  @override
  String get communityForMyCar => 'For my car';

  @override
  String get communityAll => 'All';

  @override
  String get communitySaved => 'Saved';

  @override
  String get communityMine => 'My posts';

  @override
  String get communityRecent => 'Newest';

  @override
  String get communityActivity => 'Recent activity';

  @override
  String get communityHelpful => 'Most helpful';

  @override
  String get communitySolved => 'Solved';

  @override
  String get communityOpen => 'Awaiting answers';

  @override
  String get communitySearchHint => 'Search symptoms, models or problems';

  @override
  String get communityFilters => 'Filters';

  @override
  String get communityFilterMake => 'Make';

  @override
  String get communityFilterCategory => 'Symptom category';

  @override
  String get communityFilterTag => 'Symptom';

  @override
  String get communityFilterType => 'Post type';

  @override
  String get communityEmpty => 'No posts match these filters';

  @override
  String get communityEmptyBody =>
      'Change the filters or be the first to share your experience.';

  @override
  String get communityNoActiveVehicle =>
      'Add a car to your garage to see posts that fit it.';

  @override
  String get communityNewPost => 'Post';

  @override
  String get communityDisclaimer =>
      'Community experiences do not replace a professional diagnosis. For brakes, steering and other safety systems, have your car checked by a qualified workshop.';

  @override
  String get postTypeIssue => 'Problem';

  @override
  String get postTypeSolution => 'Solution';

  @override
  String get postTypeMaintenance => 'Maintenance experience';

  @override
  String get postTypeQuestion => 'General question';

  @override
  String get postSolved => 'Solved';

  @override
  String get postOpen => 'Open';

  @override
  String postReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
      zero: 'No replies',
    );
    return '$_temp0';
  }

  @override
  String get postHelpful => 'Helpful';

  @override
  String get postSave => 'Save';

  @override
  String get postSavedState => 'Saved';

  @override
  String get postReport => 'Report';

  @override
  String postAtMileage(String km) {
    return 'at $km km';
  }

  @override
  String get postConditions => 'When it happens';

  @override
  String get postServiceAction => 'Work done';

  @override
  String get postOutcome => 'Outcome';

  @override
  String get postSolution => 'Solution';

  @override
  String get postMarkSolved => 'Mark as solved';

  @override
  String get postReopen => 'Reopen';

  @override
  String get postSolveTitle => 'How was it solved?';

  @override
  String get postSolveHint =>
      'Briefly describe what was done and the result — it helps others with the same problem.';

  @override
  String get postSolveAccepted => 'This reply led to the fix';

  @override
  String get postSimilar => 'Similar problems';

  @override
  String get postSimilarSeeAll => 'Why suggested?';

  @override
  String get postWriteReply => 'Write a reply';

  @override
  String get postReplySend => 'Send';

  @override
  String get postNoReplies =>
      'No replies yet. If you\'ve had this, write the first one.';

  @override
  String get postDeleteTitle => 'Delete post';

  @override
  String get postDeleteBody =>
      'The post and all its replies will be permanently deleted.';

  @override
  String get postDeleted => 'Post deleted';

  @override
  String get postReplyDeleted => 'Reply deleted';

  @override
  String get postAcceptedReply => 'Reply that led to the fix';

  @override
  String get postCannotHelpOwn =>
      'You can\'t mark your own content as helpful.';

  @override
  String get postReportTitle => 'Why are you reporting this?';

  @override
  String get postReportSpam => 'Spam or advertising';

  @override
  String get postReportAbuse => 'Insults or harassment';

  @override
  String get postReportPersonal => 'Contains personal data';

  @override
  String get postReportDangerous => 'Dangerous advice';

  @override
  String get postReportOffTopic => 'Off topic';

  @override
  String get postReportOther => 'Other';

  @override
  String get postReportDetails => 'Additional details';

  @override
  String get postReportSent =>
      'Your report was sent to the moderators. Thank you.';

  @override
  String get postReportDuplicate => 'You already reported this content.';

  @override
  String get postPersonalMasked =>
      'Personal data in your post (phone, e-mail, plate, VIN) was hidden automatically.';

  @override
  String get composeTitle => 'Share your experience';

  @override
  String get composeVehicle => 'Car';

  @override
  String get composeType => 'Post type';

  @override
  String get composeTitleField => 'Title';

  @override
  String get composeTitleHint => 'e.g. Steering wheel vibrates when braking';

  @override
  String get composeBody => 'Describe the problem';

  @override
  String get composeBodyHint =>
      'When did it start, how does it feel, what have you tried?';

  @override
  String get composeCategory => 'Symptom category';

  @override
  String get composeTags => 'Symptoms';

  @override
  String get composeConditions => 'When does it happen?';

  @override
  String get composeMileage => 'Mileage when it happened';

  @override
  String get composeServiceAction => 'Work done by the workshop';

  @override
  String get composeOutcome => 'Outcome';

  @override
  String get composePhotos => 'Photos';

  @override
  String get composeAddPhoto => 'Add photo';

  @override
  String get composeShared => 'Car details shown to the community';

  @override
  String get composeSharedHidden =>
      'Plate, personal note and contact details are never shared.';

  @override
  String get composeMileageHidden =>
      'Your mileage won\'t be shown to others because of your privacy setting.';

  @override
  String get composePublish => 'Publish';

  @override
  String get composePublished => 'Your post is live';

  @override
  String get composeSimilarTitle => 'Before you post: similar problems';

  @override
  String get composeSimilarBody =>
      'These posts look similar to your car and symptoms. A solution may already exist.';

  @override
  String get composeSimilarNone => 'No similar posts found.';

  @override
  String get composeCheckSimilar => 'See similar problems';

  @override
  String get composeStepVehicle => 'Car';

  @override
  String get composeStepProblem => 'Problem';

  @override
  String get composeStepDetails => 'Details';

  @override
  String get composeMaxPhotos => 'You can add up to 4 photos.';

  @override
  String get similarTitle => 'Similar problems';

  @override
  String similarScore(int value) {
    return '$value% similar';
  }

  @override
  String get similarDisclaimer =>
      'The similarity score is for ranking only; it is not a diagnosis or the chance that a fix will work.';

  @override
  String get similarWhy => 'Why suggested?';

  @override
  String get similarReasonSameModel => 'Same make and model';

  @override
  String get similarReasonSameMake => 'Same make';

  @override
  String similarReasonMileage(String km) {
    return 'Similar mileage (~$km apart)';
  }

  @override
  String get similarReasonMileageUnknown => 'Mileage unknown';

  @override
  String similarReasonSymptoms(String tags) {
    return 'Shared symptoms: $tags';
  }

  @override
  String similarReasonConditions(String conditions) {
    return 'Similar conditions: $conditions';
  }

  @override
  String get similarReasonText => 'Similar description';

  @override
  String get similarReasonEngine => 'Same engine';

  @override
  String get similarReasonYear => 'Close model year';

  @override
  String get similarEmpty => 'No similar problems found';

  @override
  String get similarEmptyBody =>
      'Matching considers make, model, mileage and symptoms together.';

  @override
  String get similarExpanded =>
      'The search was widened because the same model had too few results.';

  @override
  String get similarComponents => 'Score components';

  @override
  String get similarCompMake => 'Make';

  @override
  String get similarCompModel => 'Model';

  @override
  String get similarCompMileage => 'Mileage';

  @override
  String get similarCompSymptom => 'Symptoms';

  @override
  String similarSentence(String parts) {
    return 'Suggested because of $parts.';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAll => 'Mark all as read';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get notificationsEmptyBody =>
      'Maintenance reminders and replies to your posts appear here.';

  @override
  String notifMaintenanceUpcoming(String vehicle, String category) {
    return '$vehicle: $category is coming up';
  }

  @override
  String notifMaintenanceDue(String vehicle, String category) {
    return '$vehicle: $category is due';
  }

  @override
  String notifMaintenanceOverdue(String vehicle, String category) {
    return '$vehicle: $category is overdue';
  }

  @override
  String notifMileage(String vehicle, String days) {
    return 'Mileage for $vehicle hasn\'t been updated for $days days';
  }

  @override
  String notifReply(String username, String title) {
    return '@$username replied to your post: “$title”';
  }

  @override
  String notifSavedSolved(String title) {
    return '“$title”, which you saved, was marked as solved';
  }

  @override
  String get notifSecurity => 'Account security notice';

  @override
  String get notifToday => 'Today';

  @override
  String get notifEarlier => 'Earlier';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profilePosts => 'Posts';

  @override
  String get profileSolved => 'Solved';

  @override
  String get profileReplies => 'Replies';

  @override
  String get profileHelpful => 'Helpful';

  @override
  String get profileVehicles => 'Cars';

  @override
  String get profileMyPosts => 'My posts';

  @override
  String get profileSavedPosts => 'Saved posts';

  @override
  String get profileContributions => 'Community contributions';

  @override
  String profileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get profilePublicInfo => 'Visible to the community';

  @override
  String get profilePrivateInfo => 'Account details only you can see';

  @override
  String get profileBio => 'Bio';

  @override
  String get profileBioHint => 'Your car, how you drive…';

  @override
  String get profilePhotoChange => 'Change photo';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String get profileModeration => 'Moderation panel';

  @override
  String get profileRoleModerator => 'Moderator';

  @override
  String get profileRoleAdmin => 'Admin';

  @override
  String get profileRestricted => 'Your account is restricted from posting.';

  @override
  String get profileNoPosts => 'No posts yet.';

  @override
  String get profileNoVehicles => 'Cars are not shared.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'Follow system';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsNotifications => 'Notification preferences';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsHelp => 'Help & support';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsTerms => 'Terms of use';

  @override
  String get settingsPrivacyNotice => 'Privacy notice';

  @override
  String get prefsMaintenance => 'Maintenance reminders';

  @override
  String get prefsMaintenanceSub => 'Upcoming, due and overdue services';

  @override
  String get prefsMileage => 'Mileage update reminder';

  @override
  String get prefsMileageSub =>
      'When mileage hasn\'t been updated for over 30 days';

  @override
  String get prefsReplies => 'Replies to my posts';

  @override
  String get prefsSaved => 'Updates on saved posts';

  @override
  String get prefsSavedSub => 'When a problem you saved is solved';

  @override
  String get prefsSecurity => 'Account & security';

  @override
  String get prefsPush => 'Push notifications';

  @override
  String get prefsPushSub =>
      'When off, notifications appear only inside the app';

  @override
  String get prefsQuietHours => 'Quiet hours';

  @override
  String prefsQuietHoursSub(String start, String end) {
    return 'No push notifications during these hours ($start–$end)';
  }

  @override
  String get prefsPushNotConfigured =>
      'Push (FCM) is not configured in this build; notifications appear in the app.';

  @override
  String get privacyShowVehicles => 'Show my cars on my profile';

  @override
  String get privacyShowVehiclesSub =>
      'Only make, model, year and engine; never the plate';

  @override
  String get privacyShowMileage => 'Show mileage in my posts';

  @override
  String get privacyShowMileageSub =>
      'When off, mileage is only used for similar-problem matching';

  @override
  String get privacyDataTitle => 'Your data';

  @override
  String get privacyDataBody =>
      'Your service records, car details and mileage history belong to you; other users can\'t see them. When you delete your account, this data is permanently deleted.';

  @override
  String get passwordTitle => 'Change password';

  @override
  String get passwordCurrent => 'Current password';

  @override
  String get passwordNew => 'New password';

  @override
  String get passwordChanged => 'Your password was changed';

  @override
  String get deleteTitle => 'Delete account';

  @override
  String get deleteBody =>
      'Deleting your account permanently removes your cars, service records, mileage history, notifications and your own posts. Replies you wrote on other people\'s posts are anonymised. This cannot be undone.';

  @override
  String get deleteConfirmLabel => 'Type DELETE to confirm';

  @override
  String get deleteConfirmWord => 'DELETE';

  @override
  String get deleteButton => 'Permanently delete my account';

  @override
  String get deleteDone => 'Your account was deleted';

  @override
  String get helpTitle => 'Help & support';

  @override
  String get helpQ1 => 'How are reminders calculated?';

  @override
  String get helpA1 =>
      'For each plan, the interval you set is added to the date and mileage of the last service record. Whichever threshold is reached first changes the status.';

  @override
  String get helpQ2 => 'Does the app read my mileage automatically?';

  @override
  String get helpA2 =>
      'No. You enter it from your odometer. We warn you when the value is older than 30 days.';

  @override
  String get helpQ3 => 'Are similar-problem suggestions a diagnosis?';

  @override
  String get helpA3 =>
      'No. Suggestions are ranked by make, model, mileage and symptom similarity. See a qualified workshop for a diagnosis.';

  @override
  String get helpQ4 => 'Is my personal data visible in the community?';

  @override
  String get helpA4 =>
      'Your plate, notes and contact details are never shared. Phone numbers, e-mails, plates and VINs in post text are hidden automatically.';

  @override
  String get helpContact => 'Contact us';

  @override
  String get helpContactBody =>
      'This is an undergraduate project. You can send feedback to the project team.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutBody =>
      'AutoCare Social helps car owners manage their service history, track upcoming maintenance and learn from owners of similar cars.';

  @override
  String get aboutProject =>
      'Istanbul Beykent University · Computer Engineering undergraduate project';

  @override
  String get aboutTeam => 'Project team';

  @override
  String get aboutAdvisor => 'Advisor';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutLicenses => 'Open-source licences';

  @override
  String get aboutDemoNote =>
      'Users, cars, service records and posts in demo mode are synthetic; they are not real people or verified workshop data.';

  @override
  String get termsTitle => 'Terms of use';

  @override
  String get termsBody =>
      '1. You use AutoCare Social for personal maintenance tracking and sharing information with other car owners.\n\n2. You are responsible for what you post. Insults, spam, other people\'s personal data and dangerous advice are not allowed; moderators may remove such content and restrict your account.\n\n3. Community experiences and similar-problem suggestions do not replace a professional diagnosis. Especially for brakes, steering, tyres and other safety systems, have your car checked by a qualified workshop.\n\n4. Maintenance reminders are based on the data you enter and the intervals you set. They do not replace the manufacturer\'s service schedule.\n\n5. You can delete your account at any time from within the app.\n\nThis text was written for an undergraduate project and has not been legally reviewed.';

  @override
  String get privacyTitle => 'Privacy notice';

  @override
  String get privacyBody =>
      'What data do we process?\n• Account: first name, last name, username. E-mail and password are held by Firebase Authentication; your password is not stored in the app database.\n• Car and maintenance: make, model, mileage, service records, optional plate and notes. Only you can see these.\n• Community: your posts and replies, plus the car attributes you choose (make, model, year, engine, fuel, transmission).\n• Device: a notification token for push notifications.\n\nData minimisation\n• Plates, VINs, phone numbers, e-mail addresses and location are not shared in the community; those detected in post text are hidden automatically.\n• Personal data is masked in server logs.\n\nYour rights\n• You can view and correct your data in the app and remove it permanently by deleting your account.\n\nThis notice was written for an undergraduate project; full compliance with KVKK (Turkish data protection law) has not been legally audited.';

  @override
  String get moderationTitle => 'Moderation';

  @override
  String get moderationReports => 'Reports';

  @override
  String get moderationOpen => 'Open';

  @override
  String get moderationResolved => 'Resolved';

  @override
  String get moderationDismissed => 'Dismissed';

  @override
  String get moderationLog => 'Action log';

  @override
  String get moderationStats => 'System statistics';

  @override
  String get moderationRemovePost => 'Remove post';

  @override
  String get moderationRemoveReply => 'Remove reply';

  @override
  String get moderationRestrictUser => 'Restrict author for 7 days';

  @override
  String get moderationDismiss => 'Dismiss report';

  @override
  String get moderationReason => 'Reason';

  @override
  String get moderationDone => 'Action applied';

  @override
  String get moderationEmpty => 'No pending reports';

  @override
  String get moderationReportedReply => 'Reported reply';

  @override
  String get moderationStatUsers => 'Users';

  @override
  String get moderationStatVehicles => 'Cars';

  @override
  String get moderationStatPosts => 'Posts';

  @override
  String get moderationStatSolved => 'Solved';

  @override
  String get moderationStatRecords => 'Service records';

  @override
  String get moderationStatReports => 'Open reports';

  @override
  String get moderationStatRestricted => 'Restricted accounts';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'yesterday',
    );
    return '$_temp0';
  }

  @override
  String get catEngineOil => 'Engine oil';

  @override
  String get pickPhotoCamera => 'Camera';

  @override
  String get pickPhotoGallery => 'Gallery';

  @override
  String get pickPhotoRemove => 'Remove photo';
}
