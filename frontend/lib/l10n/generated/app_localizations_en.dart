// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_name => 'ServiceFinder';

  @override
  String app_version(String version) {
    return 'ServiceFinder v$version';
  }

  @override
  String get common_retry => 'Retry';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_keep => 'Keep';

  @override
  String get common_save_changes => 'Save Changes';

  @override
  String get common_done => 'Done';

  @override
  String get common_apply => 'Apply';

  @override
  String get common_reset => 'Reset';

  @override
  String get common_continue => 'Continue';

  @override
  String get common_submit => 'Submit';

  @override
  String get common_see_all => 'See All';

  @override
  String get common_not_selected => 'Not selected';

  @override
  String get common_not_set => 'Not set';

  @override
  String get common_loading => 'Loading...';

  @override
  String get nav_home => 'Home';

  @override
  String get nav_map => 'Map';

  @override
  String get nav_messages => 'Messages';

  @override
  String get nav_bookings => 'Bookings';

  @override
  String get nav_profile => 'Profile';

  @override
  String get auth_welcome_back => 'Welcome Back';

  @override
  String get auth_create_account => 'Create Account';

  @override
  String get auth_sign_in => 'Sign In';

  @override
  String get auth_sign_up => 'Sign up';

  @override
  String get auth_email_hint => 'Email';

  @override
  String get auth_password_hint => 'Password';

  @override
  String get auth_confirm_password_hint => 'Confirm Password';

  @override
  String get auth_forgot_password => 'Forgot password?';

  @override
  String get auth_or_continue_with => 'Or continue with';

  @override
  String get auth_already_have_account => 'Already have an account? ';

  @override
  String get auth_no_account => 'Don\'t have an account? ';

  @override
  String get auth_sign_in_toggle => 'Sign in';

  @override
  String get auth_social_google => 'Google';

  @override
  String get auth_social_apple => 'Apple';

  @override
  String get auth_confirm_password_required => 'Please confirm your password';

  @override
  String get auth_passwords_do_not_match => 'Passwords do not match';

  @override
  String get auth_forgot_title => 'Forgot Password?';

  @override
  String get auth_forgot_subtitle =>
      'Enter your email and we\'ll send you a reset link.';

  @override
  String get auth_send_reset_link => 'Send Reset Link';

  @override
  String get auth_reset_email_sent =>
      'If that email exists, we\'ve sent you a reset link.';

  @override
  String get auth_set_new_password => 'Set New Password';

  @override
  String get auth_set_new_password_subtitle =>
      'Choose a strong password for your account.';

  @override
  String get auth_new_password_hint => 'New Password';

  @override
  String get auth_confirm_new_password_hint => 'Confirm New Password';

  @override
  String get auth_password_required => 'Please enter a password';

  @override
  String get auth_password_min_length =>
      'Password must be at least 6 characters';

  @override
  String get auth_reset_button => 'Reset Password';

  @override
  String get auth_password_reset_success =>
      'Password reset successfully. Please sign in.';

  @override
  String get profile_load_error => 'Could not load profile';

  @override
  String get profile_updated => 'Profile updated';

  @override
  String get profile_settings_title => 'Settings';

  @override
  String get profile_settings_language => 'Language';

  @override
  String get profile_settings_language_english => 'English';

  @override
  String get profile_settings_language_romanian => 'Română';

  @override
  String get profile_settings_language_system => 'Use system language';

  @override
  String get profile_settings_edit_profile => 'Edit Profile';

  @override
  String get profile_settings_notifications => 'Notifications';

  @override
  String get profile_settings_payment_methods => 'Payment Methods';

  @override
  String get profile_settings_help_support => 'Help & Support';

  @override
  String get profile_provider_dashboard => 'Provider Dashboard';

  @override
  String profile_provider_rating_summary(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$rating rating  •  $_temp0';
  }

  @override
  String get profile_provider_edit => 'Edit Provider Profile';

  @override
  String get profile_provider_manage_services => 'Manage Services';

  @override
  String get profile_provider_manage_availability => 'Manage Availability';

  @override
  String get profile_provider_manage_bookings => 'Manage Bookings';

  @override
  String get profile_become_provider_title => 'Become a Service Provider';

  @override
  String get profile_become_provider_subtitle =>
      'Offer your services and earn money';

  @override
  String get profile_quick_actions => 'Quick Actions';

  @override
  String get profile_my_bookings => 'My Bookings';

  @override
  String get profile_view_all_bookings => 'View all bookings';

  @override
  String get profile_favorites => 'Favorites';

  @override
  String get profile_saved_providers => 'Saved providers';

  @override
  String get profile_log_out => 'Log Out';

  @override
  String get profile_stat_bookings => 'Bookings';

  @override
  String get profile_stat_favorites => 'Favorites';

  @override
  String get profile_stat_reviews => 'Reviews';

  @override
  String get edit_profile_title => 'Edit Profile';

  @override
  String get edit_profile_full_name_hint => 'Full Name';

  @override
  String get edit_profile_phone_hint => 'Phone Number';

  @override
  String get edit_profile_address_hint => 'Address';

  @override
  String get edit_profile_name_field => 'Name';

  @override
  String validator_required(String field) {
    return '$field is required';
  }

  @override
  String get validator_required_default => 'This field is required';

  @override
  String get validator_email_required => 'Email is required';

  @override
  String get validator_email_invalid => 'Enter a valid email address';

  @override
  String get validator_password_required => 'Password is required';

  @override
  String get validator_password_min_length =>
      'Password must be at least 8 characters';

  @override
  String get validator_phone_required => 'Phone number is required';

  @override
  String get validator_phone_invalid => 'Enter a valid phone number';

  @override
  String get failure_network => 'No internet connection';

  @override
  String get failure_unexpected =>
      'An unexpected error occurred. Please try again.';

  @override
  String get failure_not_found => 'Not found';

  @override
  String get failure_server_generic =>
      'Something went wrong. Please try again.';

  @override
  String get failure_server_400 => 'Invalid request. Please check your input.';

  @override
  String get failure_server_401 => 'Session expired. Please log in again.';

  @override
  String get failure_server_403 =>
      'You do not have permission to perform this action.';

  @override
  String get failure_server_404 => 'The requested resource was not found.';

  @override
  String get failure_server_409 =>
      'This action conflicts with the current state.';

  @override
  String get failure_server_422 => 'The provided data is invalid.';

  @override
  String get failure_server_429 => 'Too many requests. Please try again later.';

  @override
  String get failure_server_500 => 'Server error. Please try again later.';

  @override
  String get failure_server_unknown => 'An unexpected error occurred.';

  @override
  String get failure_request_cancelled => 'Request was cancelled.';

  @override
  String get failure_secure_connection => 'Secure connection failed.';

  @override
  String get booking_status_pending => 'Pending';

  @override
  String get booking_status_upcoming => 'Upcoming';

  @override
  String get booking_status_in_progress => 'In Progress';

  @override
  String get booking_status_completed => 'Completed';

  @override
  String get booking_status_cancelled => 'Cancelled';

  @override
  String get booking_my_bookings_title => 'My Bookings';

  @override
  String get booking_tab_upcoming => 'Upcoming';

  @override
  String get booking_tab_past => 'Past';

  @override
  String get booking_tab_cancelled => 'Cancelled';

  @override
  String get booking_provider_tab_upcoming => 'Upcoming';

  @override
  String get booking_provider_tab_active => 'Active';

  @override
  String get booking_provider_tab_history => 'History';

  @override
  String get booking_manage_title => 'Manage Bookings';

  @override
  String get booking_load_error => 'Could not load bookings';

  @override
  String get booking_empty_upcoming => 'No upcoming bookings';

  @override
  String get booking_empty_past => 'No past bookings';

  @override
  String get booking_empty_cancelled => 'No cancelled bookings';

  @override
  String get booking_empty_upcoming_desc =>
      'You don\'t have any upcoming bookings yet.';

  @override
  String get booking_empty_past_desc =>
      'You haven\'t completed any bookings yet.';

  @override
  String get booking_empty_cancelled_desc =>
      'You don\'t have any cancelled bookings.';

  @override
  String get booking_browse_services => 'Browse Services';

  @override
  String get booking_provider_empty_upcoming => 'No upcoming bookings';

  @override
  String get booking_provider_empty_upcoming_desc =>
      'New requests will appear here for you to confirm.';

  @override
  String get booking_provider_empty_active => 'No active jobs';

  @override
  String get booking_provider_empty_active_desc =>
      'Start a confirmed booking to see it here.';

  @override
  String get booking_provider_empty_history => 'No booking history';

  @override
  String get booking_provider_empty_history_desc =>
      'You haven\'t completed or cancelled any bookings yet.';

  @override
  String get booking_cancelled_toast => 'Booking cancelled';

  @override
  String get booking_confirmed_toast => 'Booking confirmed!';

  @override
  String get booking_action_total => 'Total';

  @override
  String get booking_action_cancel => 'Cancel';

  @override
  String get booking_action_view_details => 'View Details';

  @override
  String get booking_action_rebook => 'Rebook';

  @override
  String get booking_action_confirm => 'Confirm';

  @override
  String get booking_action_start => 'Start';

  @override
  String get booking_action_complete => 'Complete';

  @override
  String get booking_cancel_dialog_title => 'Cancel booking?';

  @override
  String get booking_cancel_dialog_customer_msg =>
      'This will notify the provider that you have cancelled. This cannot be undone.';

  @override
  String get booking_cancel_dialog_provider_msg =>
      'This will notify the customer that the booking has been cancelled.';

  @override
  String get booking_cancel_dialog_cancel_action => 'Cancel booking';

  @override
  String get booking_form_book_service => 'Book Service';

  @override
  String get booking_form_provider_fallback => 'Provider';

  @override
  String booking_form_step_label(int current, String label) {
    return 'Step $current: $label';
  }

  @override
  String get booking_form_step_datetime => 'Date & Time';

  @override
  String get booking_form_step_details => 'Details';

  @override
  String get booking_form_step_confirm => 'Confirm';

  @override
  String get booking_form_continue => 'Continue';

  @override
  String get booking_form_confirm_booking => 'Confirm Booking';

  @override
  String get booking_form_select_date => 'Select Date';

  @override
  String get booking_form_select_time => 'Select Time';

  @override
  String get booking_form_no_availability => 'No availability for this day';

  @override
  String get booking_form_select_time_slot => 'Please select a time slot';

  @override
  String get booking_form_select_service_error => 'Please select a service';

  @override
  String get booking_form_location_error =>
      'Pick a location on the map or enter an address so the provider can find you.';

  @override
  String get booking_form_select_service => 'Select Service';

  @override
  String get booking_form_no_services => 'No services available';

  @override
  String get booking_form_location => 'Location';

  @override
  String get booking_form_location_hint =>
      'Pin it on the map or type the address so the provider can navigate to you.';

  @override
  String get booking_form_address_hint =>
      'Street, number, city (optional if pinned)';

  @override
  String get booking_form_notes_label => 'Notes (optional)';

  @override
  String get booking_form_notes_hint => 'Any special instructions...';

  @override
  String get booking_form_summary => 'Booking Summary';

  @override
  String get booking_form_summary_date => 'Date';

  @override
  String get booking_form_summary_time => 'Time';

  @override
  String get booking_form_summary_service => 'Service';

  @override
  String get booking_form_summary_address => 'Address';

  @override
  String get booking_form_summary_pinned => 'Pinned';

  @override
  String get booking_form_summary_notes => 'Notes';

  @override
  String get booking_form_estimated_price => 'Estimated Price';

  @override
  String get booking_form_slot_booked => 'Booked';

  @override
  String get booking_details_title => 'Booking details';

  @override
  String get booking_details_schedule => 'Schedule';

  @override
  String get booking_details_service => 'Service';

  @override
  String get booking_details_address => 'Address';

  @override
  String get booking_details_notes => 'Notes';

  @override
  String get booking_details_contact => 'Contact provider';

  @override
  String get booking_details_status => 'Status';

  @override
  String get booking_details_open_in_maps => 'Open in Maps';

  @override
  String get booking_details_message => 'Message';

  @override
  String booking_details_open_chat_failed(String error) {
    return 'Could not open chat: $error';
  }

  @override
  String get booking_details_cancel => 'Cancel booking';

  @override
  String get booking_details_rebook => 'Rebook';

  @override
  String get booking_details_total => 'Total';

  @override
  String get booking_details_destination => 'Destination';

  @override
  String get booking_details_live_tracking => 'Live tracking';

  @override
  String get booking_details_waiting_provider => 'Waiting for provider…';

  @override
  String get booking_details_waiting_first_update =>
      'Waiting for first location update…';

  @override
  String get booking_details_tracking_unavailable => 'Tracking unavailable';

  @override
  String get booking_details_no_address_for_route =>
      'No address on this booking — route unavailable.';

  @override
  String booking_details_arriving_in(String eta) {
    return 'Arriving in $eta';
  }

  @override
  String get booking_details_just_now => 'Just now';

  @override
  String booking_details_seconds_ago(int seconds) {
    return '${seconds}s ago';
  }

  @override
  String booking_details_minutes_ago(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String booking_details_hours_ago(int hours) {
    return '${hours}h ago';
  }

  @override
  String booking_details_eta_seconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String booking_details_eta_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String booking_details_eta_hours(int hours) {
    return '${hours}h';
  }

  @override
  String booking_details_eta_hours_minutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String booking_details_distance_m(int meters) {
    return '$meters m';
  }

  @override
  String booking_details_distance_km(String distance) {
    return '$distance km';
  }

  @override
  String get booking_details_timeline_created => 'Created';

  @override
  String get booking_details_timeline_confirmed => 'Confirmed';

  @override
  String get booking_details_timeline_in_progress => 'In progress';

  @override
  String get booking_details_timeline_completed => 'Completed';

  @override
  String get booking_details_timeline_cancelled => 'Cancelled';

  @override
  String booking_details_countdown_days(int days, int hours) {
    return 'in ${days}d ${hours}h';
  }

  @override
  String booking_details_countdown_hours(int hours, int minutes) {
    return 'in ${hours}h ${minutes}m';
  }

  @override
  String booking_details_countdown_minutes(int minutes) {
    return 'in ${minutes}m';
  }

  @override
  String get weekday_monday => 'Monday';

  @override
  String get weekday_tuesday => 'Tuesday';

  @override
  String get weekday_wednesday => 'Wednesday';

  @override
  String get weekday_thursday => 'Thursday';

  @override
  String get weekday_friday => 'Friday';

  @override
  String get weekday_saturday => 'Saturday';

  @override
  String get weekday_sunday => 'Sunday';

  @override
  String get month_january => 'January';

  @override
  String get month_february => 'February';

  @override
  String get month_march => 'March';

  @override
  String get month_april => 'April';

  @override
  String get month_may => 'May';

  @override
  String get month_june => 'June';

  @override
  String get month_july => 'July';

  @override
  String get month_august => 'August';

  @override
  String get month_september => 'September';

  @override
  String get month_october => 'October';

  @override
  String get month_november => 'November';

  @override
  String get month_december => 'December';

  @override
  String get month_short_jan => 'Jan';

  @override
  String get month_short_feb => 'Feb';

  @override
  String get month_short_mar => 'Mar';

  @override
  String get month_short_apr => 'Apr';

  @override
  String get month_short_may => 'May';

  @override
  String get month_short_jun => 'Jun';

  @override
  String get month_short_jul => 'Jul';

  @override
  String get month_short_aug => 'Aug';

  @override
  String get month_short_sep => 'Sep';

  @override
  String get month_short_oct => 'Oct';

  @override
  String get month_short_nov => 'Nov';

  @override
  String get month_short_dec => 'Dec';

  @override
  String get location_picker_finding_address => 'Finding address…';

  @override
  String get location_picker_drag_hint => 'Drag the map to pin a location';

  @override
  String get location_picker_service_location => 'Service location';

  @override
  String get location_picker_use_location => 'Use this location';

  @override
  String get location_picker_pinned_on_map => 'Pinned on map';

  @override
  String get location_picker_pick_on_map => 'Pick location on map';

  @override
  String get location_picker_tap_to_open => 'Tap to open the map picker';

  @override
  String get location_picker_clear_pin => 'Clear pin';

  @override
  String get provider_list_title => 'Service Providers';

  @override
  String provider_list_count(int count) {
    return '$count providers';
  }

  @override
  String get provider_list_search_hint => 'Search providers...';

  @override
  String get provider_list_filter_nearest => 'Nearest';

  @override
  String get provider_list_filter_top_rated => 'Top Rated';

  @override
  String get provider_list_filter_price => 'Price';

  @override
  String get provider_list_filter_more => 'More Filters';

  @override
  String get provider_list_empty_title => 'No providers found';

  @override
  String get provider_list_empty_desc => 'Try adjusting your filters.';

  @override
  String get provider_list_error_title => 'Something went wrong';

  @override
  String get provider_filter_title => 'Filters';

  @override
  String provider_filter_max_distance(String value) {
    return 'Max distance: $value km';
  }

  @override
  String get provider_filter_max_distance_any => 'Max distance: Any km';

  @override
  String provider_filter_min_rating(String value) {
    return 'Min rating: $value';
  }

  @override
  String get provider_filter_min_rating_any => 'Min rating: Any';

  @override
  String get provider_filter_available_only => 'Available now only';

  @override
  String get provider_detail_about => 'About';

  @override
  String get provider_detail_services => 'Services';

  @override
  String get provider_detail_availability => 'Availability';

  @override
  String get provider_detail_reviews => 'Reviews';

  @override
  String get provider_detail_no_reviews =>
      'No reviews yet. Be the first to review!';

  @override
  String get provider_detail_write_review => 'Write a Review';

  @override
  String get provider_detail_busy_banner =>
      'Currently on a job. You can still book for a later time.';

  @override
  String get provider_detail_starting_from => 'Starting from';

  @override
  String get provider_detail_book => 'Book';

  @override
  String provider_detail_trust_reviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get provider_detail_trust_distance => 'Distance';

  @override
  String provider_detail_trust_distance_value(String distance) {
    return '$distance km';
  }

  @override
  String get provider_detail_trust_price_range => 'Price range';

  @override
  String get provider_card_book_now => 'Book Now';

  @override
  String provider_card_distance_km(String distance) {
    return '$distance km';
  }

  @override
  String get provider_availability_available => 'Available';

  @override
  String get provider_availability_busy => 'Busy';

  @override
  String get map_retry => 'Retry';

  @override
  String get map_location_denied => 'Location access is permanently denied.';

  @override
  String get map_open_settings => 'Open Settings';

  @override
  String get map_could_not_open => 'Could not open Maps.';

  @override
  String get map_search_hint => 'Search providers...';

  @override
  String get map_search_this_area => 'Search this area';

  @override
  String get map_chip_all => 'All';

  @override
  String map_providers_count(int count) {
    return '$count providers';
  }

  @override
  String get map_no_results => 'No providers match your filters.';

  @override
  String get categories_locating => 'Locating...';

  @override
  String get categories_location_unavailable => 'Location unavailable';

  @override
  String get categories_your_location => 'Your Location';

  @override
  String get categories_search_hint => 'Search services...';

  @override
  String get categories_browse_title => 'Browse Services';

  @override
  String get categories_nearby_title => 'Available Nearby';

  @override
  String get categories_load_error => 'Could not load services';

  @override
  String get categories_provider_load_error => 'Could not load providers';

  @override
  String get messages_title => 'Messages';

  @override
  String get messages_empty => 'No conversations yet';

  @override
  String get messages_active_now => 'Active now';

  @override
  String get messages_offline => 'Offline';

  @override
  String get messages_no_messages => 'No messages yet. Say hi!';

  @override
  String get messages_type_hint => 'Type a message...';

  @override
  String review_rate_provider(String name) {
    return 'Rate $name';
  }

  @override
  String get review_your_rating => 'Your rating';

  @override
  String get review_select_rating => 'Please select a rating';

  @override
  String get review_your_review => 'Your review';

  @override
  String get review_share_hint => 'Share your experience...';

  @override
  String get review_required => 'Please write a review';

  @override
  String get review_submit => 'Submit Review';

  @override
  String get register_provider_title => 'Become a Provider';

  @override
  String register_provider_step_counter(int current, int total) {
    return '$current/$total';
  }

  @override
  String get register_provider_submit => 'Submit';

  @override
  String get register_provider_success => 'You are now a service provider!';

  @override
  String get register_provider_basic_title => 'Basic Information';

  @override
  String get register_provider_basic_subtitle =>
      'Tell us about yourself as a service provider.';

  @override
  String get register_provider_name_hint => 'Provider Name';

  @override
  String get register_provider_phone_hint => 'Phone Number';

  @override
  String get register_provider_specialty_hint =>
      'Specialty (e.g., Plumbing, Cleaning)';

  @override
  String get register_provider_category_title => 'Choose Category';

  @override
  String get register_provider_category_subtitle =>
      'Select the category that best describes your service.';

  @override
  String get register_provider_location_title => 'Your Location';

  @override
  String get register_provider_location_subtitle =>
      'We use your location to show your services to nearby customers.';

  @override
  String get register_provider_location_detecting => 'Detecting...';

  @override
  String get register_provider_location_undetected =>
      'Could not detect location';

  @override
  String get register_provider_location_detected => 'Location Detected';

  @override
  String get register_provider_location_unavailable => 'Location Unavailable';

  @override
  String get register_provider_description_title => 'About Your Service';

  @override
  String get register_provider_description_subtitle =>
      'Help customers understand what you offer.';

  @override
  String get register_provider_description_hint =>
      'Short description of your services';

  @override
  String get register_provider_bio_hint =>
      'Bio — tell customers about your experience';

  @override
  String get register_provider_review_title => 'Review & Submit';

  @override
  String get register_provider_review_subtitle =>
      'Make sure everything looks good before submitting.';

  @override
  String get register_provider_review_name => 'Name';

  @override
  String get register_provider_review_phone => 'Phone';

  @override
  String get register_provider_review_specialty => 'Specialty';

  @override
  String get register_provider_review_category => 'Category';

  @override
  String get register_provider_review_category_selected => 'Selected';

  @override
  String get register_provider_review_location => 'Location';

  @override
  String get register_provider_review_description => 'Description';

  @override
  String get register_provider_review_bio => 'Bio';

  @override
  String get manage_services_title => 'Manage Services';

  @override
  String get manage_services_add => 'Add Service';

  @override
  String get manage_services_edit_title => 'Edit Service';

  @override
  String get manage_services_add_title => 'Add Service';

  @override
  String get manage_services_name_hint => 'Service name';

  @override
  String get manage_services_price_hint => 'Base price';

  @override
  String get manage_services_name_required => 'Name is required';

  @override
  String get manage_services_price_required => 'Price is required';

  @override
  String get manage_services_price_invalid => 'Invalid price';

  @override
  String get manage_services_updated => 'Services updated';

  @override
  String get manage_availability_title => 'Manage Availability';

  @override
  String get manage_availability_no_slots => 'No slots';

  @override
  String get manage_availability_add_slot => 'Add slot';

  @override
  String get manage_availability_start_time => 'Start time';

  @override
  String get manage_availability_end_time => 'End time';

  @override
  String get manage_availability_end_after_start =>
      'End time must be after start time';

  @override
  String manage_availability_slot_overlap(String day) {
    return 'Slot overlaps an existing one for $day';
  }

  @override
  String get manage_availability_updated => 'Availability updated';

  @override
  String get edit_provider_title => 'Edit Provider Profile';

  @override
  String get edit_provider_name_hint => 'Provider Name';

  @override
  String get edit_provider_specialty_hint => 'Specialty';

  @override
  String get edit_provider_phone_hint => 'Phone Number';

  @override
  String get edit_provider_description_hint => 'Description';

  @override
  String get edit_provider_bio_hint => 'Bio';

  @override
  String get edit_provider_name_required => 'Name is required';

  @override
  String get edit_provider_updated => 'Provider profile updated';

  @override
  String get common_or_continue_with => 'or continue with';
}
