import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ro.dart';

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
    Locale('ro'),
  ];

  /// No description provided for @app_name.
  ///
  /// In en, this message translates to:
  /// **'ServiceFinder'**
  String get app_name;

  /// No description provided for @app_version.
  ///
  /// In en, this message translates to:
  /// **'ServiceFinder v{version}'**
  String app_version(String version);

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get common_keep;

  /// No description provided for @common_save_changes.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get common_save_changes;

  /// No description provided for @common_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get common_done;

  /// No description provided for @common_apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get common_apply;

  /// No description provided for @common_reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get common_reset;

  /// No description provided for @common_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get common_continue;

  /// No description provided for @common_submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get common_submit;

  /// No description provided for @common_see_all.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get common_see_all;

  /// No description provided for @common_not_selected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get common_not_selected;

  /// No description provided for @common_not_set.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get common_not_set;

  /// No description provided for @common_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get common_loading;

  /// No description provided for @nav_home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get nav_home;

  /// No description provided for @nav_map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get nav_map;

  /// No description provided for @nav_messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get nav_messages;

  /// No description provided for @nav_bookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get nav_bookings;

  /// No description provided for @nav_profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get nav_profile;

  /// No description provided for @auth_welcome_back.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get auth_welcome_back;

  /// No description provided for @auth_create_account.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get auth_create_account;

  /// No description provided for @auth_sign_in.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get auth_sign_in;

  /// No description provided for @auth_sign_up.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get auth_sign_up;

  /// No description provided for @auth_email_hint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get auth_email_hint;

  /// No description provided for @auth_password_hint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get auth_password_hint;

  /// No description provided for @auth_confirm_password_hint.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get auth_confirm_password_hint;

  /// No description provided for @auth_forgot_password.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get auth_forgot_password;

  /// No description provided for @auth_or_continue_with.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get auth_or_continue_with;

  /// No description provided for @auth_already_have_account.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get auth_already_have_account;

  /// No description provided for @auth_no_account.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get auth_no_account;

  /// No description provided for @auth_sign_in_toggle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get auth_sign_in_toggle;

  /// No description provided for @auth_social_google.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get auth_social_google;

  /// No description provided for @auth_social_apple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get auth_social_apple;

  /// No description provided for @auth_confirm_password_required.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get auth_confirm_password_required;

  /// No description provided for @auth_passwords_do_not_match.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get auth_passwords_do_not_match;

  /// No description provided for @auth_forgot_title.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get auth_forgot_title;

  /// No description provided for @auth_forgot_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a reset link.'**
  String get auth_forgot_subtitle;

  /// No description provided for @auth_send_reset_link.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get auth_send_reset_link;

  /// No description provided for @auth_reset_email_sent.
  ///
  /// In en, this message translates to:
  /// **'If that email exists, we\'ve sent you a reset link.'**
  String get auth_reset_email_sent;

  /// No description provided for @auth_set_new_password.
  ///
  /// In en, this message translates to:
  /// **'Set New Password'**
  String get auth_set_new_password;

  /// No description provided for @auth_set_new_password_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a strong password for your account.'**
  String get auth_set_new_password_subtitle;

  /// No description provided for @auth_new_password_hint.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get auth_new_password_hint;

  /// No description provided for @auth_confirm_new_password_hint.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get auth_confirm_new_password_hint;

  /// No description provided for @auth_password_required.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get auth_password_required;

  /// No description provided for @auth_password_min_length.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get auth_password_min_length;

  /// No description provided for @auth_reset_button.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get auth_reset_button;

  /// No description provided for @auth_password_reset_success.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully. Please sign in.'**
  String get auth_password_reset_success;

  /// No description provided for @profile_load_error.
  ///
  /// In en, this message translates to:
  /// **'Could not load profile'**
  String get profile_load_error;

  /// No description provided for @profile_updated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profile_updated;

  /// No description provided for @profile_settings_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profile_settings_title;

  /// No description provided for @profile_settings_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profile_settings_language;

  /// No description provided for @profile_settings_language_english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profile_settings_language_english;

  /// No description provided for @profile_settings_language_romanian.
  ///
  /// In en, this message translates to:
  /// **'Română'**
  String get profile_settings_language_romanian;

  /// No description provided for @profile_settings_language_system.
  ///
  /// In en, this message translates to:
  /// **'Use system language'**
  String get profile_settings_language_system;

  /// No description provided for @profile_settings_edit_profile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profile_settings_edit_profile;

  /// No description provided for @profile_settings_notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profile_settings_notifications;

  /// No description provided for @profile_settings_payment_methods.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get profile_settings_payment_methods;

  /// No description provided for @profile_settings_help_support.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get profile_settings_help_support;

  /// No description provided for @profile_provider_dashboard.
  ///
  /// In en, this message translates to:
  /// **'Provider Dashboard'**
  String get profile_provider_dashboard;

  /// No description provided for @profile_provider_rating_summary.
  ///
  /// In en, this message translates to:
  /// **'{rating} rating  •  {count, plural, =1{1 review} other{{count} reviews}}'**
  String profile_provider_rating_summary(String rating, int count);

  /// No description provided for @profile_provider_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit Provider Profile'**
  String get profile_provider_edit;

  /// No description provided for @profile_provider_manage_services.
  ///
  /// In en, this message translates to:
  /// **'Manage Services'**
  String get profile_provider_manage_services;

  /// No description provided for @profile_provider_manage_availability.
  ///
  /// In en, this message translates to:
  /// **'Manage Availability'**
  String get profile_provider_manage_availability;

  /// No description provided for @profile_provider_manage_bookings.
  ///
  /// In en, this message translates to:
  /// **'Manage Bookings'**
  String get profile_provider_manage_bookings;

  /// No description provided for @profile_become_provider_title.
  ///
  /// In en, this message translates to:
  /// **'Become a Service Provider'**
  String get profile_become_provider_title;

  /// No description provided for @profile_become_provider_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Offer your services and earn money'**
  String get profile_become_provider_subtitle;

  /// No description provided for @profile_quick_actions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get profile_quick_actions;

  /// No description provided for @profile_my_bookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get profile_my_bookings;

  /// No description provided for @profile_view_all_bookings.
  ///
  /// In en, this message translates to:
  /// **'View all bookings'**
  String get profile_view_all_bookings;

  /// No description provided for @profile_favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get profile_favorites;

  /// No description provided for @profile_saved_providers.
  ///
  /// In en, this message translates to:
  /// **'Saved providers'**
  String get profile_saved_providers;

  /// No description provided for @profile_log_out.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profile_log_out;

  /// No description provided for @profile_stat_bookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get profile_stat_bookings;

  /// No description provided for @profile_stat_favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get profile_stat_favorites;

  /// No description provided for @profile_stat_reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get profile_stat_reviews;

  /// No description provided for @edit_profile_title.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get edit_profile_title;

  /// No description provided for @edit_profile_full_name_hint.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get edit_profile_full_name_hint;

  /// No description provided for @edit_profile_phone_hint.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get edit_profile_phone_hint;

  /// No description provided for @edit_profile_address_hint.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get edit_profile_address_hint;

  /// No description provided for @edit_profile_name_field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get edit_profile_name_field;

  /// No description provided for @validator_required.
  ///
  /// In en, this message translates to:
  /// **'{field} is required'**
  String validator_required(String field);

  /// No description provided for @validator_required_default.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validator_required_default;

  /// No description provided for @validator_email_required.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get validator_email_required;

  /// No description provided for @validator_email_invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get validator_email_invalid;

  /// No description provided for @validator_password_required.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get validator_password_required;

  /// No description provided for @validator_password_min_length.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get validator_password_min_length;

  /// No description provided for @validator_phone_required.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get validator_phone_required;

  /// No description provided for @validator_phone_invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get validator_phone_invalid;

  /// No description provided for @failure_network.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get failure_network;

  /// No description provided for @failure_unexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get failure_unexpected;

  /// No description provided for @failure_not_found.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get failure_not_found;

  /// No description provided for @failure_server_generic.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get failure_server_generic;

  /// No description provided for @failure_server_400.
  ///
  /// In en, this message translates to:
  /// **'Invalid request. Please check your input.'**
  String get failure_server_400;

  /// No description provided for @failure_server_401.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please log in again.'**
  String get failure_server_401;

  /// No description provided for @failure_server_403.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get failure_server_403;

  /// No description provided for @failure_server_404.
  ///
  /// In en, this message translates to:
  /// **'The requested resource was not found.'**
  String get failure_server_404;

  /// No description provided for @failure_server_409.
  ///
  /// In en, this message translates to:
  /// **'This action conflicts with the current state.'**
  String get failure_server_409;

  /// No description provided for @failure_server_422.
  ///
  /// In en, this message translates to:
  /// **'The provided data is invalid.'**
  String get failure_server_422;

  /// No description provided for @failure_server_429.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get failure_server_429;

  /// No description provided for @failure_server_500.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get failure_server_500;

  /// No description provided for @failure_server_unknown.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get failure_server_unknown;

  /// No description provided for @failure_request_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Request was cancelled.'**
  String get failure_request_cancelled;

  /// No description provided for @failure_secure_connection.
  ///
  /// In en, this message translates to:
  /// **'Secure connection failed.'**
  String get failure_secure_connection;

  /// No description provided for @booking_status_pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get booking_status_pending;

  /// No description provided for @booking_status_upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get booking_status_upcoming;

  /// No description provided for @booking_status_in_progress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get booking_status_in_progress;

  /// No description provided for @booking_status_completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get booking_status_completed;

  /// No description provided for @booking_status_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get booking_status_cancelled;

  /// No description provided for @booking_my_bookings_title.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get booking_my_bookings_title;

  /// No description provided for @booking_tab_upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get booking_tab_upcoming;

  /// No description provided for @booking_tab_past.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get booking_tab_past;

  /// No description provided for @booking_tab_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get booking_tab_cancelled;

  /// No description provided for @booking_provider_tab_upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get booking_provider_tab_upcoming;

  /// No description provided for @booking_provider_tab_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get booking_provider_tab_active;

  /// No description provided for @booking_provider_tab_history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get booking_provider_tab_history;

  /// No description provided for @booking_manage_title.
  ///
  /// In en, this message translates to:
  /// **'Manage Bookings'**
  String get booking_manage_title;

  /// No description provided for @booking_load_error.
  ///
  /// In en, this message translates to:
  /// **'Could not load bookings'**
  String get booking_load_error;

  /// No description provided for @booking_empty_upcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming bookings'**
  String get booking_empty_upcoming;

  /// No description provided for @booking_empty_past.
  ///
  /// In en, this message translates to:
  /// **'No past bookings'**
  String get booking_empty_past;

  /// No description provided for @booking_empty_cancelled.
  ///
  /// In en, this message translates to:
  /// **'No cancelled bookings'**
  String get booking_empty_cancelled;

  /// No description provided for @booking_empty_upcoming_desc.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any upcoming bookings yet.'**
  String get booking_empty_upcoming_desc;

  /// No description provided for @booking_empty_past_desc.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t completed any bookings yet.'**
  String get booking_empty_past_desc;

  /// No description provided for @booking_empty_cancelled_desc.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any cancelled bookings.'**
  String get booking_empty_cancelled_desc;

  /// No description provided for @booking_browse_services.
  ///
  /// In en, this message translates to:
  /// **'Browse Services'**
  String get booking_browse_services;

  /// No description provided for @booking_provider_empty_upcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming bookings'**
  String get booking_provider_empty_upcoming;

  /// No description provided for @booking_provider_empty_upcoming_desc.
  ///
  /// In en, this message translates to:
  /// **'New requests will appear here for you to confirm.'**
  String get booking_provider_empty_upcoming_desc;

  /// No description provided for @booking_provider_empty_active.
  ///
  /// In en, this message translates to:
  /// **'No active jobs'**
  String get booking_provider_empty_active;

  /// No description provided for @booking_provider_empty_active_desc.
  ///
  /// In en, this message translates to:
  /// **'Start a confirmed booking to see it here.'**
  String get booking_provider_empty_active_desc;

  /// No description provided for @booking_provider_empty_history.
  ///
  /// In en, this message translates to:
  /// **'No booking history'**
  String get booking_provider_empty_history;

  /// No description provided for @booking_provider_empty_history_desc.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t completed or cancelled any bookings yet.'**
  String get booking_provider_empty_history_desc;

  /// No description provided for @booking_cancelled_toast.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get booking_cancelled_toast;

  /// No description provided for @booking_confirmed_toast.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed!'**
  String get booking_confirmed_toast;

  /// No description provided for @booking_action_total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get booking_action_total;

  /// No description provided for @booking_action_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get booking_action_cancel;

  /// No description provided for @booking_action_view_details.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get booking_action_view_details;

  /// No description provided for @booking_action_rebook.
  ///
  /// In en, this message translates to:
  /// **'Rebook'**
  String get booking_action_rebook;

  /// No description provided for @booking_action_confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get booking_action_confirm;

  /// No description provided for @booking_action_start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get booking_action_start;

  /// No description provided for @booking_action_complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get booking_action_complete;

  /// No description provided for @booking_cancel_dialog_title.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking?'**
  String get booking_cancel_dialog_title;

  /// No description provided for @booking_cancel_dialog_customer_msg.
  ///
  /// In en, this message translates to:
  /// **'This will notify the provider that you have cancelled. This cannot be undone.'**
  String get booking_cancel_dialog_customer_msg;

  /// No description provided for @booking_cancel_dialog_provider_msg.
  ///
  /// In en, this message translates to:
  /// **'This will notify the customer that the booking has been cancelled.'**
  String get booking_cancel_dialog_provider_msg;

  /// No description provided for @booking_cancel_dialog_cancel_action.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get booking_cancel_dialog_cancel_action;

  /// No description provided for @booking_form_book_service.
  ///
  /// In en, this message translates to:
  /// **'Book Service'**
  String get booking_form_book_service;

  /// No description provided for @booking_form_provider_fallback.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get booking_form_provider_fallback;

  /// No description provided for @booking_form_step_label.
  ///
  /// In en, this message translates to:
  /// **'Step {current}: {label}'**
  String booking_form_step_label(int current, String label);

  /// No description provided for @booking_form_step_datetime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get booking_form_step_datetime;

  /// No description provided for @booking_form_step_details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get booking_form_step_details;

  /// No description provided for @booking_form_step_confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get booking_form_step_confirm;

  /// No description provided for @booking_form_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get booking_form_continue;

  /// No description provided for @booking_form_confirm_booking.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get booking_form_confirm_booking;

  /// No description provided for @booking_form_select_date.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get booking_form_select_date;

  /// No description provided for @booking_form_select_time.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get booking_form_select_time;

  /// No description provided for @booking_form_no_availability.
  ///
  /// In en, this message translates to:
  /// **'No availability for this day'**
  String get booking_form_no_availability;

  /// No description provided for @booking_form_select_time_slot.
  ///
  /// In en, this message translates to:
  /// **'Please select a time slot'**
  String get booking_form_select_time_slot;

  /// No description provided for @booking_form_select_service_error.
  ///
  /// In en, this message translates to:
  /// **'Please select a service'**
  String get booking_form_select_service_error;

  /// No description provided for @booking_form_location_error.
  ///
  /// In en, this message translates to:
  /// **'Pick a location on the map or enter an address so the provider can find you.'**
  String get booking_form_location_error;

  /// No description provided for @booking_form_select_service.
  ///
  /// In en, this message translates to:
  /// **'Select Service'**
  String get booking_form_select_service;

  /// No description provided for @booking_form_no_services.
  ///
  /// In en, this message translates to:
  /// **'No services available'**
  String get booking_form_no_services;

  /// No description provided for @booking_form_location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get booking_form_location;

  /// No description provided for @booking_form_location_hint.
  ///
  /// In en, this message translates to:
  /// **'Pin it on the map or type the address so the provider can navigate to you.'**
  String get booking_form_location_hint;

  /// No description provided for @booking_form_address_hint.
  ///
  /// In en, this message translates to:
  /// **'Street, number, city (optional if pinned)'**
  String get booking_form_address_hint;

  /// No description provided for @booking_form_notes_label.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get booking_form_notes_label;

  /// No description provided for @booking_form_notes_hint.
  ///
  /// In en, this message translates to:
  /// **'Any special instructions...'**
  String get booking_form_notes_hint;

  /// No description provided for @booking_form_summary.
  ///
  /// In en, this message translates to:
  /// **'Booking Summary'**
  String get booking_form_summary;

  /// No description provided for @booking_form_summary_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get booking_form_summary_date;

  /// No description provided for @booking_form_summary_time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get booking_form_summary_time;

  /// No description provided for @booking_form_summary_service.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get booking_form_summary_service;

  /// No description provided for @booking_form_summary_address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get booking_form_summary_address;

  /// No description provided for @booking_form_summary_pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get booking_form_summary_pinned;

  /// No description provided for @booking_form_summary_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get booking_form_summary_notes;

  /// No description provided for @booking_form_estimated_price.
  ///
  /// In en, this message translates to:
  /// **'Estimated Price'**
  String get booking_form_estimated_price;

  /// No description provided for @booking_form_slot_booked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get booking_form_slot_booked;

  /// No description provided for @booking_details_title.
  ///
  /// In en, this message translates to:
  /// **'Booking details'**
  String get booking_details_title;

  /// No description provided for @booking_details_schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get booking_details_schedule;

  /// No description provided for @booking_details_service.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get booking_details_service;

  /// No description provided for @booking_details_address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get booking_details_address;

  /// No description provided for @booking_details_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get booking_details_notes;

  /// No description provided for @booking_details_contact.
  ///
  /// In en, this message translates to:
  /// **'Contact provider'**
  String get booking_details_contact;

  /// No description provided for @booking_details_status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get booking_details_status;

  /// No description provided for @booking_details_open_in_maps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get booking_details_open_in_maps;

  /// No description provided for @booking_details_message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get booking_details_message;

  /// No description provided for @booking_details_open_chat_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not open chat: {error}'**
  String booking_details_open_chat_failed(String error);

  /// No description provided for @booking_details_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get booking_details_cancel;

  /// No description provided for @booking_details_rebook.
  ///
  /// In en, this message translates to:
  /// **'Rebook'**
  String get booking_details_rebook;

  /// No description provided for @booking_details_total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get booking_details_total;

  /// No description provided for @booking_details_destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get booking_details_destination;

  /// No description provided for @booking_details_live_tracking.
  ///
  /// In en, this message translates to:
  /// **'Live tracking'**
  String get booking_details_live_tracking;

  /// No description provided for @booking_details_waiting_provider.
  ///
  /// In en, this message translates to:
  /// **'Waiting for provider…'**
  String get booking_details_waiting_provider;

  /// No description provided for @booking_details_waiting_first_update.
  ///
  /// In en, this message translates to:
  /// **'Waiting for first location update…'**
  String get booking_details_waiting_first_update;

  /// No description provided for @booking_details_tracking_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Tracking unavailable'**
  String get booking_details_tracking_unavailable;

  /// No description provided for @booking_details_no_address_for_route.
  ///
  /// In en, this message translates to:
  /// **'No address on this booking — route unavailable.'**
  String get booking_details_no_address_for_route;

  /// No description provided for @booking_details_arriving_in.
  ///
  /// In en, this message translates to:
  /// **'Arriving in {eta}'**
  String booking_details_arriving_in(String eta);

  /// No description provided for @booking_details_just_now.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get booking_details_just_now;

  /// No description provided for @booking_details_seconds_ago.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s ago'**
  String booking_details_seconds_ago(int seconds);

  /// No description provided for @booking_details_minutes_ago.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String booking_details_minutes_ago(int minutes);

  /// No description provided for @booking_details_hours_ago.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String booking_details_hours_ago(int hours);

  /// No description provided for @booking_details_eta_seconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String booking_details_eta_seconds(int seconds);

  /// No description provided for @booking_details_eta_minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String booking_details_eta_minutes(int minutes);

  /// No description provided for @booking_details_eta_hours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String booking_details_eta_hours(int hours);

  /// No description provided for @booking_details_eta_hours_minutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String booking_details_eta_hours_minutes(int hours, int minutes);

  /// No description provided for @booking_details_distance_m.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String booking_details_distance_m(int meters);

  /// No description provided for @booking_details_distance_km.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String booking_details_distance_km(String distance);

  /// No description provided for @booking_details_timeline_created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get booking_details_timeline_created;

  /// No description provided for @booking_details_timeline_confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get booking_details_timeline_confirmed;

  /// No description provided for @booking_details_timeline_in_progress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get booking_details_timeline_in_progress;

  /// No description provided for @booking_details_timeline_completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get booking_details_timeline_completed;

  /// No description provided for @booking_details_timeline_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get booking_details_timeline_cancelled;

  /// No description provided for @booking_details_countdown_days.
  ///
  /// In en, this message translates to:
  /// **'in {days}d {hours}h'**
  String booking_details_countdown_days(int days, int hours);

  /// No description provided for @booking_details_countdown_hours.
  ///
  /// In en, this message translates to:
  /// **'in {hours}h {minutes}m'**
  String booking_details_countdown_hours(int hours, int minutes);

  /// No description provided for @booking_details_countdown_minutes.
  ///
  /// In en, this message translates to:
  /// **'in {minutes}m'**
  String booking_details_countdown_minutes(int minutes);

  /// No description provided for @weekday_monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekday_monday;

  /// No description provided for @weekday_tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekday_tuesday;

  /// No description provided for @weekday_wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekday_wednesday;

  /// No description provided for @weekday_thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekday_thursday;

  /// No description provided for @weekday_friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekday_friday;

  /// No description provided for @weekday_saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekday_saturday;

  /// No description provided for @weekday_sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekday_sunday;

  /// No description provided for @month_january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get month_january;

  /// No description provided for @month_february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get month_february;

  /// No description provided for @month_march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get month_march;

  /// No description provided for @month_april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get month_april;

  /// No description provided for @month_may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get month_may;

  /// No description provided for @month_june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get month_june;

  /// No description provided for @month_july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get month_july;

  /// No description provided for @month_august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get month_august;

  /// No description provided for @month_september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get month_september;

  /// No description provided for @month_october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get month_october;

  /// No description provided for @month_november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get month_november;

  /// No description provided for @month_december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get month_december;

  /// No description provided for @month_short_jan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get month_short_jan;

  /// No description provided for @month_short_feb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get month_short_feb;

  /// No description provided for @month_short_mar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get month_short_mar;

  /// No description provided for @month_short_apr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get month_short_apr;

  /// No description provided for @month_short_may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get month_short_may;

  /// No description provided for @month_short_jun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get month_short_jun;

  /// No description provided for @month_short_jul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get month_short_jul;

  /// No description provided for @month_short_aug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get month_short_aug;

  /// No description provided for @month_short_sep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get month_short_sep;

  /// No description provided for @month_short_oct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get month_short_oct;

  /// No description provided for @month_short_nov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get month_short_nov;

  /// No description provided for @month_short_dec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get month_short_dec;

  /// No description provided for @location_picker_finding_address.
  ///
  /// In en, this message translates to:
  /// **'Finding address…'**
  String get location_picker_finding_address;

  /// No description provided for @location_picker_drag_hint.
  ///
  /// In en, this message translates to:
  /// **'Drag the map to pin a location'**
  String get location_picker_drag_hint;

  /// No description provided for @location_picker_service_location.
  ///
  /// In en, this message translates to:
  /// **'Service location'**
  String get location_picker_service_location;

  /// No description provided for @location_picker_use_location.
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get location_picker_use_location;

  /// No description provided for @location_picker_pinned_on_map.
  ///
  /// In en, this message translates to:
  /// **'Pinned on map'**
  String get location_picker_pinned_on_map;

  /// No description provided for @location_picker_pick_on_map.
  ///
  /// In en, this message translates to:
  /// **'Pick location on map'**
  String get location_picker_pick_on_map;

  /// No description provided for @location_picker_tap_to_open.
  ///
  /// In en, this message translates to:
  /// **'Tap to open the map picker'**
  String get location_picker_tap_to_open;

  /// No description provided for @location_picker_clear_pin.
  ///
  /// In en, this message translates to:
  /// **'Clear pin'**
  String get location_picker_clear_pin;

  /// No description provided for @provider_list_title.
  ///
  /// In en, this message translates to:
  /// **'Service Providers'**
  String get provider_list_title;

  /// No description provided for @provider_list_count.
  ///
  /// In en, this message translates to:
  /// **'{count} providers'**
  String provider_list_count(int count);

  /// No description provided for @provider_list_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search providers...'**
  String get provider_list_search_hint;

  /// No description provided for @provider_list_filter_nearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get provider_list_filter_nearest;

  /// No description provided for @provider_list_filter_top_rated.
  ///
  /// In en, this message translates to:
  /// **'Top Rated'**
  String get provider_list_filter_top_rated;

  /// No description provided for @provider_list_filter_price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get provider_list_filter_price;

  /// No description provided for @provider_list_filter_more.
  ///
  /// In en, this message translates to:
  /// **'More Filters'**
  String get provider_list_filter_more;

  /// No description provided for @provider_list_empty_title.
  ///
  /// In en, this message translates to:
  /// **'No providers found'**
  String get provider_list_empty_title;

  /// No description provided for @provider_list_empty_desc.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your filters.'**
  String get provider_list_empty_desc;

  /// No description provided for @provider_list_error_title.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get provider_list_error_title;

  /// No description provided for @provider_filter_title.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get provider_filter_title;

  /// No description provided for @provider_filter_max_distance.
  ///
  /// In en, this message translates to:
  /// **'Max distance: {value} km'**
  String provider_filter_max_distance(String value);

  /// No description provided for @provider_filter_max_distance_any.
  ///
  /// In en, this message translates to:
  /// **'Max distance: Any km'**
  String get provider_filter_max_distance_any;

  /// No description provided for @provider_filter_min_rating.
  ///
  /// In en, this message translates to:
  /// **'Min rating: {value}'**
  String provider_filter_min_rating(String value);

  /// No description provided for @provider_filter_min_rating_any.
  ///
  /// In en, this message translates to:
  /// **'Min rating: Any'**
  String get provider_filter_min_rating_any;

  /// No description provided for @provider_filter_available_only.
  ///
  /// In en, this message translates to:
  /// **'Available now only'**
  String get provider_filter_available_only;

  /// No description provided for @provider_detail_about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get provider_detail_about;

  /// No description provided for @provider_detail_services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get provider_detail_services;

  /// No description provided for @provider_detail_availability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get provider_detail_availability;

  /// No description provided for @provider_detail_reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get provider_detail_reviews;

  /// No description provided for @provider_detail_no_reviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Be the first to review!'**
  String get provider_detail_no_reviews;

  /// No description provided for @provider_detail_write_review.
  ///
  /// In en, this message translates to:
  /// **'Write a Review'**
  String get provider_detail_write_review;

  /// No description provided for @provider_detail_busy_banner.
  ///
  /// In en, this message translates to:
  /// **'Currently on a job. You can still book for a later time.'**
  String get provider_detail_busy_banner;

  /// No description provided for @provider_detail_starting_from.
  ///
  /// In en, this message translates to:
  /// **'Starting from'**
  String get provider_detail_starting_from;

  /// No description provided for @provider_detail_book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get provider_detail_book;

  /// No description provided for @provider_detail_trust_reviews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String provider_detail_trust_reviews(int count);

  /// No description provided for @provider_detail_trust_distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get provider_detail_trust_distance;

  /// No description provided for @provider_detail_trust_distance_value.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String provider_detail_trust_distance_value(String distance);

  /// No description provided for @provider_detail_trust_price_range.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get provider_detail_trust_price_range;

  /// No description provided for @provider_card_book_now.
  ///
  /// In en, this message translates to:
  /// **'Book Now'**
  String get provider_card_book_now;

  /// No description provided for @provider_card_distance_km.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String provider_card_distance_km(String distance);

  /// No description provided for @provider_availability_available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get provider_availability_available;

  /// No description provided for @provider_availability_busy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get provider_availability_busy;

  /// No description provided for @map_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get map_retry;

  /// No description provided for @map_location_denied.
  ///
  /// In en, this message translates to:
  /// **'Location access is permanently denied.'**
  String get map_location_denied;

  /// No description provided for @map_open_settings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get map_open_settings;

  /// No description provided for @map_could_not_open.
  ///
  /// In en, this message translates to:
  /// **'Could not open Maps.'**
  String get map_could_not_open;

  /// No description provided for @map_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search providers...'**
  String get map_search_hint;

  /// No description provided for @map_search_this_area.
  ///
  /// In en, this message translates to:
  /// **'Search this area'**
  String get map_search_this_area;

  /// No description provided for @map_chip_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get map_chip_all;

  /// No description provided for @map_providers_count.
  ///
  /// In en, this message translates to:
  /// **'{count} providers'**
  String map_providers_count(int count);

  /// No description provided for @map_no_results.
  ///
  /// In en, this message translates to:
  /// **'No providers match your filters.'**
  String get map_no_results;

  /// No description provided for @categories_locating.
  ///
  /// In en, this message translates to:
  /// **'Locating...'**
  String get categories_locating;

  /// No description provided for @categories_location_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable'**
  String get categories_location_unavailable;

  /// No description provided for @categories_your_location.
  ///
  /// In en, this message translates to:
  /// **'Your Location'**
  String get categories_your_location;

  /// No description provided for @categories_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search services...'**
  String get categories_search_hint;

  /// No description provided for @categories_browse_title.
  ///
  /// In en, this message translates to:
  /// **'Browse Services'**
  String get categories_browse_title;

  /// No description provided for @categories_nearby_title.
  ///
  /// In en, this message translates to:
  /// **'Available Nearby'**
  String get categories_nearby_title;

  /// No description provided for @categories_load_error.
  ///
  /// In en, this message translates to:
  /// **'Could not load services'**
  String get categories_load_error;

  /// No description provided for @categories_provider_load_error.
  ///
  /// In en, this message translates to:
  /// **'Could not load providers'**
  String get categories_provider_load_error;

  /// No description provided for @messages_title.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages_title;

  /// No description provided for @messages_empty.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get messages_empty;

  /// No description provided for @messages_active_now.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get messages_active_now;

  /// No description provided for @messages_offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get messages_offline;

  /// No description provided for @messages_no_messages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hi!'**
  String get messages_no_messages;

  /// No description provided for @messages_type_hint.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get messages_type_hint;

  /// No description provided for @review_rate_provider.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String review_rate_provider(String name);

  /// No description provided for @review_your_rating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get review_your_rating;

  /// No description provided for @review_select_rating.
  ///
  /// In en, this message translates to:
  /// **'Please select a rating'**
  String get review_select_rating;

  /// No description provided for @review_your_review.
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get review_your_review;

  /// No description provided for @review_share_hint.
  ///
  /// In en, this message translates to:
  /// **'Share your experience...'**
  String get review_share_hint;

  /// No description provided for @review_required.
  ///
  /// In en, this message translates to:
  /// **'Please write a review'**
  String get review_required;

  /// No description provided for @review_submit.
  ///
  /// In en, this message translates to:
  /// **'Submit Review'**
  String get review_submit;

  /// No description provided for @register_provider_title.
  ///
  /// In en, this message translates to:
  /// **'Become a Provider'**
  String get register_provider_title;

  /// No description provided for @register_provider_step_counter.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total}'**
  String register_provider_step_counter(int current, int total);

  /// No description provided for @register_provider_submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get register_provider_submit;

  /// No description provided for @register_provider_success.
  ///
  /// In en, this message translates to:
  /// **'You are now a service provider!'**
  String get register_provider_success;

  /// No description provided for @register_provider_basic_title.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get register_provider_basic_title;

  /// No description provided for @register_provider_basic_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself as a service provider.'**
  String get register_provider_basic_subtitle;

  /// No description provided for @register_provider_name_hint.
  ///
  /// In en, this message translates to:
  /// **'Provider Name'**
  String get register_provider_name_hint;

  /// No description provided for @register_provider_phone_hint.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get register_provider_phone_hint;

  /// No description provided for @register_provider_specialty_hint.
  ///
  /// In en, this message translates to:
  /// **'Specialty (e.g., Plumbing, Cleaning)'**
  String get register_provider_specialty_hint;

  /// No description provided for @register_provider_category_title.
  ///
  /// In en, this message translates to:
  /// **'Choose Category'**
  String get register_provider_category_title;

  /// No description provided for @register_provider_category_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the category that best describes your service.'**
  String get register_provider_category_subtitle;

  /// No description provided for @register_provider_location_title.
  ///
  /// In en, this message translates to:
  /// **'Your Location'**
  String get register_provider_location_title;

  /// No description provided for @register_provider_location_subtitle.
  ///
  /// In en, this message translates to:
  /// **'We use your location to show your services to nearby customers.'**
  String get register_provider_location_subtitle;

  /// No description provided for @register_provider_location_detecting.
  ///
  /// In en, this message translates to:
  /// **'Detecting...'**
  String get register_provider_location_detecting;

  /// No description provided for @register_provider_location_undetected.
  ///
  /// In en, this message translates to:
  /// **'Could not detect location'**
  String get register_provider_location_undetected;

  /// No description provided for @register_provider_location_detected.
  ///
  /// In en, this message translates to:
  /// **'Location Detected'**
  String get register_provider_location_detected;

  /// No description provided for @register_provider_location_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Location Unavailable'**
  String get register_provider_location_unavailable;

  /// No description provided for @register_provider_description_title.
  ///
  /// In en, this message translates to:
  /// **'About Your Service'**
  String get register_provider_description_title;

  /// No description provided for @register_provider_description_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Help customers understand what you offer.'**
  String get register_provider_description_subtitle;

  /// No description provided for @register_provider_description_hint.
  ///
  /// In en, this message translates to:
  /// **'Short description of your services'**
  String get register_provider_description_hint;

  /// No description provided for @register_provider_bio_hint.
  ///
  /// In en, this message translates to:
  /// **'Bio — tell customers about your experience'**
  String get register_provider_bio_hint;

  /// No description provided for @register_provider_review_title.
  ///
  /// In en, this message translates to:
  /// **'Review & Submit'**
  String get register_provider_review_title;

  /// No description provided for @register_provider_review_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Make sure everything looks good before submitting.'**
  String get register_provider_review_subtitle;

  /// No description provided for @register_provider_review_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get register_provider_review_name;

  /// No description provided for @register_provider_review_phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get register_provider_review_phone;

  /// No description provided for @register_provider_review_specialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get register_provider_review_specialty;

  /// No description provided for @register_provider_review_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get register_provider_review_category;

  /// No description provided for @register_provider_review_category_selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get register_provider_review_category_selected;

  /// No description provided for @register_provider_review_location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get register_provider_review_location;

  /// No description provided for @register_provider_review_description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get register_provider_review_description;

  /// No description provided for @register_provider_review_bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get register_provider_review_bio;

  /// No description provided for @manage_services_title.
  ///
  /// In en, this message translates to:
  /// **'Manage Services'**
  String get manage_services_title;

  /// No description provided for @manage_services_add.
  ///
  /// In en, this message translates to:
  /// **'Add Service'**
  String get manage_services_add;

  /// No description provided for @manage_services_edit_title.
  ///
  /// In en, this message translates to:
  /// **'Edit Service'**
  String get manage_services_edit_title;

  /// No description provided for @manage_services_add_title.
  ///
  /// In en, this message translates to:
  /// **'Add Service'**
  String get manage_services_add_title;

  /// No description provided for @manage_services_name_hint.
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get manage_services_name_hint;

  /// No description provided for @manage_services_price_hint.
  ///
  /// In en, this message translates to:
  /// **'Base price'**
  String get manage_services_price_hint;

  /// No description provided for @manage_services_name_required.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get manage_services_name_required;

  /// No description provided for @manage_services_price_required.
  ///
  /// In en, this message translates to:
  /// **'Price is required'**
  String get manage_services_price_required;

  /// No description provided for @manage_services_price_invalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid price'**
  String get manage_services_price_invalid;

  /// No description provided for @manage_services_updated.
  ///
  /// In en, this message translates to:
  /// **'Services updated'**
  String get manage_services_updated;

  /// No description provided for @manage_availability_title.
  ///
  /// In en, this message translates to:
  /// **'Manage Availability'**
  String get manage_availability_title;

  /// No description provided for @manage_availability_no_slots.
  ///
  /// In en, this message translates to:
  /// **'No slots'**
  String get manage_availability_no_slots;

  /// No description provided for @manage_availability_add_slot.
  ///
  /// In en, this message translates to:
  /// **'Add slot'**
  String get manage_availability_add_slot;

  /// No description provided for @manage_availability_start_time.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get manage_availability_start_time;

  /// No description provided for @manage_availability_end_time.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get manage_availability_end_time;

  /// No description provided for @manage_availability_end_after_start.
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time'**
  String get manage_availability_end_after_start;

  /// No description provided for @manage_availability_slot_overlap.
  ///
  /// In en, this message translates to:
  /// **'Slot overlaps an existing one for {day}'**
  String manage_availability_slot_overlap(String day);

  /// No description provided for @manage_availability_updated.
  ///
  /// In en, this message translates to:
  /// **'Availability updated'**
  String get manage_availability_updated;

  /// No description provided for @edit_provider_title.
  ///
  /// In en, this message translates to:
  /// **'Edit Provider Profile'**
  String get edit_provider_title;

  /// No description provided for @edit_provider_name_hint.
  ///
  /// In en, this message translates to:
  /// **'Provider Name'**
  String get edit_provider_name_hint;

  /// No description provided for @edit_provider_specialty_hint.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get edit_provider_specialty_hint;

  /// No description provided for @edit_provider_phone_hint.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get edit_provider_phone_hint;

  /// No description provided for @edit_provider_description_hint.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get edit_provider_description_hint;

  /// No description provided for @edit_provider_bio_hint.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get edit_provider_bio_hint;

  /// No description provided for @edit_provider_name_required.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get edit_provider_name_required;

  /// No description provided for @edit_provider_updated.
  ///
  /// In en, this message translates to:
  /// **'Provider profile updated'**
  String get edit_provider_updated;

  /// No description provided for @common_or_continue_with.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get common_or_continue_with;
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
      <String>['en', 'ro'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ro':
      return AppLocalizationsRo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
