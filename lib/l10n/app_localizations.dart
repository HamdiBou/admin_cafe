import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Cafe Admin Pro'**
  String get appTitle;

  /// No description provided for @inventoryTab.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventoryTab;

  /// No description provided for @analyticsTab.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTab;

  /// No description provided for @beanBagsTab.
  ///
  /// In en, this message translates to:
  /// **'Bean Bags'**
  String get beanBagsTab;

  /// No description provided for @settingsTab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTab;

  /// No description provided for @notificationsPanel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsPanel;

  /// No description provided for @homeScreen.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeScreen;

  /// No description provided for @loginScreen.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginScreen;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @configureStock.
  ///
  /// In en, this message translates to:
  /// **'Configure Stock'**
  String get configureStock;

  /// No description provided for @editStockItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Stock Item'**
  String get editStockItem;

  /// No description provided for @lowStockOnly.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Only'**
  String get lowStockOnly;

  /// No description provided for @searchStockItems.
  ///
  /// In en, this message translates to:
  /// **'Search stock items...'**
  String get searchStockItems;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @minAlarmThresholdLimit.
  ///
  /// In en, this message translates to:
  /// **'Min Alarm Threshold Limit'**
  String get minAlarmThresholdLimit;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit (e.g. kg, cups, bags)'**
  String get unit;

  /// No description provided for @adjustmentReason.
  ///
  /// In en, this message translates to:
  /// **'Adjustment Reason (Audit Trail)'**
  String get adjustmentReason;

  /// No description provided for @adjustmentReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., physical count correction, waste'**
  String get adjustmentReasonHint;

  /// No description provided for @adjustmentReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'An adjustment reason is required for manual changes'**
  String get adjustmentReasonRequired;

  /// No description provided for @inventoryConfigCreated.
  ///
  /// In en, this message translates to:
  /// **'Inventory config created!'**
  String get inventoryConfigCreated;

  /// No description provided for @stockAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Stock adjusted: reason \"{reason}\" logged successfully!'**
  String stockAdjusted(Object reason);

  /// No description provided for @deleteInventoryConfig.
  ///
  /// In en, this message translates to:
  /// **'Delete Inventory Config'**
  String get deleteInventoryConfig;

  /// No description provided for @deleteInventoryConfigConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this inventory level config?'**
  String get deleteInventoryConfigConfirm;

  /// No description provided for @noStockItemsMatched.
  ///
  /// In en, this message translates to:
  /// **'No stock items matched filter criteria.'**
  String get noStockItemsMatched;

  /// No description provided for @stockLevel.
  ///
  /// In en, this message translates to:
  /// **'Stock Level:'**
  String get stockLevel;

  /// No description provided for @threshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold:'**
  String get threshold;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'LOW STOCK'**
  String get lowStock;

  /// No description provided for @manualAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Manual Adjustment'**
  String get manualAdjustment;

  /// No description provided for @updatingStockFor.
  ///
  /// In en, this message translates to:
  /// **'Updating stock for:'**
  String get updatingStockFor;

  /// No description provided for @linkedArticleProduct.
  ///
  /// In en, this message translates to:
  /// **'Linked Article Product'**
  String get linkedArticleProduct;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @quantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Quantity is required'**
  String get quantityRequired;

  /// No description provided for @enterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get enterValidNumber;

  /// No description provided for @quantityMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be positive'**
  String get quantityMustBePositive;

  /// No description provided for @thresholdRequired.
  ///
  /// In en, this message translates to:
  /// **'Threshold is required'**
  String get thresholdRequired;

  /// No description provided for @thresholdMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Threshold must be positive'**
  String get thresholdMustBePositive;

  /// No description provided for @unitRequired.
  ///
  /// In en, this message translates to:
  /// **'Unit is required'**
  String get unitRequired;

  /// No description provided for @profitTrackingEnabled.
  ///
  /// In en, this message translates to:
  /// **'Profit Tracking Enabled'**
  String get profitTrackingEnabled;

  /// No description provided for @profitTrackingExplanation.
  ///
  /// In en, this message translates to:
  /// **'Articles now include a \"cost\" field, enabling true profit margin calculations as (price - cost) for sellable items and cost tracking for raw materials.'**
  String get profitTrackingExplanation;

  /// No description provided for @profitAndSales.
  ///
  /// In en, this message translates to:
  /// **'Profit & Sales'**
  String get profitAndSales;

  /// No description provided for @stockMatrix.
  ///
  /// In en, this message translates to:
  /// **'Stock Matrix'**
  String get stockMatrix;

  /// No description provided for @bestSellers.
  ///
  /// In en, this message translates to:
  /// **'Best-Sellers'**
  String get bestSellers;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @revenueFlowOverTime.
  ///
  /// In en, this message translates to:
  /// **'Revenue Flow Over Time'**
  String get revenueFlowOverTime;

  /// No description provided for @byQuantitySold.
  ///
  /// In en, this message translates to:
  /// **'By Quantity Sold'**
  String get byQuantitySold;

  /// No description provided for @byRevenue.
  ///
  /// In en, this message translates to:
  /// **'By Revenue'**
  String get byRevenue;

  /// No description provided for @minimumThresholdLimit.
  ///
  /// In en, this message translates to:
  /// **'Minimum Threshold Limit:'**
  String get minimumThresholdLimit;

  /// No description provided for @refillRequired.
  ///
  /// In en, this message translates to:
  /// **'REFILL REQUIRED'**
  String get refillRequired;

  /// No description provided for @healthy.
  ///
  /// In en, this message translates to:
  /// **'HEALTHY'**
  String get healthy;

  /// No description provided for @cafeAdminHub.
  ///
  /// In en, this message translates to:
  /// **'Cafe Admin Hub'**
  String get cafeAdminHub;

  /// No description provided for @manageMonitorSupervise.
  ///
  /// In en, this message translates to:
  /// **'Manage, monitor and supervise coffee shop activities'**
  String get manageMonitorSupervise;

  /// No description provided for @adminLogin.
  ///
  /// In en, this message translates to:
  /// **'Admin Login'**
  String get adminLogin;

  /// No description provided for @pinQuickLogin.
  ///
  /// In en, this message translates to:
  /// **'PIN Quick Login'**
  String get pinQuickLogin;

  /// No description provided for @adminEmail.
  ///
  /// In en, this message translates to:
  /// **'Admin Email'**
  String get adminEmail;

  /// No description provided for @enterEmployeePin.
  ///
  /// In en, this message translates to:
  /// **'Enter employee PIN'**
  String get enterEmployeePin;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @demoSandboxNotice.
  ///
  /// In en, this message translates to:
  /// **'For testing in sandbox, you can login with PIN (e.g. 1234 or mock)'**
  String get demoSandboxNotice;

  /// No description provided for @pleaseEnterEmailPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter email and password'**
  String get pleaseEnterEmailPassword;

  /// No description provided for @pleaseEnterValidPin.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid PIN'**
  String get pleaseEnterValidPin;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
