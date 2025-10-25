import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('ne')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'DRIPMANDU'**
  String get appName;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Dripmandu'**
  String get welcomeMessage;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Dripmandu'**
  String get welcome;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your One-Stop Shopping Solution'**
  String get splashSubtitle;

  /// No description provided for @copyright.
  ///
  /// In en, this message translates to:
  /// **'© 2025. Dripmandu'**
  String get copyright;

  /// No description provided for @allRightsReserved.
  ///
  /// In en, this message translates to:
  /// **'All Rights Reserved'**
  String get allRightsReserved;

  /// No description provided for @onboarding_title_1.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Dripmandu'**
  String get onboarding_title_1;

  /// No description provided for @onboarding_desc_1.
  ///
  /// In en, this message translates to:
  /// **'Discover thousands of products at your fingertips. Shop from anywhere, anytime.'**
  String get onboarding_desc_1;

  /// No description provided for @onboarding_title_2.
  ///
  /// In en, this message translates to:
  /// **'Fast Delivery'**
  String get onboarding_title_2;

  /// No description provided for @onboarding_desc_2.
  ///
  /// In en, this message translates to:
  /// **'Get your orders delivered quickly to your doorstep with our express shipping.'**
  String get onboarding_desc_2;

  /// No description provided for @onboarding_title_3.
  ///
  /// In en, this message translates to:
  /// **'Secure Payments'**
  String get onboarding_title_3;

  /// No description provided for @onboarding_desc_3.
  ///
  /// In en, this message translates to:
  /// **'Shop with confidence using our secure payment methods and transaction protection.'**
  String get onboarding_desc_3;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signOutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirmation;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back!'**
  String get welcomeBack;

  /// No description provided for @signInContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your shopping journey'**
  String get signInContinue;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'CREATE AN ACCOUNT'**
  String get createAccount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get orContinueWith;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get emailRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordRequired;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get errorInvalidEmail;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get errorPasswordTooShort;

  /// No description provided for @signUpToStart.
  ///
  /// In en, this message translates to:
  /// **'Sign up to start shopping with us'**
  String get signUpToStart;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @termsAndPolicy.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service and Privacy Policy'**
  String get termsAndPolicy;

  /// No description provided for @agreeTermsError.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the terms and policy'**
  String get agreeTermsError;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a username'**
  String get usernameRequired;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @usernameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get usernameTooShort;

  /// No description provided for @passwordNeedsUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one uppercase letter'**
  String get passwordNeedsUppercase;

  /// No description provided for @passwordNeedsNumber.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one number'**
  String get passwordNeedsNumber;

  /// No description provided for @passwordNeedsSymbol.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one special character'**
  String get passwordNeedsSymbol;

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'Login Required'**
  String get loginRequired;

  /// No description provided for @pleaseLoginToContinue.
  ///
  /// In en, this message translates to:
  /// **'Please login to continue'**
  String get pleaseLoginToContinue;

  /// No description provided for @phoneSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Phone'**
  String get phoneSignIn;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @sendOTP.
  ///
  /// In en, this message translates to:
  /// **'SEND OTP'**
  String get sendOTP;

  /// No description provided for @enterOTP.
  ///
  /// In en, this message translates to:
  /// **'Enter Verification Code'**
  String get enterOTP;

  /// No description provided for @otp.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get otp;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'VERIFY'**
  String get verify;

  /// No description provided for @otpSent.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent to your phone'**
  String get otpSent;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendOtp;

  /// No description provided for @resendOtpIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in'**
  String get resendOtpIn;

  /// No description provided for @forgotPasswordInstructions.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address. We will send you a link to reset your password.'**
  String get forgotPasswordInstructions;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @resetPasswordEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent. Please check your inbox.'**
  String get resetPasswordEmailSent;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @shorts.
  ///
  /// In en, this message translates to:
  /// **'Shorts'**
  String get shorts;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @wishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get wishlist;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @backToList.
  ///
  /// In en, this message translates to:
  /// **'Back to List'**
  String get backToList;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get loadMore;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @languageNe.
  ///
  /// In en, this message translates to:
  /// **'नेपाली'**
  String get languageNe;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @nepali.
  ///
  /// In en, this message translates to:
  /// **'Nepali'**
  String get nepali;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System Theme'**
  String get systemTheme;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle Theme'**
  String get toggleTheme;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @switchToLightMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get switchToLightMode;

  /// No description provided for @switchToDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get switchToDarkMode;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get errorOccurred;

  /// No description provided for @networkErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'There was a problem connecting to the server. Please check your connection and try again.'**
  String get networkErrorMessage;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @refreshing.
  ///
  /// In en, this message translates to:
  /// **'Refreshing...'**
  String get refreshing;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get retry;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @featuredProducts.
  ///
  /// In en, this message translates to:
  /// **'Featured Products'**
  String get featuredProducts;

  /// No description provided for @newArrivals.
  ///
  /// In en, this message translates to:
  /// **'New Arrivals'**
  String get newArrivals;

  /// No description provided for @bestDeals.
  ///
  /// In en, this message translates to:
  /// **'Best Deals'**
  String get bestDeals;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featured;

  /// No description provided for @productsDisplayedHere.
  ///
  /// In en, this message translates to:
  /// **'Products will be displayed here'**
  String get productsDisplayedHere;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get addToCart;

  /// No description provided for @addToWishlist.
  ///
  /// In en, this message translates to:
  /// **'Add to Wishlist'**
  String get addToWishlist;

  /// No description provided for @removeFromCart.
  ///
  /// In en, this message translates to:
  /// **'Remove from Cart'**
  String get removeFromCart;

  /// No description provided for @removeFromWishlist.
  ///
  /// In en, this message translates to:
  /// **'Remove from Wishlist'**
  String get removeFromWishlist;

  /// No description provided for @shopNow.
  ///
  /// In en, this message translates to:
  /// **'SHOP NOW'**
  String get shopNow;

  /// No description provided for @continueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get continueShopping;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @colors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get colors;

  /// No description provided for @sizes.
  ///
  /// In en, this message translates to:
  /// **'Sizes'**
  String get sizes;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @specifications.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get specifications;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsYet;

  /// No description provided for @beTheFirstToReview.
  ///
  /// In en, this message translates to:
  /// **'Be the first to review this product'**
  String get beTheFirstToReview;

  /// No description provided for @similarProducts.
  ///
  /// In en, this message translates to:
  /// **'Similar Products'**
  String get similarProducts;

  /// No description provided for @priceRange.
  ///
  /// In en, this message translates to:
  /// **'Price Range'**
  String get priceRange;

  /// No description provided for @warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get warranty;

  /// No description provided for @returns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returns;

  /// No description provided for @shipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get shipping;

  /// No description provided for @availability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get availability;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @sku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get sku;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @dimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get dimensions;

  /// No description provided for @listedOn.
  ///
  /// In en, this message translates to:
  /// **'Listed on'**
  String get listedOn;

  /// No description provided for @barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// No description provided for @additionalInformation.
  ///
  /// In en, this message translates to:
  /// **'Additional Information'**
  String get additionalInformation;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProduct;

  /// No description provided for @deleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete Product'**
  String get deleteProduct;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productName;

  /// No description provided for @productNameEn.
  ///
  /// In en, this message translates to:
  /// **'Product Name (English)'**
  String get productNameEn;

  /// No description provided for @productNameNp.
  ///
  /// In en, this message translates to:
  /// **'Product Name (Nepali)'**
  String get productNameNp;

  /// No description provided for @productDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get productDescription;

  /// No description provided for @productDescriptionEn.
  ///
  /// In en, this message translates to:
  /// **'Description (English)'**
  String get productDescriptionEn;

  /// No description provided for @productDescriptionNp.
  ///
  /// In en, this message translates to:
  /// **'Description (Nepali)'**
  String get productDescriptionNp;

  /// No description provided for @productPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get productPrice;

  /// No description provided for @productDiscountPrice.
  ///
  /// In en, this message translates to:
  /// **'Discount Price'**
  String get productDiscountPrice;

  /// No description provided for @productCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get productCategory;

  /// No description provided for @productStock.
  ///
  /// In en, this message translates to:
  /// **'Stock Quantity'**
  String get productStock;

  /// No description provided for @uploadImages.
  ///
  /// In en, this message translates to:
  /// **'Upload Images'**
  String get uploadImages;

  /// No description provided for @variantStock.
  ///
  /// In en, this message translates to:
  /// **'Variant Stock'**
  String get variantStock;

  /// No description provided for @productCreated.
  ///
  /// In en, this message translates to:
  /// **'Product created successfully'**
  String get productCreated;

  /// No description provided for @productUpdated.
  ///
  /// In en, this message translates to:
  /// **'Product updated successfully'**
  String get productUpdated;

  /// No description provided for @productDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted successfully'**
  String get productDeleted;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No Products'**
  String get noProducts;

  /// No description provided for @addYourFirstProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Your First Product'**
  String get addYourFirstProduct;

  /// No description provided for @pricingStock.
  ///
  /// In en, this message translates to:
  /// **'Pricing & Stock'**
  String get pricingStock;

  /// No description provided for @productFeatures.
  ///
  /// In en, this message translates to:
  /// **'Product Features'**
  String get productFeatures;

  /// No description provided for @productImages.
  ///
  /// In en, this message translates to:
  /// **'Product Images'**
  String get productImages;

  /// No description provided for @productVariants.
  ///
  /// In en, this message translates to:
  /// **'Product Variants'**
  String get productVariants;

  /// No description provided for @highlightHomepage.
  ///
  /// In en, this message translates to:
  /// **'Highlight on homepage'**
  String get highlightHomepage;

  /// No description provided for @markNewlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Mark as newly added'**
  String get markNewlyAdded;

  /// No description provided for @specialOfferHighlight.
  ///
  /// In en, this message translates to:
  /// **'Special offer highlight'**
  String get specialOfferHighlight;

  /// No description provided for @highlyRatedProduct.
  ///
  /// In en, this message translates to:
  /// **'Highly rated product'**
  String get highlyRatedProduct;

  /// No description provided for @variant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get variant;

  /// No description provided for @variants.
  ///
  /// In en, this message translates to:
  /// **'Variants'**
  String get variants;

  /// No description provided for @setAsPrimary.
  ///
  /// In en, this message translates to:
  /// **'Set Primary'**
  String get setAsPrimary;

  /// No description provided for @primary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primary;

  /// No description provided for @tapToUpload.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload\nproduct images'**
  String get tapToUpload;

  /// No description provided for @noVariants.
  ///
  /// In en, this message translates to:
  /// **'No variants added yet'**
  String get noVariants;

  /// No description provided for @addVariantsDescription.
  ///
  /// In en, this message translates to:
  /// **'Add variants for different sizes, colors, etc.'**
  String get addVariantsDescription;

  /// No description provided for @englishName.
  ///
  /// In en, this message translates to:
  /// **'English Name'**
  String get englishName;

  /// No description provided for @nepaliName.
  ///
  /// In en, this message translates to:
  /// **'Nepali Name'**
  String get nepaliName;

  /// No description provided for @englishDescription.
  ///
  /// In en, this message translates to:
  /// **'English Description (Optional)'**
  String get englishDescription;

  /// No description provided for @nepaliDescription.
  ///
  /// In en, this message translates to:
  /// **'Nepali Description (Optional)'**
  String get nepaliDescription;

  /// No description provided for @selectCategoryPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get selectCategoryPrompt;

  /// No description provided for @stockRequired.
  ///
  /// In en, this message translates to:
  /// **'Stock quantity is required'**
  String get stockRequired;

  /// No description provided for @noCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No categories found. Please create categories first.'**
  String get noCategoriesFound;

  /// No description provided for @imageUrl.
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get imageUrl;

  /// No description provided for @enterImageUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a direct image URL (https://...)'**
  String get enterImageUrl;

  /// No description provided for @uploadedImages.
  ///
  /// In en, this message translates to:
  /// **'Uploaded Images ({count})'**
  String uploadedImages(Object count);

  /// No description provided for @addUrl.
  ///
  /// In en, this message translates to:
  /// **'Add URL'**
  String get addUrl;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploading;

  /// No description provided for @imageUploadedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Image uploaded successfully'**
  String get imageUploadedSuccess;

  /// No description provided for @pleaseWaitForUpload.
  ///
  /// In en, this message translates to:
  /// **'Please wait for image upload to complete'**
  String get pleaseWaitForUpload;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products by name, category, or description...'**
  String get searchProducts;

  /// No description provided for @noProductsMatchQuery.
  ///
  /// In en, this message translates to:
  /// **'No products match \"{query}\"\nTry a different search term'**
  String noProductsMatchQuery(Object query);

  /// No description provided for @failedToLoadProducts.
  ///
  /// In en, this message translates to:
  /// **'Failed to Load Products'**
  String get failedToLoadProducts;

  /// No description provided for @createYourFirstProduct.
  ///
  /// In en, this message translates to:
  /// **'Create your first product to start selling'**
  String get createYourFirstProduct;

  /// No description provided for @manageProductInventory.
  ///
  /// In en, this message translates to:
  /// **'Manage your product inventory'**
  String get manageProductInventory;

  /// No description provided for @loadingProducts.
  ///
  /// In en, this message translates to:
  /// **'Loading products...'**
  String get loadingProducts;

  /// No description provided for @stockCount.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String stockCount(Object count);

  /// No description provided for @invalidImageUrl.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid image URL'**
  String get invalidImageUrl;

  /// No description provided for @imageUrlRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid image URL'**
  String get imageUrlRequired;

  /// No description provided for @invalidUrlFormat.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL starting with http:// or https://'**
  String get invalidUrlFormat;

  /// No description provided for @imageUrlAdded.
  ///
  /// In en, this message translates to:
  /// **'Image URL added successfully'**
  String get imageUrlAdded;

  /// No description provided for @enterSizeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. S, M, L, XL'**
  String get enterSizeHint;

  /// No description provided for @enterColorHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Red, Blue'**
  String get enterColorHint;

  /// No description provided for @enterPriceAdjustment.
  ///
  /// In en, this message translates to:
  /// **'e.g. 100, -50'**
  String get enterPriceAdjustment;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @pricingAndStock.
  ///
  /// In en, this message translates to:
  /// **'Pricing & Stock'**
  String get pricingAndStock;

  /// No description provided for @nameEn.
  ///
  /// In en, this message translates to:
  /// **'English Name'**
  String get nameEn;

  /// No description provided for @nameNp.
  ///
  /// In en, this message translates to:
  /// **'Nepali Name'**
  String get nameNp;

  /// No description provided for @englishNameRequired.
  ///
  /// In en, this message translates to:
  /// **'English name is required'**
  String get englishNameRequired;

  /// No description provided for @nepaliNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Nepali name is required'**
  String get nepaliNameRequired;

  /// No description provided for @englishNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter product name in English'**
  String get englishNameHint;

  /// No description provided for @nepaliNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter product name in Nepali'**
  String get nepaliNameHint;

  /// No description provided for @englishDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'English Description (Optional)'**
  String get englishDescriptionOptional;

  /// No description provided for @nepaliDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Nepali Description (Optional)'**
  String get nepaliDescriptionOptional;

  /// No description provided for @englishDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Enter description in English'**
  String get englishDescriptionHint;

  /// No description provided for @nepaliDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Enter description in Nepali'**
  String get nepaliDescriptionHint;

  /// No description provided for @regularPrice.
  ///
  /// In en, this message translates to:
  /// **'Regular Price (Rs)'**
  String get regularPrice;

  /// No description provided for @discountPrice.
  ///
  /// In en, this message translates to:
  /// **'Discount Price (Rs)'**
  String get discountPrice;

  /// No description provided for @enterPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter price'**
  String get enterPrice;

  /// No description provided for @priceRequired.
  ///
  /// In en, this message translates to:
  /// **'Price is required'**
  String get priceRequired;

  /// No description provided for @enterValidPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter valid price'**
  String get enterValidPrice;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @discountPriceMustBeLower.
  ///
  /// In en, this message translates to:
  /// **'Discount price must be lower than regular price'**
  String get discountPriceMustBeLower;

  /// No description provided for @stockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Stock Quantity'**
  String get stockQuantity;

  /// No description provided for @enterStock.
  ///
  /// In en, this message translates to:
  /// **'Enter available stock'**
  String get enterStock;

  /// No description provided for @stockQuantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Stock quantity is required'**
  String get stockQuantityRequired;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @selectCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get selectCategoryRequired;

  /// No description provided for @loadingCategories.
  ///
  /// In en, this message translates to:
  /// **'Loading categories...'**
  String get loadingCategories;

  /// No description provided for @noCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories found. Please create categories first.'**
  String get noCategories;

  /// No description provided for @featuredProduct.
  ///
  /// In en, this message translates to:
  /// **'Featured Product'**
  String get featuredProduct;

  /// No description provided for @newArrival.
  ///
  /// In en, this message translates to:
  /// **'New Arrival'**
  String get newArrival;

  /// No description provided for @bestDeal.
  ///
  /// In en, this message translates to:
  /// **'Best Deal'**
  String get bestDeal;

  /// No description provided for @topRated.
  ///
  /// In en, this message translates to:
  /// **'Top Rated'**
  String get topRated;

  /// No description provided for @featuredProductDesc.
  ///
  /// In en, this message translates to:
  /// **'Highlight on homepage'**
  String get featuredProductDesc;

  /// No description provided for @newArrivalDesc.
  ///
  /// In en, this message translates to:
  /// **'Mark as newly added'**
  String get newArrivalDesc;

  /// No description provided for @bestDealDesc.
  ///
  /// In en, this message translates to:
  /// **'Special offer highlight'**
  String get bestDealDesc;

  /// No description provided for @topRatedDesc.
  ///
  /// In en, this message translates to:
  /// **'Highly rated product'**
  String get topRatedDesc;

  /// No description provided for @primaryImage.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primaryImage;

  /// No description provided for @setPrimary.
  ///
  /// In en, this message translates to:
  /// **'Set Primary'**
  String get setPrimary;

  /// No description provided for @uploadImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Image'**
  String get uploadImage;

  /// No description provided for @addUrlOption.
  ///
  /// In en, this message translates to:
  /// **'Add URL'**
  String get addUrlOption;

  /// No description provided for @imageURL.
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get imageURL;

  /// No description provided for @enterImageURLHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a direct image URL (https://...)'**
  String get enterImageURLHint;

  /// No description provided for @uploadedImagesCount.
  ///
  /// In en, this message translates to:
  /// **'Uploaded Images ({count})'**
  String uploadedImagesCount(Object count);

  /// No description provided for @dragDropImage.
  ///
  /// In en, this message translates to:
  /// **'Drag & drop image here'**
  String get dragDropImage;

  /// No description provided for @tapToUploadImage.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload\nproduct images'**
  String get tapToUploadImage;

  /// No description provided for @orUploadFrom.
  ///
  /// In en, this message translates to:
  /// **'Or upload from'**
  String get orUploadFrom;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get browse;

  /// No description provided for @imageUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading image...'**
  String get imageUploading;

  /// No description provided for @uploadedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Image uploaded successfully'**
  String get uploadedSuccessfully;

  /// No description provided for @waitForImageUpload.
  ///
  /// In en, this message translates to:
  /// **'Please wait for image upload to complete'**
  String get waitForImageUpload;

  /// No description provided for @addAtLeastOneImage.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one product image'**
  String get addAtLeastOneImage;

  /// No description provided for @errorSelectingImage.
  ///
  /// In en, this message translates to:
  /// **'Error selecting image'**
  String get errorSelectingImage;

  /// No description provided for @errorProcessingFile.
  ///
  /// In en, this message translates to:
  /// **'Error processing uploaded file'**
  String get errorProcessingFile;

  /// No description provided for @enterValidImageUrl.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid image URL'**
  String get enterValidImageUrl;

  /// No description provided for @enterValidUrl.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL starting with http:// or https://'**
  String get enterValidUrl;

  /// No description provided for @imageUrlAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Image URL added successfully'**
  String get imageUrlAddedSuccessfully;

  /// No description provided for @variantNumbered.
  ///
  /// In en, this message translates to:
  /// **'Variant #{number}'**
  String variantNumbered(Object number);

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @sizeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. S, M, L, XL'**
  String get sizeHint;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @colorHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Red, Blue'**
  String get colorHint;

  /// No description provided for @priceAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Price Adjustment (Rs)'**
  String get priceAdjustment;

  /// No description provided for @priceAdjustmentHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 100, -50'**
  String get priceAdjustmentHint;

  /// No description provided for @addVariant.
  ///
  /// In en, this message translates to:
  /// **'Add Variant'**
  String get addVariant;

  /// No description provided for @noVariantsYet.
  ///
  /// In en, this message translates to:
  /// **'No variants added yet'**
  String get noVariantsYet;

  /// No description provided for @variantsDescription.
  ///
  /// In en, this message translates to:
  /// **'Add different variations of this product with specific sizes, colors, prices, and stock levels.'**
  String get variantsDescription;

  /// No description provided for @variantsHelp.
  ///
  /// In en, this message translates to:
  /// **'Add variants for different sizes, colors, etc.'**
  String get variantsHelp;

  /// No description provided for @updateProduct.
  ///
  /// In en, this message translates to:
  /// **'Update Product'**
  String get updateProduct;

  /// No description provided for @createProduct.
  ///
  /// In en, this message translates to:
  /// **'Create Product'**
  String get createProduct;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get newLabel;

  /// No description provided for @featuredLabel.
  ///
  /// In en, this message translates to:
  /// **'FEATURED'**
  String get featuredLabel;

  /// No description provided for @dealLabel.
  ///
  /// In en, this message translates to:
  /// **'DEAL'**
  String get dealLabel;

  /// No description provided for @topRatedLabel.
  ///
  /// In en, this message translates to:
  /// **'TOP'**
  String get topRatedLabel;

  /// No description provided for @variantCountSingular.
  ///
  /// In en, this message translates to:
  /// **'1 Variant'**
  String get variantCountSingular;

  /// No description provided for @variantCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Variants'**
  String variantCount(Object count);

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String inStock(Object count);

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get outOfStock;

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @noEnglishName.
  ///
  /// In en, this message translates to:
  /// **'No English Name'**
  String get noEnglishName;

  /// No description provided for @noNepaliName.
  ///
  /// In en, this message translates to:
  /// **'No Nepali Name'**
  String get noNepaliName;

  /// No description provided for @noImage.
  ///
  /// In en, this message translates to:
  /// **'No Image'**
  String get noImage;

  /// No description provided for @currencyFormat.
  ///
  /// In en, this message translates to:
  /// **'Rs. {price}'**
  String currencyFormat(Object price);

  /// No description provided for @updateProductDesc.
  ///
  /// In en, this message translates to:
  /// **'Update product information and manage inventory'**
  String get updateProductDesc;

  /// No description provided for @createProductDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a new product for your store'**
  String get createProductDesc;

  /// No description provided for @updatingProduct.
  ///
  /// In en, this message translates to:
  /// **'Updating product...'**
  String get updatingProduct;

  /// No description provided for @creatingProduct.
  ///
  /// In en, this message translates to:
  /// **'Creating product...'**
  String get creatingProduct;

  /// No description provided for @confirmDeleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String confirmDeleteProduct(Object name);

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @categoriesDisplayedHere.
  ///
  /// In en, this message translates to:
  /// **'Categories will be displayed here'**
  String get categoriesDisplayedHere;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get editCategory;

  /// No description provided for @createCategory.
  ///
  /// In en, this message translates to:
  /// **'Create Category'**
  String get createCategory;

  /// No description provided for @updateCategory.
  ///
  /// In en, this message translates to:
  /// **'Update Category'**
  String get updateCategory;

  /// No description provided for @addYourFirstCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Your First Category'**
  String get addYourFirstCategory;

  /// No description provided for @descriptionEn.
  ///
  /// In en, this message translates to:
  /// **'English Description'**
  String get descriptionEn;

  /// No description provided for @descriptionNp.
  ///
  /// In en, this message translates to:
  /// **'Nepali Description'**
  String get descriptionNp;

  /// No description provided for @nameEnRequired.
  ///
  /// In en, this message translates to:
  /// **'English name is required'**
  String get nameEnRequired;

  /// No description provided for @nameNpRequired.
  ///
  /// In en, this message translates to:
  /// **'Nepali name is required'**
  String get nameNpRequired;

  /// No description provided for @nameEnHint.
  ///
  /// In en, this message translates to:
  /// **'Enter category name in English'**
  String get nameEnHint;

  /// No description provided for @nameNpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter category name in Nepali'**
  String get nameNpHint;

  /// No description provided for @descriptionEnHint.
  ///
  /// In en, this message translates to:
  /// **'Enter description in English (optional)'**
  String get descriptionEnHint;

  /// No description provided for @descriptionNpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter description in Nepali (optional)'**
  String get descriptionNpHint;

  /// No description provided for @categoryImage.
  ///
  /// In en, this message translates to:
  /// **'Category Image'**
  String get categoryImage;

  /// No description provided for @orEnterImageURL.
  ///
  /// In en, this message translates to:
  /// **'Or enter image URL'**
  String get orEnterImageURL;

  /// No description provided for @applyURL.
  ///
  /// In en, this message translates to:
  /// **'Apply URL'**
  String get applyURL;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategory;

  /// No description provided for @confirmDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this category?'**
  String get confirmDeleteCategory;

  /// No description provided for @deleteCategoryWarning.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete the category and cannot be undone.'**
  String get deleteCategoryWarning;

  /// No description provided for @selectImage.
  ///
  /// In en, this message translates to:
  /// **'Select Image'**
  String get selectImage;

  /// No description provided for @takePicture.
  ///
  /// In en, this message translates to:
  /// **'Take Picture'**
  String get takePicture;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @searchCategories.
  ///
  /// In en, this message translates to:
  /// **'Search categories by name or description...'**
  String get searchCategories;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No categories match your search'**
  String get noSearchResults;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear Search'**
  String get clearSearch;

  /// No description provided for @errorLoadingCategories.
  ///
  /// In en, this message translates to:
  /// **'Error loading categories'**
  String get errorLoadingCategories;

  /// No description provided for @categoryCreated.
  ///
  /// In en, this message translates to:
  /// **'Category created successfully'**
  String get categoryCreated;

  /// No description provided for @categoryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Category updated successfully'**
  String get categoryUpdated;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted successfully'**
  String get categoryDeleted;

  /// No description provided for @uploadAnImage.
  ///
  /// In en, this message translates to:
  /// **'Upload an Image'**
  String get uploadAnImage;

  /// No description provided for @uploadOptions.
  ///
  /// In en, this message translates to:
  /// **'Upload Options'**
  String get uploadOptions;

  /// No description provided for @searchResultsFor.
  ///
  /// In en, this message translates to:
  /// **'Search results for \"{searchQuery}\"'**
  String searchResultsFor(Object searchQuery);

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage your product categories'**
  String get manageCategories;

  /// No description provided for @searchCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Search categories by name or description...'**
  String get searchCategoriesHint;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to take pictures'**
  String get cameraPermissionDenied;

  /// No description provided for @errorCapturingImage.
  ///
  /// In en, this message translates to:
  /// **'Error capturing image'**
  String get errorCapturingImage;

  /// No description provided for @searchingCategories.
  ///
  /// In en, this message translates to:
  /// **'Searching categories...'**
  String get searchingCategories;

  /// No description provided for @productCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Products'**
  String productCount(Object count);

  /// No description provided for @productCountSingular.
  ///
  /// In en, this message translates to:
  /// **'1 Product'**
  String get productCountSingular;

  /// No description provided for @imageRequired.
  ///
  /// In en, this message translates to:
  /// **'Image is required'**
  String get imageRequired;

  /// No description provided for @noImageSelected.
  ///
  /// In en, this message translates to:
  /// **'No image selected'**
  String get noImageSelected;

  /// No description provided for @dragToRearrangeCategories.
  ///
  /// In en, this message translates to:
  /// **'Drag to rearrange categories'**
  String get dragToRearrangeCategories;

  /// No description provided for @categoryDetails.
  ///
  /// In en, this message translates to:
  /// **'Category Details'**
  String get categoryDetails;

  /// No description provided for @productStats.
  ///
  /// In en, this message translates to:
  /// **'Product Stats'**
  String get productStats;

  /// No description provided for @totalItems.
  ///
  /// In en, this message translates to:
  /// **'Total Items'**
  String get totalItems;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get lastUpdated;

  /// No description provided for @enterNameEn.
  ///
  /// In en, this message translates to:
  /// **'Enter English name'**
  String get enterNameEn;

  /// No description provided for @enterNameNp.
  ///
  /// In en, this message translates to:
  /// **'Enter Nepali name'**
  String get enterNameNp;

  /// No description provided for @enterDescriptionEn.
  ///
  /// In en, this message translates to:
  /// **'Enter English description'**
  String get enterDescriptionEn;

  /// No description provided for @enterDescriptionNp.
  ///
  /// In en, this message translates to:
  /// **'Enter Nepali description'**
  String get enterDescriptionNp;

  /// No description provided for @imageUploadedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Image uploaded successfully'**
  String get imageUploadedSuccessfully;

  /// No description provided for @failedToLoadCategories.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories'**
  String get failedToLoadCategories;

  /// No description provided for @areYouSureDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String areYouSureDeleteCategory(Object name);

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @cartItemsDisplayedHere.
  ///
  /// In en, this message translates to:
  /// **'Cart items will be displayed here'**
  String get cartItemsDisplayedHere;

  /// No description provided for @wishlistItemsDisplayedHere.
  ///
  /// In en, this message translates to:
  /// **'Wishlist items will be displayed here'**
  String get wishlistItemsDisplayedHere;

  /// No description provided for @orderPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order Placed Successfully'**
  String get orderPlaced;

  /// No description provided for @orderFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to Place Order'**
  String get orderFailed;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @userId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get userId;

  /// No description provided for @registrationDate.
  ///
  /// In en, this message translates to:
  /// **'Registration Date'**
  String get registrationDate;

  /// No description provided for @fcmToken.
  ///
  /// In en, this message translates to:
  /// **'FCM Token'**
  String get fcmToken;

  /// No description provided for @copyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get copyToClipboard;

  /// No description provided for @addresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get addresses;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @defaults.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaults;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add Address'**
  String get addAddress;

  /// No description provided for @editAddress.
  ///
  /// In en, this message translates to:
  /// **'Edit Address'**
  String get editAddress;

  /// No description provided for @addressLine.
  ///
  /// In en, this message translates to:
  /// **'Address Line'**
  String get addressLine;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get postalCode;

  /// No description provided for @setAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as Default'**
  String get setAsDefault;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @dashboardOverview.
  ///
  /// In en, this message translates to:
  /// **'Dashboard Overview'**
  String get dashboardOverview;

  /// No description provided for @totalUsers.
  ///
  /// In en, this message translates to:
  /// **'Total Users'**
  String get totalUsers;

  /// No description provided for @totalProducts.
  ///
  /// In en, this message translates to:
  /// **'Total Products'**
  String get totalProducts;

  /// No description provided for @totalOrders.
  ///
  /// In en, this message translates to:
  /// **'Total Orders'**
  String get totalOrders;

  /// No description provided for @totalRevenue.
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get totalRevenue;

  /// No description provided for @totalCategories.
  ///
  /// In en, this message translates to:
  /// **'Total Categories'**
  String get totalCategories;

  /// No description provided for @totalBanners.
  ///
  /// In en, this message translates to:
  /// **'Total Banners'**
  String get totalBanners;

  /// No description provided for @totalShorts.
  ///
  /// In en, this message translates to:
  /// **'Total Shorts'**
  String get totalShorts;

  /// No description provided for @totalReviews.
  ///
  /// In en, this message translates to:
  /// **'Total Reviews'**
  String get totalReviews;

  /// No description provided for @revenueOverview.
  ///
  /// In en, this message translates to:
  /// **'Revenue Overview'**
  String get revenueOverview;

  /// No description provided for @recentOrders.
  ///
  /// In en, this message translates to:
  /// **'Recent Orders'**
  String get recentOrders;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @viewAnalytics.
  ///
  /// In en, this message translates to:
  /// **'View Analytics'**
  String get viewAnalytics;

  /// No description provided for @detailedAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Detailed Analytics'**
  String get detailedAnalytics;

  /// No description provided for @viewAllOrders.
  ///
  /// In en, this message translates to:
  /// **'View All Orders'**
  String get viewAllOrders;

  /// No description provided for @adminLogin.
  ///
  /// In en, this message translates to:
  /// **'Admin Login'**
  String get adminLogin;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @secureAdminAccess.
  ///
  /// In en, this message translates to:
  /// **'Secure Admin Access'**
  String get secureAdminAccess;

  /// No description provided for @loadingWithLimitedData.
  ///
  /// In en, this message translates to:
  /// **'Loading with limited data...'**
  String get loadingWithLimitedData;

  /// No description provided for @loadingYourData.
  ///
  /// In en, this message translates to:
  /// **'Loading your data'**
  String get loadingYourData;

  /// No description provided for @adminLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Access your admin dashboard securely'**
  String get adminLoginSubtitle;

  /// No description provided for @dashboardAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get dashboardAnalytics;

  /// No description provided for @realtimeInsights.
  ///
  /// In en, this message translates to:
  /// **'Real-time insights'**
  String get realtimeInsights;

  /// No description provided for @securityFeatures.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityFeatures;

  /// No description provided for @enterpriseGrade.
  ///
  /// In en, this message translates to:
  /// **'Enterprise grade'**
  String get enterpriseGrade;

  /// No description provided for @performanceOptimized.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performanceOptimized;

  /// No description provided for @lightningFast.
  ///
  /// In en, this message translates to:
  /// **'Lightning fast'**
  String get lightningFast;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password'**
  String get invalidCredentials;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too short'**
  String get invalidPassword;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection'**
  String get networkError;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Server is temporarily unavailable'**
  String get serverError;

  /// No description provided for @main.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get main;

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// No description provided for @topRatedProducts.
  ///
  /// In en, this message translates to:
  /// **'Top Rated Products'**
  String get topRatedProducts;

  /// No description provided for @lowStockProducts.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Products'**
  String get lowStockProducts;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Profile Settings'**
  String get profileSettings;

  /// No description provided for @banners.
  ///
  /// In en, this message translates to:
  /// **'Banners'**
  String get banners;

  /// No description provided for @banner.
  ///
  /// In en, this message translates to:
  /// **'Banner'**
  String get banner;

  /// No description provided for @addBanner.
  ///
  /// In en, this message translates to:
  /// **'Add Banner'**
  String get addBanner;

  /// No description provided for @editBanner.
  ///
  /// In en, this message translates to:
  /// **'Edit Banner'**
  String get editBanner;

  /// No description provided for @bannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Banner Title'**
  String get bannerTitle;

  /// No description provided for @bannerTitleEn.
  ///
  /// In en, this message translates to:
  /// **'Banner Title (English)'**
  String get bannerTitleEn;

  /// No description provided for @bannerTitleNp.
  ///
  /// In en, this message translates to:
  /// **'Banner Title (Nepali)'**
  String get bannerTitleNp;

  /// No description provided for @bannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtitle'**
  String get bannerSubtitle;

  /// No description provided for @bannerSubtitleEn.
  ///
  /// In en, this message translates to:
  /// **'Subtitle (English)'**
  String get bannerSubtitleEn;

  /// No description provided for @bannerSubtitleNp.
  ///
  /// In en, this message translates to:
  /// **'Subtitle (Nepali)'**
  String get bannerSubtitleNp;

  /// No description provided for @bannerImage.
  ///
  /// In en, this message translates to:
  /// **'Banner Image'**
  String get bannerImage;

  /// No description provided for @actionLink.
  ///
  /// In en, this message translates to:
  /// **'Action Link'**
  String get actionLink;

  /// No description provided for @displayOrder.
  ///
  /// In en, this message translates to:
  /// **'Display Order'**
  String get displayOrder;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @isActive.
  ///
  /// In en, this message translates to:
  /// **'Is Active'**
  String get isActive;

  /// No description provided for @uploadBannerImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Banner Image'**
  String get uploadBannerImage;

  /// No description provided for @bannerImageRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Recommended size is 1920x500 pixels'**
  String get bannerImageRecommendation;

  /// No description provided for @advancedSettings.
  ///
  /// In en, this message translates to:
  /// **'Advanced Settings'**
  String get advancedSettings;

  /// No description provided for @deleteBanner.
  ///
  /// In en, this message translates to:
  /// **'Delete Banner'**
  String get deleteBanner;

  /// No description provided for @confirmDeleteBanner.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this banner?'**
  String get confirmDeleteBanner;

  /// No description provided for @noBannersFound.
  ///
  /// In en, this message translates to:
  /// **'No banners found'**
  String get noBannersFound;

  /// No description provided for @addYourFirstBanner.
  ///
  /// In en, this message translates to:
  /// **'Add Your First Banner'**
  String get addYourFirstBanner;

  /// No description provided for @bannerCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Banner created successfully'**
  String get bannerCreatedSuccess;

  /// No description provided for @bannerUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Banner updated successfully'**
  String get bannerUpdatedSuccess;

  /// No description provided for @bannerDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Banner deleted successfully'**
  String get bannerDeletedSuccess;

  /// No description provided for @failedToLoadBanners.
  ///
  /// In en, this message translates to:
  /// **'Failed to load banners'**
  String get failedToLoadBanners;

  /// No description provided for @bannerLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Enter link to open when banner is clicked'**
  String get bannerLinkHint;

  /// No description provided for @showBannerOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'Show this banner on the website'**
  String get showBannerOnWebsite;

  /// No description provided for @lowerOrderFirst.
  ///
  /// In en, this message translates to:
  /// **'Lower order values appear first'**
  String get lowerOrderFirst;

  /// No description provided for @short.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get short;

  /// No description provided for @addShort.
  ///
  /// In en, this message translates to:
  /// **'Add Short'**
  String get addShort;

  /// No description provided for @editShort.
  ///
  /// In en, this message translates to:
  /// **'Edit Short'**
  String get editShort;

  /// No description provided for @shortTitle.
  ///
  /// In en, this message translates to:
  /// **'Short Title'**
  String get shortTitle;

  /// No description provided for @shortTitleEn.
  ///
  /// In en, this message translates to:
  /// **'Title (English)'**
  String get shortTitleEn;

  /// No description provided for @shortTitleNp.
  ///
  /// In en, this message translates to:
  /// **'Title (Nepali)'**
  String get shortTitleNp;

  /// No description provided for @shortDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get shortDescription;

  /// No description provided for @shortDescriptionEn.
  ///
  /// In en, this message translates to:
  /// **'Description (English)'**
  String get shortDescriptionEn;

  /// No description provided for @shortDescriptionNp.
  ///
  /// In en, this message translates to:
  /// **'Description (Nepali)'**
  String get shortDescriptionNp;

  /// No description provided for @videoUrl.
  ///
  /// In en, this message translates to:
  /// **'Video URL'**
  String get videoUrl;

  /// No description provided for @thumbnailUrl.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail URL'**
  String get thumbnailUrl;

  /// No description provided for @uploadVideo.
  ///
  /// In en, this message translates to:
  /// **'Upload Video'**
  String get uploadVideo;

  /// No description provided for @uploadThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Upload Thumbnail'**
  String get uploadThumbnail;

  /// No description provided for @linkToProduct.
  ///
  /// In en, this message translates to:
  /// **'Link to Product'**
  String get linkToProduct;

  /// No description provided for @selectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select Product'**
  String get selectProduct;

  /// No description provided for @videoRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Recommended aspect ratio is 9:16 (vertical) with max length of 60 seconds'**
  String get videoRecommendation;

  /// No description provided for @thumbnailRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Upload a thumbnail image for your short video'**
  String get thumbnailRecommendation;

  /// No description provided for @noVideoSelected.
  ///
  /// In en, this message translates to:
  /// **'No video selected'**
  String get noVideoSelected;

  /// No description provided for @noThumbnailSelected.
  ///
  /// In en, this message translates to:
  /// **'No thumbnail selected'**
  String get noThumbnailSelected;

  /// No description provided for @uploadingVideo.
  ///
  /// In en, this message translates to:
  /// **'Uploading video...'**
  String get uploadingVideo;

  /// No description provided for @uploadingThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Uploading thumbnail...'**
  String get uploadingThumbnail;

  /// No description provided for @viewCount.
  ///
  /// In en, this message translates to:
  /// **'views'**
  String get viewCount;

  /// No description provided for @likeCount.
  ///
  /// In en, this message translates to:
  /// **'likes'**
  String get likeCount;

  /// No description provided for @linkedToProduct.
  ///
  /// In en, this message translates to:
  /// **'Linked to product'**
  String get linkedToProduct;

  /// No description provided for @deleteShort.
  ///
  /// In en, this message translates to:
  /// **'Delete Short'**
  String get deleteShort;

  /// No description provided for @confirmDeleteShort.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this short?'**
  String get confirmDeleteShort;

  /// No description provided for @noShortsFound.
  ///
  /// In en, this message translates to:
  /// **'No shorts found'**
  String get noShortsFound;

  /// No description provided for @addYourFirstShort.
  ///
  /// In en, this message translates to:
  /// **'Add Your First Short'**
  String get addYourFirstShort;

  /// No description provided for @shortCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Short created successfully'**
  String get shortCreatedSuccess;

  /// No description provided for @shortUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Short updated successfully'**
  String get shortUpdatedSuccess;

  /// No description provided for @shortDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Short deleted successfully'**
  String get shortDeletedSuccess;

  /// No description provided for @failedToLoadShorts.
  ///
  /// In en, this message translates to:
  /// **'Failed to load shorts'**
  String get failedToLoadShorts;

  /// No description provided for @pleaseUploadVideo.
  ///
  /// In en, this message translates to:
  /// **'Please upload a video or provide a video URL'**
  String get pleaseUploadVideo;

  /// No description provided for @pleaseUploadThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Please upload a thumbnail or provide a thumbnail URL'**
  String get pleaseUploadThumbnail;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @thumbnail.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail'**
  String get thumbnail;

  /// No description provided for @recordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record Video'**
  String get recordVideo;

  /// No description provided for @shortsDisplayedHere.
  ///
  /// In en, this message translates to:
  /// **'Product videos will be displayed here'**
  String get shortsDisplayedHere;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @orderItems.
  ///
  /// In en, this message translates to:
  /// **'Order Items'**
  String get orderItems;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @orderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get orderStatus;

  /// No description provided for @orderDate.
  ///
  /// In en, this message translates to:
  /// **'Order Date'**
  String get orderDate;

  /// No description provided for @shippingInformation.
  ///
  /// In en, this message translates to:
  /// **'Shipping Information'**
  String get shippingInformation;

  /// No description provided for @shippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Shipping Address'**
  String get shippingAddress;

  /// No description provided for @billingAddress.
  ///
  /// In en, this message translates to:
  /// **'Billing Address'**
  String get billingAddress;

  /// No description provided for @paymentInformation.
  ///
  /// In en, this message translates to:
  /// **'Payment Information'**
  String get paymentInformation;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get paymentStatus;

  /// No description provided for @updateStatus.
  ///
  /// In en, this message translates to:
  /// **'Update Status'**
  String get updateStatus;

  /// No description provided for @updateOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'Update Order Status'**
  String get updateOrderStatus;

  /// No description provided for @currentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current Status'**
  String get currentStatus;

  /// No description provided for @newStatus.
  ///
  /// In en, this message translates to:
  /// **'New Status'**
  String get newStatus;

  /// No description provided for @backToOrders.
  ///
  /// In en, this message translates to:
  /// **'Back to Orders'**
  String get backToOrders;

  /// No description provided for @transactionId.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID'**
  String get transactionId;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @markAsPending.
  ///
  /// In en, this message translates to:
  /// **'Mark as Pending'**
  String get markAsPending;

  /// No description provided for @markAsProcessing.
  ///
  /// In en, this message translates to:
  /// **'Mark as Processing'**
  String get markAsProcessing;

  /// No description provided for @markAsShipped.
  ///
  /// In en, this message translates to:
  /// **'Mark as Shipped'**
  String get markAsShipped;

  /// No description provided for @markAsDelivered.
  ///
  /// In en, this message translates to:
  /// **'Mark as Delivered'**
  String get markAsDelivered;

  /// No description provided for @markAsCancelled.
  ///
  /// In en, this message translates to:
  /// **'Mark as Cancelled'**
  String get markAsCancelled;

  /// No description provided for @markAsReturned.
  ///
  /// In en, this message translates to:
  /// **'Mark as Returned'**
  String get markAsReturned;

  /// No description provided for @markAsRefunded.
  ///
  /// In en, this message translates to:
  /// **'Mark as Refunded'**
  String get markAsRefunded;

  /// No description provided for @allOrders.
  ///
  /// In en, this message translates to:
  /// **'All Orders'**
  String get allOrders;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @shipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get shipped;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @returned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get returned;

  /// No description provided for @refunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get refunded;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery'**
  String get cashOnDelivery;

  /// No description provided for @card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get card;

  /// No description provided for @paypal.
  ///
  /// In en, this message translates to:
  /// **'PayPal'**
  String get paypal;

  /// No description provided for @bankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get bankTransfer;

  /// No description provided for @customerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get customerDetails;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get unitPrice;

  /// No description provided for @trackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track Order'**
  String get trackOrder;

  /// No description provided for @orderId.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get orderId;

  /// No description provided for @enterOrderId.
  ///
  /// In en, this message translates to:
  /// **'Enter order ID'**
  String get enterOrderId;

  /// No description provided for @noOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'No orders found'**
  String get noOrdersFound;

  /// No description provided for @noOrdersWithStatus.
  ///
  /// In en, this message translates to:
  /// **'No {status} orders found'**
  String noOrdersWithStatus(Object status);

  /// No description provided for @orderStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Order status updated to {status}'**
  String orderStatusUpdated(Object status);

  /// No description provided for @failedToLoadOrders.
  ///
  /// In en, this message translates to:
  /// **'Failed to load orders'**
  String get failedToLoadOrders;

  /// No description provided for @failedToLoadOrderDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load order details'**
  String get failedToLoadOrderDetails;

  /// No description provided for @failedToUpdateOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to update order status'**
  String get failedToUpdateOrderStatus;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @userDetails.
  ///
  /// In en, this message translates to:
  /// **'User Details'**
  String get userDetails;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search users...'**
  String get searchUsers;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get noUsersFound;

  /// No description provided for @noUsersMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No users match your search'**
  String get noUsersMatchSearch;

  /// No description provided for @failedToLoadUsers.
  ///
  /// In en, this message translates to:
  /// **'Failed to load users'**
  String get failedToLoadUsers;

  /// No description provided for @failedToLoadUserDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load user details'**
  String get failedToLoadUserDetails;

  /// No description provided for @promoteToAdmin.
  ///
  /// In en, this message translates to:
  /// **'Promote to Admin'**
  String get promoteToAdmin;

  /// No description provided for @promoteUserConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to promote this user to admin?'**
  String get promoteUserConfirm;

  /// No description provided for @adminAccessWarning.
  ///
  /// In en, this message translates to:
  /// **'This user will have full access to the admin panel and all its features.'**
  String get adminAccessWarning;

  /// No description provided for @deleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete User'**
  String get deleteUser;

  /// No description provided for @deleteUserConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this user?'**
  String get deleteUserConfirm;

  /// No description provided for @deleteUserWarning.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. All user data, including orders and addresses, will be permanently deleted.'**
  String get deleteUserWarning;

  /// No description provided for @userRoleUpdated.
  ///
  /// In en, this message translates to:
  /// **'User role updated to {role}'**
  String userRoleUpdated(Object role);

  /// No description provided for @userDeleted.
  ///
  /// In en, this message translates to:
  /// **'User deleted successfully'**
  String get userDeleted;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @backToUsers.
  ///
  /// In en, this message translates to:
  /// **'Back to Users'**
  String get backToUsers;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @moderator.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get moderator;

  /// No description provided for @seller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get seller;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @reviewDetails.
  ///
  /// In en, this message translates to:
  /// **'Review Details'**
  String get reviewDetails;

  /// No description provided for @searchReviews.
  ///
  /// In en, this message translates to:
  /// **'Search reviews...'**
  String get searchReviews;

  /// No description provided for @noReviewsFound.
  ///
  /// In en, this message translates to:
  /// **'No reviews found'**
  String get noReviewsFound;

  /// No description provided for @noReviewsMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No reviews match your search'**
  String get noReviewsMatchSearch;

  /// No description provided for @failedToLoadReviews.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reviews'**
  String get failedToLoadReviews;

  /// No description provided for @failedToLoadReviewDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load review details'**
  String get failedToLoadReviewDetails;

  /// No description provided for @deleteReview.
  ///
  /// In en, this message translates to:
  /// **'Delete Review'**
  String get deleteReview;

  /// No description provided for @deleteReviewConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this review?'**
  String get deleteReviewConfirm;

  /// No description provided for @reviewDeleted.
  ///
  /// In en, this message translates to:
  /// **'Review deleted successfully'**
  String get reviewDeleted;

  /// No description provided for @reviewStatistics.
  ///
  /// In en, this message translates to:
  /// **'Review Statistics'**
  String get reviewStatistics;

  /// No description provided for @averageRating.
  ///
  /// In en, this message translates to:
  /// **'Average Rating'**
  String get averageRating;

  /// No description provided for @reviewsFor.
  ///
  /// In en, this message translates to:
  /// **'Reviews for {product}'**
  String reviewsFor(Object product);

  /// No description provided for @productInformation.
  ///
  /// In en, this message translates to:
  /// **'Product Information'**
  String get productInformation;

  /// No description provided for @productId.
  ///
  /// In en, this message translates to:
  /// **'Product ID'**
  String get productId;

  /// No description provided for @viewProduct.
  ///
  /// In en, this message translates to:
  /// **'View Product'**
  String get viewProduct;

  /// No description provided for @enterProductId.
  ///
  /// In en, this message translates to:
  /// **'Enter product ID'**
  String get enterProductId;

  /// No description provided for @commentEn.
  ///
  /// In en, this message translates to:
  /// **'Comment (English)'**
  String get commentEn;

  /// No description provided for @commentNp.
  ///
  /// In en, this message translates to:
  /// **'Comment (Nepali)'**
  String get commentNp;

  /// No description provided for @noComment.
  ///
  /// In en, this message translates to:
  /// **'No comment provided'**
  String get noComment;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @backToReviews.
  ///
  /// In en, this message translates to:
  /// **'Back to Reviews'**
  String get backToReviews;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @contentManagement.
  ///
  /// In en, this message translates to:
  /// **'Content Management'**
  String get contentManagement;

  /// No description provided for @enableDisableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable or disable notifications'**
  String get enableDisableNotifications;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditions;

  /// No description provided for @aboutAppDescription.
  ///
  /// In en, this message translates to:
  /// **'Dripmandu Admin is a powerful e-commerce management tool designed to help you manage your online store effectively.'**
  String get aboutAppDescription;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved successfully'**
  String get settingsSaved;

  /// No description provided for @failedToLoadSettings.
  ///
  /// In en, this message translates to:
  /// **'Failed to load settings'**
  String get failedToLoadSettings;

  /// No description provided for @documentTitle.
  ///
  /// In en, this message translates to:
  /// **'Document Title'**
  String get documentTitle;

  /// No description provided for @startTypingHere.
  ///
  /// In en, this message translates to:
  /// **'Start typing here...'**
  String get startTypingHere;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @documentSaved.
  ///
  /// In en, this message translates to:
  /// **'Document saved successfully'**
  String get documentSaved;

  /// No description provided for @unsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Unsaved Changes'**
  String get unsavedChanges;

  /// No description provided for @unsavedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Are you sure you want to leave?'**
  String get unsavedChangesMessage;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @contentSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Content saved successfully'**
  String get contentSavedSuccessfully;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @faq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get faq;

  /// No description provided for @shippingPolicy.
  ///
  /// In en, this message translates to:
  /// **'Shipping Policy'**
  String get shippingPolicy;

  /// No description provided for @returnPolicy.
  ///
  /// In en, this message translates to:
  /// **'Return Policy'**
  String get returnPolicy;

  /// No description provided for @contentDetails.
  ///
  /// In en, this message translates to:
  /// **'Content Details'**
  String get contentDetails;

  /// No description provided for @failedToLoadContent.
  ///
  /// In en, this message translates to:
  /// **'Failed to load content'**
  String get failedToLoadContent;

  /// No description provided for @bold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get bold;

  /// No description provided for @italic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get italic;

  /// No description provided for @underline.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get underline;

  /// No description provided for @bulletList.
  ///
  /// In en, this message translates to:
  /// **'Bullet List'**
  String get bulletList;

  /// No description provided for @numberedList.
  ///
  /// In en, this message translates to:
  /// **'Numbered List'**
  String get numberedList;

  /// No description provided for @alignLeft.
  ///
  /// In en, this message translates to:
  /// **'Align Left'**
  String get alignLeft;

  /// No description provided for @alignCenter.
  ///
  /// In en, this message translates to:
  /// **'Align Center'**
  String get alignCenter;

  /// No description provided for @alignRight.
  ///
  /// In en, this message translates to:
  /// **'Align Right'**
  String get alignRight;

  /// No description provided for @heading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get heading;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// No description provided for @sendNotification.
  ///
  /// In en, this message translates to:
  /// **'Send Notification'**
  String get sendNotification;

  /// No description provided for @sendYourFirstNotification.
  ///
  /// In en, this message translates to:
  /// **'Send Your First Notification'**
  String get sendYourFirstNotification;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No Notifications Found'**
  String get noNotifications;

  /// No description provided for @failedToLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notifications'**
  String get failedToLoadNotifications;

  /// No description provided for @totalNotifications.
  ///
  /// In en, this message translates to:
  /// **'Total Notifications'**
  String get totalNotifications;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark All as Read'**
  String get markAllAsRead;

  /// No description provided for @markAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as Read'**
  String get markAsRead;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Title'**
  String get notificationTitle;

  /// No description provided for @notificationBody.
  ///
  /// In en, this message translates to:
  /// **'Notification Body'**
  String get notificationBody;

  /// No description provided for @enterNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter notification title'**
  String get enterNotificationTitle;

  /// No description provided for @enterNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Enter notification message'**
  String get enterNotificationBody;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequired;

  /// No description provided for @bodyRequired.
  ///
  /// In en, this message translates to:
  /// **'Message body is required'**
  String get bodyRequired;

  /// No description provided for @notificationType.
  ///
  /// In en, this message translates to:
  /// **'Notification Type'**
  String get notificationType;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @promotion.
  ///
  /// In en, this message translates to:
  /// **'Promotion'**
  String get promotion;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @notificationSent.
  ///
  /// In en, this message translates to:
  /// **'Notification sent successfully'**
  String get notificationSent;

  /// No description provided for @failedToSendNotification.
  ///
  /// In en, this message translates to:
  /// **'Failed to send notification'**
  String get failedToSendNotification;

  /// No description provided for @notificationDetails.
  ///
  /// In en, this message translates to:
  /// **'Notification Details'**
  String get notificationDetails;

  /// No description provided for @recipients.
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get recipients;

  /// No description provided for @sendToAllUsers.
  ///
  /// In en, this message translates to:
  /// **'Send to All Users'**
  String get sendToAllUsers;

  /// No description provided for @notificationWillBeSentToAllUsers.
  ///
  /// In en, this message translates to:
  /// **'Notification will be sent to all registered users'**
  String get notificationWillBeSentToAllUsers;

  /// No description provided for @selectUsers.
  ///
  /// In en, this message translates to:
  /// **'Select Users'**
  String get selectUsers;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get selected;

  /// No description provided for @pleaseSelectAtLeastOneUser.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one user'**
  String get pleaseSelectAtLeastOneUser;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @transaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transaction;

  /// No description provided for @transactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction Details'**
  String get transactionDetails;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No Transactions Found'**
  String get noTransactions;

  /// No description provided for @failedToLoadTransactions.
  ///
  /// In en, this message translates to:
  /// **'Failed to load transactions'**
  String get failedToLoadTransactions;

  /// No description provided for @failedToLoadTransactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load transaction details'**
  String get failedToLoadTransactionDetails;

  /// No description provided for @totalTransactions.
  ///
  /// In en, this message translates to:
  /// **'Total Transactions'**
  String get totalTransactions;

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @providerTransactionId.
  ///
  /// In en, this message translates to:
  /// **'Provider Transaction ID'**
  String get providerTransactionId;

  /// No description provided for @providerResponse.
  ///
  /// In en, this message translates to:
  /// **'Provider Response'**
  String get providerResponse;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not Available'**
  String get notAvailable;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @viewOrder.
  ///
  /// In en, this message translates to:
  /// **'View Order'**
  String get viewOrder;

  /// No description provided for @filterByDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by Date'**
  String get filterByDate;

  /// No description provided for @filterByStatus.
  ///
  /// In en, this message translates to:
  /// **'Filter by Status'**
  String get filterByStatus;

  /// No description provided for @filterByPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Filter by Payment Method'**
  String get filterByPaymentMethod;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFilters;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @reportPeriod.
  ///
  /// In en, this message translates to:
  /// **'Report Period'**
  String get reportPeriod;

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

  /// No description provided for @thisQuarter.
  ///
  /// In en, this message translates to:
  /// **'This Quarter'**
  String get thisQuarter;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// No description provided for @customDate.
  ///
  /// In en, this message translates to:
  /// **'Custom Date'**
  String get customDate;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get to;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @categoryAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Category Analytics'**
  String get categoryAnalytics;

  /// No description provided for @paymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get paymentMethods;

  /// No description provided for @revenueTrend.
  ///
  /// In en, this message translates to:
  /// **'Revenue Trend'**
  String get revenueTrend;

  /// No description provided for @failedToLoadReports.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reports'**
  String get failedToLoadReports;

  /// No description provided for @manageBanners.
  ///
  /// In en, this message translates to:
  /// **'Manage promotional banners'**
  String get manageBanners;

  /// No description provided for @createYourFirstBanner.
  ///
  /// In en, this message translates to:
  /// **'Create your first banner to showcase promotions'**
  String get createYourFirstBanner;

  /// No description provided for @createBanner.
  ///
  /// In en, this message translates to:
  /// **'Create Banner'**
  String get createBanner;

  /// No description provided for @updateBanner.
  ///
  /// In en, this message translates to:
  /// **'Update Banner'**
  String get updateBanner;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get goodEvening;

  /// No description provided for @hi.
  ///
  /// In en, this message translates to:
  /// **'Hi'**
  String get hi;

  /// No description provided for @noBannersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No banners available'**
  String get noBannersAvailable;

  /// No description provided for @noCategoriesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No categories available'**
  String get noCategoriesAvailable;

  /// No description provided for @noProductsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get noProductsAvailable;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Search Results'**
  String get searchResults;

  /// No description provided for @noResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results found for'**
  String get noResultsFor;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @selectSize.
  ///
  /// In en, this message translates to:
  /// **'Select Size'**
  String get selectSize;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select Color'**
  String get selectColor;

  /// No description provided for @relatedProducts.
  ///
  /// In en, this message translates to:
  /// **'More From Store'**
  String get relatedProducts;

  /// No description provided for @only.
  ///
  /// In en, this message translates to:
  /// **'Only'**
  String get only;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get left;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get off;

  /// No description provided for @emptyWishlist.
  ///
  /// In en, this message translates to:
  /// **'Your Wishlist is Empty'**
  String get emptyWishlist;

  /// No description provided for @emptyWishlistDescription.
  ///
  /// In en, this message translates to:
  /// **'Save your favorite items here to buy later'**
  String get emptyWishlistDescription;

  /// No description provided for @clearWishlist.
  ///
  /// In en, this message translates to:
  /// **'Clear Wishlist'**
  String get clearWishlist;

  /// No description provided for @clearWishlistConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear your entire wishlist?'**
  String get clearWishlistConfirmation;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View Cart'**
  String get viewCart;

  /// No description provided for @emptyCart.
  ///
  /// In en, this message translates to:
  /// **'Your Cart is Empty'**
  String get emptyCart;

  /// No description provided for @emptyCartDescription.
  ///
  /// In en, this message translates to:
  /// **'Looks like you haven\'t added anything to your cart yet'**
  String get emptyCartDescription;

  /// No description provided for @clearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear Cart'**
  String get clearCart;

  /// No description provided for @clearCartConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear your entire cart?'**
  String get clearCartConfirmation;

  /// No description provided for @viewWishlist.
  ///
  /// In en, this message translates to:
  /// **'View Wishlist'**
  String get viewWishlist;

  /// No description provided for @youSaved.
  ///
  /// In en, this message translates to:
  /// **'You Saved'**
  String get youSaved;

  /// No description provided for @proceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get proceedToCheckout;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'item'**
  String get item;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @startShopping.
  ///
  /// In en, this message translates to:
  /// **'Start Shopping'**
  String get startShopping;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @myWishlist.
  ///
  /// In en, this message translates to:
  /// **'My Wishlist'**
  String get myWishlist;

  /// No description provided for @myCart.
  ///
  /// In en, this message translates to:
  /// **'My Cart'**
  String get myCart;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @myDownloads.
  ///
  /// In en, this message translates to:
  /// **'My Downloads'**
  String get myDownloads;

  /// No description provided for @transactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get transactionHistory;

  /// No description provided for @appInfo.
  ///
  /// In en, this message translates to:
  /// **'App Info'**
  String get appInfo;

  /// No description provided for @termsConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsConditions;

  /// No description provided for @logoutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmation;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @developedBy.
  ///
  /// In en, this message translates to:
  /// **'Developed by'**
  String get developedBy;

  /// No description provided for @updateProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Profile'**
  String get updateProfile;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No Orders Yet'**
  String get noOrders;

  /// No description provided for @noOrdersDescription.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t placed any orders yet'**
  String get noOrdersDescription;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order No: '**
  String get orderNumber;

  /// No description provided for @orderedOn.
  ///
  /// In en, this message translates to:
  /// **'Ordered on'**
  String get orderedOn;

  /// No description provided for @noTransactionsDescription.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any transactions yet'**
  String get noTransactionsDescription;

  /// No description provided for @noDownloads.
  ///
  /// In en, this message translates to:
  /// **'No Downloads'**
  String get noDownloads;

  /// No description provided for @noDownloadsDescription.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any downloads yet'**
  String get noDownloadsDescription;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @thisFeatureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'This feature is coming soon'**
  String get thisFeatureComingSoon;

  /// No description provided for @failedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get failedToLoad;

  /// No description provided for @notLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Not Logged In'**
  String get notLoggedIn;

  /// No description provided for @pleaseLogin.
  ///
  /// In en, this message translates to:
  /// **'Please login to access your profile'**
  String get pleaseLogin;

  /// No description provided for @loginNow.
  ///
  /// In en, this message translates to:
  /// **'Login Now'**
  String get loginNow;

  /// No description provided for @suggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestions;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent Searches'**
  String get recentSearches;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @startSearching.
  ///
  /// In en, this message translates to:
  /// **'Start typing to search products'**
  String get startSearching;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get searching;

  /// No description provided for @shopByCategories.
  ///
  /// In en, this message translates to:
  /// **'Shop by Categories'**
  String get shopByCategories;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get sortBy;

  /// No description provided for @nameAZ.
  ///
  /// In en, this message translates to:
  /// **'Name (A-Z)'**
  String get nameAZ;

  /// No description provided for @nameZA.
  ///
  /// In en, this message translates to:
  /// **'Name (Z-A)'**
  String get nameZA;

  /// No description provided for @priceLowToHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: Low to High'**
  String get priceLowToHigh;

  /// No description provided for @priceHighToLow.
  ///
  /// In en, this message translates to:
  /// **'Price: High to Low'**
  String get priceHighToLow;

  /// No description provided for @newest.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get newest;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @discoverProducts.
  ///
  /// In en, this message translates to:
  /// **'Discover amazing products'**
  String get discoverProducts;

  /// No description provided for @favoriteItems.
  ///
  /// In en, this message translates to:
  /// **'My favorite items'**
  String get favoriteItems;

  /// No description provided for @reviewYourItems.
  ///
  /// In en, this message translates to:
  /// **'Review my items'**
  String get reviewYourItems;

  /// No description provided for @browseByCategory.
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get browseByCategory;

  /// No description provided for @exitApp.
  ///
  /// In en, this message translates to:
  /// **'Exit App'**
  String get exitApp;

  /// No description provided for @exitAppConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit the app?'**
  String get exitAppConfirmation;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddress;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add New'**
  String get addNew;

  /// No description provided for @noAddressFound.
  ///
  /// In en, this message translates to:
  /// **'No address found'**
  String get noAddressFound;

  /// No description provided for @pleaseAddDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Please add a delivery address to continue'**
  String get pleaseAddDeliveryAddress;

  /// No description provided for @addNewAddress.
  ///
  /// In en, this message translates to:
  /// **'Add New Address'**
  String get addNewAddress;

  /// No description provided for @pleaseEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter full name'**
  String get pleaseEnterFullName;

  /// No description provided for @pleaseEnterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter phone number'**
  String get pleaseEnterPhoneNumber;

  /// No description provided for @addressLine1.
  ///
  /// In en, this message translates to:
  /// **'Address Line 1'**
  String get addressLine1;

  /// No description provided for @addressLine2.
  ///
  /// In en, this message translates to:
  /// **'Address Line 2'**
  String get addressLine2;

  /// No description provided for @pleaseEnterPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter postal code'**
  String get pleaseEnterPostalCode;

  /// No description provided for @pleaseEnterAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter address'**
  String get pleaseEnterAddress;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @setAsDefaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Set as default address'**
  String get setAsDefaultAddress;

  /// No description provided for @saveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save Address'**
  String get saveAddress;

  /// No description provided for @defaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultAddress;

  /// No description provided for @payWhenYouReceive.
  ///
  /// In en, this message translates to:
  /// **'Pay when you receive'**
  String get payWhenYouReceive;

  /// No description provided for @payWithEsewa.
  ///
  /// In en, this message translates to:
  /// **'Pay securely with eSewa'**
  String get payWithEsewa;

  /// No description provided for @orderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order Summary'**
  String get orderSummary;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place Order'**
  String get placeOrder;

  /// No description provided for @processingPayment.
  ///
  /// In en, this message translates to:
  /// **'Processing Payment...'**
  String get processingPayment;

  /// No description provided for @verifyingPayment.
  ///
  /// In en, this message translates to:
  /// **'Verifying Payment...'**
  String get verifyingPayment;

  /// No description provided for @orderPlacedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order Placed Successfully!'**
  String get orderPlacedSuccess;

  /// No description provided for @orderSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your order. We\'ll notify you when your order is ready to ship.'**
  String get orderSuccessMessage;

  /// No description provided for @viewOrders.
  ///
  /// In en, this message translates to:
  /// **'View My Orders'**
  String get viewOrders;

  /// No description provided for @vat.
  ///
  /// In en, this message translates to:
  /// **'Value Added Tax (VAT)'**
  String get vat;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get updatePassword;

  /// No description provided for @addPassword.
  ///
  /// In en, this message translates to:
  /// **'Add Password'**
  String get addPassword;

  /// No description provided for @updatePasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your old password and choose a new one'**
  String get updatePasswordDescription;

  /// No description provided for @addPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Set a password for your account'**
  String get addPasswordDescription;

  /// No description provided for @oldPassword.
  ///
  /// In en, this message translates to:
  /// **'Old Password'**
  String get oldPassword;

  /// No description provided for @oldPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your old password'**
  String get oldPasswordRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get phoneInvalid;

  /// No description provided for @deleteAddress.
  ///
  /// In en, this message translates to:
  /// **'Delete Address'**
  String get deleteAddress;

  /// No description provided for @deleteAddressConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this address?'**
  String get deleteAddressConfirmation;

  /// No description provided for @addFirstAddress.
  ///
  /// In en, this message translates to:
  /// **'Add your first address'**
  String get addFirstAddress;

  /// No description provided for @deliveryAddresses.
  ///
  /// In en, this message translates to:
  /// **'Delivery Addresses'**
  String get deliveryAddresses;

  /// No description provided for @profilePictureUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile picture updated successfully'**
  String get profilePictureUpdated;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @managePassword.
  ///
  /// In en, this message translates to:
  /// **'Add or update your password'**
  String get managePassword;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @removePhotoConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove your profile picture?'**
  String get removePhotoConfirmation;

  /// No description provided for @addressDeleted.
  ///
  /// In en, this message translates to:
  /// **'Address deleted successfully'**
  String get addressDeleted;

  /// No description provided for @defaultAddressSet.
  ///
  /// In en, this message translates to:
  /// **'Default address updated'**
  String get defaultAddressSet;

  /// No description provided for @updateAddress.
  ///
  /// In en, this message translates to:
  /// **'Update Address'**
  String get updateAddress;

  /// No description provided for @addressUpdated.
  ///
  /// In en, this message translates to:
  /// **'Address updated successfully'**
  String get addressUpdated;

  /// No description provided for @pleaseEnterCity.
  ///
  /// In en, this message translates to:
  /// **'Please enter city'**
  String get pleaseEnterCity;

  /// No description provided for @pleaseEnterState.
  ///
  /// In en, this message translates to:
  /// **'Please enter state'**
  String get pleaseEnterState;

  /// No description provided for @pleaseEnterCountry.
  ///
  /// In en, this message translates to:
  /// **'Please enter country'**
  String get pleaseEnterCountry;

  /// No description provided for @shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shopping;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @selectTheme.
  ///
  /// In en, this message translates to:
  /// **'Select Theme'**
  String get selectTheme;

  /// No description provided for @allTransactions.
  ///
  /// In en, this message translates to:
  /// **'All Transactions'**
  String get allTransactions;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show All'**
  String get showAll;

  /// No description provided for @totalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total Spent'**
  String get totalSpent;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Style, Your Drip'**
  String get appTagline;

  /// No description provided for @versionInformation.
  ///
  /// In en, this message translates to:
  /// **'Version Information'**
  String get versionInformation;

  /// No description provided for @buildNumber.
  ///
  /// In en, this message translates to:
  /// **'Build Number'**
  String get buildNumber;

  /// No description provided for @packageName.
  ///
  /// In en, this message translates to:
  /// **'Package Name'**
  String get packageName;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Dripmandu'**
  String get aboutApp;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'Dripmandu is your ultimate fashion destination — discover trendy outfits, footwear, and accessories that match your vibe. Shop the latest drops, enjoy exclusive deals, and express your unique style effortlessly.'**
  String get appDescription;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legal;

  /// No description provided for @downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloads;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get downloading;

  /// No description provided for @noActiveDownloads.
  ///
  /// In en, this message translates to:
  /// **'No active downloads'**
  String get noActiveDownloads;

  /// No description provided for @noCompletedDownloads.
  ///
  /// In en, this message translates to:
  /// **'No completed downloads'**
  String get noCompletedDownloads;

  /// No description provided for @noFailedDownloads.
  ///
  /// In en, this message translates to:
  /// **'No failed downloads'**
  String get noFailedDownloads;

  /// No description provided for @downloadVideo.
  ///
  /// In en, this message translates to:
  /// **'Download Video'**
  String get downloadVideo;

  /// No description provided for @deleteDownload.
  ///
  /// In en, this message translates to:
  /// **'Delete Download'**
  String get deleteDownload;

  /// No description provided for @cancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Cancel Download'**
  String get cancelDownload;

  /// No description provided for @pauseDownload.
  ///
  /// In en, this message translates to:
  /// **'Pause Download'**
  String get pauseDownload;

  /// No description provided for @resumeDownload.
  ///
  /// In en, this message translates to:
  /// **'Resume Download'**
  String get resumeDownload;

  /// No description provided for @retryDownload.
  ///
  /// In en, this message translates to:
  /// **'Retry Download'**
  String get retryDownload;

  /// No description provided for @shareVideo.
  ///
  /// In en, this message translates to:
  /// **'Share Video'**
  String get shareVideo;

  /// No description provided for @totalStorageUsed.
  ///
  /// In en, this message translates to:
  /// **'Total Storage Used'**
  String get totalStorageUsed;

  /// No description provided for @clearAllDownloads.
  ///
  /// In en, this message translates to:
  /// **'Clear All Downloads'**
  String get clearAllDownloads;

  /// No description provided for @areYouSureDeleteDownload.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this downloaded video?'**
  String get areYouSureDeleteDownload;

  /// No description provided for @areYouSureCancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this download?'**
  String get areYouSureCancelDownload;

  /// No description provided for @areYouSureClearAllDownloads.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all downloaded videos? This action cannot be undone.'**
  String get areYouSureClearAllDownloads;

  /// No description provided for @downloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Download started'**
  String get downloadStarted;

  /// No description provided for @downloadCompleted.
  ///
  /// In en, this message translates to:
  /// **'Download completed'**
  String get downloadCompleted;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadFailed;

  /// No description provided for @downloadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Download cancelled'**
  String get downloadCancelled;

  /// No description provided for @noShortsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No shorts available'**
  String get noShortsAvailable;

  /// No description provided for @loadingShorts.
  ///
  /// In en, this message translates to:
  /// **'Loading shorts...'**
  String get loadingShorts;

  /// No description provided for @like.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// No description provided for @liked.
  ///
  /// In en, this message translates to:
  /// **'Liked'**
  String get liked;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @features.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get features;

  /// No description provided for @freeShipping.
  ///
  /// In en, this message translates to:
  /// **'Free Shipping'**
  String get freeShipping;

  /// No description provided for @freeShippingDesc.
  ///
  /// In en, this message translates to:
  /// **'On orders over Rs 1000'**
  String get freeShippingDesc;

  /// No description provided for @easyReturns.
  ///
  /// In en, this message translates to:
  /// **'Easy Returns'**
  String get easyReturns;

  /// No description provided for @easyReturnsDesc.
  ///
  /// In en, this message translates to:
  /// **'7 days return policy'**
  String get easyReturnsDesc;

  /// No description provided for @securePayment.
  ///
  /// In en, this message translates to:
  /// **'Secure Payment'**
  String get securePayment;

  /// No description provided for @securePaymentDesc.
  ///
  /// In en, this message translates to:
  /// **'100% secure transactions'**
  String get securePaymentDesc;

  /// No description provided for @customerSupport.
  ///
  /// In en, this message translates to:
  /// **'24/7 Support'**
  String get customerSupport;

  /// No description provided for @customerSupportDesc.
  ///
  /// In en, this message translates to:
  /// **'Dedicated support team'**
  String get customerSupportDesc;

  /// No description provided for @ratingsAndReviews.
  ///
  /// In en, this message translates to:
  /// **'Ratings & Reviews'**
  String get ratingsAndReviews;

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'Write Review'**
  String get writeReview;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit Review'**
  String get submitReview;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviews;

  /// No description provided for @beFirstToReview.
  ///
  /// In en, this message translates to:
  /// **'Be the first to review this product'**
  String get beFirstToReview;

  /// No description provided for @customerReviews.
  ///
  /// In en, this message translates to:
  /// **'Customer Reviews'**
  String get customerReviews;

  /// No description provided for @viewAllReviews.
  ///
  /// In en, this message translates to:
  /// **'View All Reviews'**
  String get viewAllReviews;

  /// No description provided for @onlyPurchasedCanReview.
  ///
  /// In en, this message translates to:
  /// **'Only customers who purchased this product can write a review'**
  String get onlyPurchasedCanReview;

  /// No description provided for @pickLocation.
  ///
  /// In en, this message translates to:
  /// **'Pick Location'**
  String get pickLocation;

  /// No description provided for @selectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Selected Location'**
  String get selectedLocation;

  /// No description provided for @loadingAddress.
  ///
  /// In en, this message translates to:
  /// **'Loading address...'**
  String get loadingAddress;

  /// No description provided for @tapMapToSelectLocation.
  ///
  /// In en, this message translates to:
  /// **'Tap on map to select location'**
  String get tapMapToSelectLocation;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Location'**
  String get confirmLocation;

  /// No description provided for @searchLocation.
  ///
  /// In en, this message translates to:
  /// **'Search location...'**
  String get searchLocation;

  /// No description provided for @pickLocationOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick Location on Map'**
  String get pickLocationOnMap;

  /// No description provided for @orEnterManually.
  ///
  /// In en, this message translates to:
  /// **'or enter address manually below'**
  String get orEnterManually;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use Current Location'**
  String get currentLocation;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied'**
  String get locationPermissionDenied;

  /// No description provided for @pleaseEnableLocation.
  ///
  /// In en, this message translates to:
  /// **'Please enable location services to use this feature'**
  String get pleaseEnableLocation;

  /// No description provided for @updateLocationOnMap.
  ///
  /// In en, this message translates to:
  /// **'Update Location on Map'**
  String get updateLocationOnMap;

  /// No description provided for @showingFilteredProducts.
  ///
  /// In en, this message translates to:
  /// **'Showing filtered products'**
  String get showingFilteredProducts;

  /// No description provided for @filterLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterLabel;

  /// No description provided for @noFilterResults.
  ///
  /// In en, this message translates to:
  /// **'No Products Found'**
  String get noFilterResults;

  /// No description provided for @noProductsMatch.
  ///
  /// In en, this message translates to:
  /// **'No products match'**
  String get noProductsMatch;

  /// No description provided for @clearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear Filter'**
  String get clearFilter;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'ne': return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
