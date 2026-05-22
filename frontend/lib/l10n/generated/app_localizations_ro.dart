// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get app_name => 'ServiceFinder';

  @override
  String app_version(String version) {
    return 'ServiceFinder v$version';
  }

  @override
  String get common_retry => 'Reîncearcă';

  @override
  String get common_cancel => 'Anulează';

  @override
  String get common_keep => 'Păstrează';

  @override
  String get common_save_changes => 'Salvează modificările';

  @override
  String get common_done => 'Gata';

  @override
  String get common_apply => 'Aplică';

  @override
  String get common_reset => 'Resetează';

  @override
  String get common_continue => 'Continuă';

  @override
  String get common_submit => 'Trimite';

  @override
  String get common_see_all => 'Vezi tot';

  @override
  String get common_not_selected => 'Nu este selectat';

  @override
  String get common_not_set => 'Nu este setat';

  @override
  String get common_loading => 'Se încarcă...';

  @override
  String get nav_home => 'Acasă';

  @override
  String get nav_map => 'Hartă';

  @override
  String get nav_messages => 'Mesaje';

  @override
  String get nav_bookings => 'Programări';

  @override
  String get nav_profile => 'Profil';

  @override
  String get auth_welcome_back => 'Bun venit înapoi';

  @override
  String get auth_create_account => 'Creează cont';

  @override
  String get auth_sign_in => 'Conectare';

  @override
  String get auth_sign_up => 'Înregistrare';

  @override
  String get auth_email_hint => 'Email';

  @override
  String get auth_password_hint => 'Parolă';

  @override
  String get auth_confirm_password_hint => 'Confirmă parola';

  @override
  String get auth_forgot_password => 'Ai uitat parola?';

  @override
  String get auth_or_continue_with => 'Sau continuă cu';

  @override
  String get auth_already_have_account => 'Ai deja un cont? ';

  @override
  String get auth_no_account => 'Nu ai cont? ';

  @override
  String get auth_sign_in_toggle => 'Conectează-te';

  @override
  String get auth_social_google => 'Google';

  @override
  String get auth_social_apple => 'Apple';

  @override
  String get auth_confirm_password_required => 'Te rugăm să confirmi parola';

  @override
  String get auth_passwords_do_not_match => 'Parolele nu coincid';

  @override
  String get auth_forgot_title => 'Parolă uitată?';

  @override
  String get auth_forgot_subtitle =>
      'Introdu adresa de email și îți vom trimite un link de resetare.';

  @override
  String get auth_send_reset_link => 'Trimite link de resetare';

  @override
  String get auth_reset_email_sent =>
      'Dacă acel email există, ți-am trimis un link de resetare.';

  @override
  String get auth_set_new_password => 'Setează parolă nouă';

  @override
  String get auth_set_new_password_subtitle =>
      'Alege o parolă puternică pentru contul tău.';

  @override
  String get auth_new_password_hint => 'Parolă nouă';

  @override
  String get auth_confirm_new_password_hint => 'Confirmă parola nouă';

  @override
  String get auth_password_required => 'Te rugăm să introduci o parolă';

  @override
  String get auth_password_min_length =>
      'Parola trebuie să aibă cel puțin 6 caractere';

  @override
  String get auth_reset_button => 'Resetează parola';

  @override
  String get auth_password_reset_success =>
      'Parolă resetată cu succes. Te rugăm să te conectezi.';

  @override
  String get profile_load_error => 'Profilul nu a putut fi încărcat';

  @override
  String get profile_updated => 'Profil actualizat';

  @override
  String get profile_settings_title => 'Setări';

  @override
  String get profile_settings_language => 'Limbă';

  @override
  String get profile_settings_language_english => 'English';

  @override
  String get profile_settings_language_romanian => 'Română';

  @override
  String get profile_settings_language_system => 'Folosește limba sistemului';

  @override
  String get profile_settings_edit_profile => 'Editează profilul';

  @override
  String get profile_settings_notifications => 'Notificări';

  @override
  String get profile_settings_payment_methods => 'Metode de plată';

  @override
  String get profile_settings_help_support => 'Ajutor și asistență';

  @override
  String get profile_provider_dashboard => 'Panou prestator';

  @override
  String profile_provider_rating_summary(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de recenzii',
      few: '$count recenzii',
      one: '1 recenzie',
    );
    return '$rating rating  •  $_temp0';
  }

  @override
  String get profile_provider_edit => 'Editează profil prestator';

  @override
  String get profile_provider_manage_services => 'Gestionează servicii';

  @override
  String get profile_provider_manage_availability =>
      'Gestionează disponibilitate';

  @override
  String get profile_provider_manage_bookings => 'Gestionează programări';

  @override
  String get profile_become_provider_title => 'Devino prestator de servicii';

  @override
  String get profile_become_provider_subtitle =>
      'Oferă serviciile tale și câștigă bani';

  @override
  String get profile_quick_actions => 'Acțiuni rapide';

  @override
  String get profile_my_bookings => 'Programările mele';

  @override
  String get profile_view_all_bookings => 'Vezi toate programările';

  @override
  String get profile_favorites => 'Favorite';

  @override
  String get profile_saved_providers => 'Prestatori salvați';

  @override
  String get profile_log_out => 'Deconectare';

  @override
  String get profile_stat_bookings => 'Programări';

  @override
  String get profile_stat_favorites => 'Favorite';

  @override
  String get profile_stat_reviews => 'Recenzii';

  @override
  String get edit_profile_title => 'Editează profilul';

  @override
  String get edit_profile_full_name_hint => 'Nume complet';

  @override
  String get edit_profile_phone_hint => 'Număr de telefon';

  @override
  String get edit_profile_address_hint => 'Adresă';

  @override
  String get edit_profile_name_field => 'Numele';

  @override
  String validator_required(String field) {
    return '$field este obligatoriu';
  }

  @override
  String get validator_required_default => 'Acest câmp este obligatoriu';

  @override
  String get validator_email_required => 'Emailul este obligatoriu';

  @override
  String get validator_email_invalid => 'Introdu o adresă de email validă';

  @override
  String get validator_password_required => 'Parola este obligatorie';

  @override
  String get validator_password_min_length =>
      'Parola trebuie să aibă cel puțin 8 caractere';

  @override
  String get validator_phone_required => 'Numărul de telefon este obligatoriu';

  @override
  String get validator_phone_invalid => 'Introdu un număr de telefon valid';

  @override
  String get failure_network => 'Fără conexiune la internet';

  @override
  String get failure_unexpected =>
      'A apărut o eroare neașteptată. Te rugăm să încerci din nou.';

  @override
  String get failure_not_found => 'Nu a fost găsit';

  @override
  String get failure_server_generic =>
      'Ceva nu a mers bine. Te rugăm să încerci din nou.';

  @override
  String get failure_server_400 =>
      'Cerere invalidă. Te rugăm să verifici datele introduse.';

  @override
  String get failure_server_401 =>
      'Sesiunea a expirat. Te rugăm să te conectezi din nou.';

  @override
  String get failure_server_403 =>
      'Nu ai permisiunea să efectuezi această acțiune.';

  @override
  String get failure_server_404 => 'Resursa solicitată nu a fost găsită.';

  @override
  String get failure_server_409 =>
      'Această acțiune este în conflict cu starea curentă.';

  @override
  String get failure_server_422 => 'Datele furnizate sunt invalide.';

  @override
  String get failure_server_429 =>
      'Prea multe cereri. Te rugăm să încerci mai târziu.';

  @override
  String get failure_server_500 =>
      'Eroare de server. Te rugăm să încerci mai târziu.';

  @override
  String get failure_server_unknown => 'A apărut o eroare neașteptată.';

  @override
  String get failure_request_cancelled => 'Cererea a fost anulată.';

  @override
  String get failure_secure_connection => 'Conexiunea securizată a eșuat.';

  @override
  String get booking_status_pending => 'În așteptare';

  @override
  String get booking_status_upcoming => 'Programat';

  @override
  String get booking_status_in_progress => 'În desfășurare';

  @override
  String get booking_status_completed => 'Finalizat';

  @override
  String get booking_status_cancelled => 'Anulat';

  @override
  String get booking_my_bookings_title => 'Programările mele';

  @override
  String get booking_tab_upcoming => 'Viitoare';

  @override
  String get booking_tab_past => 'Trecute';

  @override
  String get booking_tab_cancelled => 'Anulate';

  @override
  String get booking_provider_tab_upcoming => 'Viitoare';

  @override
  String get booking_provider_tab_active => 'Active';

  @override
  String get booking_provider_tab_history => 'Istoric';

  @override
  String get booking_manage_title => 'Gestionează programări';

  @override
  String get booking_load_error => 'Programările nu au putut fi încărcate';

  @override
  String get booking_empty_upcoming => 'Nicio programare viitoare';

  @override
  String get booking_empty_past => 'Nicio programare trecută';

  @override
  String get booking_empty_cancelled => 'Nicio programare anulată';

  @override
  String get booking_empty_upcoming_desc => 'Încă nu ai programări viitoare.';

  @override
  String get booking_empty_past_desc => 'Încă nu ai programări finalizate.';

  @override
  String get booking_empty_cancelled_desc => 'Nu ai programări anulate.';

  @override
  String get booking_browse_services => 'Răsfoiește servicii';

  @override
  String get booking_provider_empty_upcoming => 'Nicio programare viitoare';

  @override
  String get booking_provider_empty_upcoming_desc =>
      'Cererile noi vor apărea aici pentru a fi confirmate.';

  @override
  String get booking_provider_empty_active => 'Nicio activitate în curs';

  @override
  String get booking_provider_empty_active_desc =>
      'Pornește o programare confirmată pentru a o vedea aici.';

  @override
  String get booking_provider_empty_history => 'Niciun istoric de programări';

  @override
  String get booking_provider_empty_history_desc =>
      'Încă nu ai finalizat sau anulat programări.';

  @override
  String get booking_cancelled_toast => 'Programare anulată';

  @override
  String get booking_confirmed_toast => 'Programare confirmată!';

  @override
  String get booking_action_total => 'Total';

  @override
  String get booking_action_cancel => 'Anulează';

  @override
  String get booking_action_view_details => 'Vezi detalii';

  @override
  String get booking_action_rebook => 'Rezervă din nou';

  @override
  String get booking_action_confirm => 'Confirmă';

  @override
  String get booking_action_start => 'Începe';

  @override
  String get booking_action_complete => 'Finalizează';

  @override
  String get booking_cancel_dialog_title => 'Anulezi programarea?';

  @override
  String get booking_cancel_dialog_customer_msg =>
      'Acest lucru va notifica prestatorul că ai anulat. Acțiunea nu poate fi anulată.';

  @override
  String get booking_cancel_dialog_provider_msg =>
      'Acest lucru va notifica clientul că programarea a fost anulată.';

  @override
  String get booking_cancel_dialog_cancel_action => 'Anulează programarea';

  @override
  String get booking_form_book_service => 'Rezervă serviciu';

  @override
  String get booking_form_provider_fallback => 'Prestator';

  @override
  String booking_form_step_label(int current, String label) {
    return 'Pasul $current: $label';
  }

  @override
  String get booking_form_step_datetime => 'Dată și oră';

  @override
  String get booking_form_step_details => 'Detalii';

  @override
  String get booking_form_step_confirm => 'Confirmă';

  @override
  String get booking_form_continue => 'Continuă';

  @override
  String get booking_form_confirm_booking => 'Confirmă rezervarea';

  @override
  String get booking_form_select_date => 'Alege data';

  @override
  String get booking_form_select_time => 'Alege ora';

  @override
  String get booking_form_no_availability =>
      'Nicio disponibilitate în această zi';

  @override
  String get booking_form_select_time_slot =>
      'Te rugăm să alegi un interval orar';

  @override
  String get booking_form_select_service_error =>
      'Te rugăm să alegi un serviciu';

  @override
  String get booking_form_location_error =>
      'Marchează o locație pe hartă sau introdu o adresă pentru ca prestatorul să te poată găsi.';

  @override
  String get booking_form_select_service => 'Alege serviciu';

  @override
  String get booking_form_no_services => 'Niciun serviciu disponibil';

  @override
  String get booking_form_location => 'Locație';

  @override
  String get booking_form_location_hint =>
      'Marchează pe hartă sau scrie adresa pentru ca prestatorul să poată naviga către tine.';

  @override
  String get booking_form_address_hint =>
      'Stradă, număr, oraș (opțional dacă este marcat pe hartă)';

  @override
  String get booking_form_notes_label => 'Note (opțional)';

  @override
  String get booking_form_notes_hint => 'Orice instrucțiuni speciale...';

  @override
  String get booking_form_summary => 'Sumar rezervare';

  @override
  String get booking_form_summary_date => 'Data';

  @override
  String get booking_form_summary_time => 'Ora';

  @override
  String get booking_form_summary_service => 'Serviciu';

  @override
  String get booking_form_summary_address => 'Adresa';

  @override
  String get booking_form_summary_pinned => 'Marcat';

  @override
  String get booking_form_summary_notes => 'Note';

  @override
  String get booking_form_estimated_price => 'Preț estimat';

  @override
  String get booking_form_slot_booked => 'Rezervat';

  @override
  String get booking_details_title => 'Detalii programare';

  @override
  String get booking_details_schedule => 'Program';

  @override
  String get booking_details_service => 'Serviciu';

  @override
  String get booking_details_address => 'Adresă';

  @override
  String get booking_details_notes => 'Note';

  @override
  String get booking_details_contact => 'Contactează prestatorul';

  @override
  String get booking_details_status => 'Stare';

  @override
  String get booking_details_open_in_maps => 'Deschide în Hărți';

  @override
  String get booking_details_message => 'Mesaj';

  @override
  String booking_details_open_chat_failed(String error) {
    return 'Nu s-a putut deschide chatul: $error';
  }

  @override
  String get booking_details_cancel => 'Anulează programarea';

  @override
  String get booking_details_rebook => 'Rezervă din nou';

  @override
  String get booking_details_total => 'Total';

  @override
  String get booking_details_destination => 'Destinație';

  @override
  String get booking_details_live_tracking => 'Urmărire live';

  @override
  String get booking_details_waiting_provider => 'Se așteaptă prestatorul…';

  @override
  String get booking_details_waiting_first_update =>
      'Se așteaptă prima actualizare de locație…';

  @override
  String get booking_details_tracking_unavailable => 'Urmărire indisponibilă';

  @override
  String get booking_details_no_address_for_route =>
      'Nicio adresă pe această programare — ruta indisponibilă.';

  @override
  String booking_details_arriving_in(String eta) {
    return 'Sosește în $eta';
  }

  @override
  String get booking_details_just_now => 'Chiar acum';

  @override
  String booking_details_seconds_ago(int seconds) {
    return 'acum ${seconds}s';
  }

  @override
  String booking_details_minutes_ago(int minutes) {
    return 'acum ${minutes}m';
  }

  @override
  String booking_details_hours_ago(int hours) {
    return 'acum ${hours}h';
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
  String get booking_details_timeline_created => 'Creat';

  @override
  String get booking_details_timeline_confirmed => 'Confirmat';

  @override
  String get booking_details_timeline_in_progress => 'În desfășurare';

  @override
  String get booking_details_timeline_completed => 'Finalizat';

  @override
  String get booking_details_timeline_cancelled => 'Anulat';

  @override
  String booking_details_countdown_days(int days, int hours) {
    return 'în ${days}z ${hours}h';
  }

  @override
  String booking_details_countdown_hours(int hours, int minutes) {
    return 'în ${hours}h ${minutes}m';
  }

  @override
  String booking_details_countdown_minutes(int minutes) {
    return 'în ${minutes}m';
  }

  @override
  String get weekday_monday => 'Luni';

  @override
  String get weekday_tuesday => 'Marți';

  @override
  String get weekday_wednesday => 'Miercuri';

  @override
  String get weekday_thursday => 'Joi';

  @override
  String get weekday_friday => 'Vineri';

  @override
  String get weekday_saturday => 'Sâmbătă';

  @override
  String get weekday_sunday => 'Duminică';

  @override
  String get month_january => 'ianuarie';

  @override
  String get month_february => 'februarie';

  @override
  String get month_march => 'martie';

  @override
  String get month_april => 'aprilie';

  @override
  String get month_may => 'mai';

  @override
  String get month_june => 'iunie';

  @override
  String get month_july => 'iulie';

  @override
  String get month_august => 'august';

  @override
  String get month_september => 'septembrie';

  @override
  String get month_october => 'octombrie';

  @override
  String get month_november => 'noiembrie';

  @override
  String get month_december => 'decembrie';

  @override
  String get month_short_jan => 'ian.';

  @override
  String get month_short_feb => 'feb.';

  @override
  String get month_short_mar => 'mar.';

  @override
  String get month_short_apr => 'apr.';

  @override
  String get month_short_may => 'mai';

  @override
  String get month_short_jun => 'iun.';

  @override
  String get month_short_jul => 'iul.';

  @override
  String get month_short_aug => 'aug.';

  @override
  String get month_short_sep => 'sep.';

  @override
  String get month_short_oct => 'oct.';

  @override
  String get month_short_nov => 'nov.';

  @override
  String get month_short_dec => 'dec.';

  @override
  String get location_picker_finding_address => 'Se caută adresa…';

  @override
  String get location_picker_drag_hint =>
      'Trage harta pentru a marca o locație';

  @override
  String get location_picker_service_location => 'Locația serviciului';

  @override
  String get location_picker_use_location => 'Folosește această locație';

  @override
  String get location_picker_pinned_on_map => 'Marcat pe hartă';

  @override
  String get location_picker_pick_on_map => 'Alege locația pe hartă';

  @override
  String get location_picker_tap_to_open =>
      'Atinge pentru a deschide selectorul de hartă';

  @override
  String get location_picker_clear_pin => 'Șterge marcajul';

  @override
  String get provider_list_title => 'Prestatori de servicii';

  @override
  String provider_list_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de prestatori',
      few: '$count prestatori',
      one: '1 prestator',
    );
    return '$_temp0';
  }

  @override
  String get provider_list_search_hint => 'Caută prestatori...';

  @override
  String get provider_list_filter_nearest => 'Cei mai apropiați';

  @override
  String get provider_list_filter_top_rated => 'Cei mai bine cotați';

  @override
  String get provider_list_filter_price => 'Preț';

  @override
  String get provider_list_filter_more => 'Mai multe filtre';

  @override
  String get provider_list_empty_title => 'Niciun prestator găsit';

  @override
  String get provider_list_empty_desc => 'Încearcă să ajustezi filtrele.';

  @override
  String get provider_list_error_title => 'Ceva nu a mers bine';

  @override
  String get provider_filter_title => 'Filtre';

  @override
  String provider_filter_max_distance(String value) {
    return 'Distanță maximă: $value km';
  }

  @override
  String get provider_filter_max_distance_any => 'Distanță maximă: oricare km';

  @override
  String provider_filter_min_rating(String value) {
    return 'Rating minim: $value';
  }

  @override
  String get provider_filter_min_rating_any => 'Rating minim: oricare';

  @override
  String get provider_filter_available_only => 'Doar disponibili acum';

  @override
  String get provider_detail_about => 'Despre';

  @override
  String get provider_detail_services => 'Servicii';

  @override
  String get provider_detail_availability => 'Disponibilitate';

  @override
  String get provider_detail_reviews => 'Recenzii';

  @override
  String get provider_detail_no_reviews =>
      'Nicio recenzie încă. Fii primul care lasă o recenzie!';

  @override
  String get provider_detail_write_review => 'Scrie o recenzie';

  @override
  String get provider_detail_busy_banner =>
      'Momentan ocupat. Poți totuși să faci o rezervare pentru mai târziu.';

  @override
  String get provider_detail_starting_from => 'De la';

  @override
  String get provider_detail_book => 'Rezervă';

  @override
  String provider_detail_trust_reviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de recenzii',
      few: '$count recenzii',
      one: '1 recenzie',
    );
    return '$_temp0';
  }

  @override
  String get provider_detail_trust_distance => 'Distanță';

  @override
  String provider_detail_trust_distance_value(String distance) {
    return '$distance km';
  }

  @override
  String get provider_detail_trust_price_range => 'Interval preț';

  @override
  String get provider_card_book_now => 'Rezervă acum';

  @override
  String provider_card_distance_km(String distance) {
    return '$distance km';
  }

  @override
  String get provider_availability_available => 'Disponibil';

  @override
  String get provider_availability_busy => 'Ocupat';

  @override
  String get map_retry => 'Reîncearcă';

  @override
  String get map_location_denied =>
      'Accesul la locație este refuzat definitiv.';

  @override
  String get map_open_settings => 'Deschide setările';

  @override
  String get map_could_not_open => 'Hărțile nu au putut fi deschise.';

  @override
  String get map_search_hint => 'Caută prestatori...';

  @override
  String get map_search_this_area => 'Caută în această zonă';

  @override
  String get map_chip_all => 'Toate';

  @override
  String map_providers_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de prestatori',
      few: '$count prestatori',
      one: '1 prestator',
    );
    return '$_temp0';
  }

  @override
  String get map_no_results => 'Niciun prestator nu corespunde filtrelor.';

  @override
  String get categories_locating => 'Se localizează...';

  @override
  String get categories_location_unavailable => 'Locație indisponibilă';

  @override
  String get categories_your_location => 'Locația ta';

  @override
  String get categories_search_hint => 'Caută servicii...';

  @override
  String get categories_browse_title => 'Răsfoiește servicii';

  @override
  String get categories_nearby_title => 'Disponibili în apropiere';

  @override
  String get categories_load_error => 'Serviciile nu au putut fi încărcate';

  @override
  String get categories_provider_load_error =>
      'Prestatorii nu au putut fi încărcați';

  @override
  String get messages_title => 'Mesaje';

  @override
  String get messages_empty => 'Nicio conversație încă';

  @override
  String get messages_active_now => 'Activ acum';

  @override
  String get messages_offline => 'Offline';

  @override
  String get messages_no_messages => 'Niciun mesaj încă. Spune salut!';

  @override
  String get messages_type_hint => 'Scrie un mesaj...';

  @override
  String review_rate_provider(String name) {
    return 'Evaluează $name';
  }

  @override
  String get review_your_rating => 'Ratingul tău';

  @override
  String get review_select_rating => 'Te rugăm să alegi un rating';

  @override
  String get review_your_review => 'Recenzia ta';

  @override
  String get review_share_hint => 'Împărtășește-ți experiența...';

  @override
  String get review_required => 'Te rugăm să scrii o recenzie';

  @override
  String get review_submit => 'Trimite recenzia';

  @override
  String get register_provider_title => 'Devino prestator';

  @override
  String register_provider_step_counter(int current, int total) {
    return '$current/$total';
  }

  @override
  String get register_provider_submit => 'Trimite';

  @override
  String get register_provider_success => 'Acum ești prestator de servicii!';

  @override
  String get register_provider_basic_title => 'Informații de bază';

  @override
  String get register_provider_basic_subtitle =>
      'Spune-ne despre tine ca prestator de servicii.';

  @override
  String get register_provider_name_hint => 'Numele prestatorului';

  @override
  String get register_provider_phone_hint => 'Număr de telefon';

  @override
  String get register_provider_specialty_hint =>
      'Specialitate (ex.: Instalații, Curățenie)';

  @override
  String get register_provider_category_title => 'Alege categoria';

  @override
  String get register_provider_category_subtitle =>
      'Selectează categoria care îți descrie cel mai bine serviciul.';

  @override
  String get register_provider_location_title => 'Locația ta';

  @override
  String get register_provider_location_subtitle =>
      'Folosim locația ta pentru a-ți afișa serviciile clienților din apropiere.';

  @override
  String get register_provider_location_detecting => 'Se detectează...';

  @override
  String get register_provider_location_undetected =>
      'Locația nu a putut fi detectată';

  @override
  String get register_provider_location_detected => 'Locație detectată';

  @override
  String get register_provider_location_unavailable => 'Locație indisponibilă';

  @override
  String get register_provider_description_title => 'Despre serviciul tău';

  @override
  String get register_provider_description_subtitle =>
      'Ajută clienții să înțeleagă ce oferi.';

  @override
  String get register_provider_description_hint =>
      'Descriere scurtă a serviciilor tale';

  @override
  String get register_provider_bio_hint =>
      'Bio — spune-le clienților despre experiența ta';

  @override
  String get register_provider_review_title => 'Verifică și trimite';

  @override
  String get register_provider_review_subtitle =>
      'Asigură-te că totul arată bine înainte de a trimite.';

  @override
  String get register_provider_review_name => 'Nume';

  @override
  String get register_provider_review_phone => 'Telefon';

  @override
  String get register_provider_review_specialty => 'Specialitate';

  @override
  String get register_provider_review_category => 'Categorie';

  @override
  String get register_provider_review_category_selected => 'Selectată';

  @override
  String get register_provider_review_location => 'Locație';

  @override
  String get register_provider_review_description => 'Descriere';

  @override
  String get register_provider_review_bio => 'Bio';

  @override
  String get manage_services_title => 'Gestionează servicii';

  @override
  String get manage_services_add => 'Adaugă serviciu';

  @override
  String get manage_services_edit_title => 'Editează serviciu';

  @override
  String get manage_services_add_title => 'Adaugă serviciu';

  @override
  String get manage_services_name_hint => 'Numele serviciului';

  @override
  String get manage_services_price_hint => 'Preț de bază';

  @override
  String get manage_services_name_required => 'Numele este obligatoriu';

  @override
  String get manage_services_price_required => 'Prețul este obligatoriu';

  @override
  String get manage_services_price_invalid => 'Preț invalid';

  @override
  String get manage_services_updated => 'Servicii actualizate';

  @override
  String get manage_availability_title => 'Gestionează disponibilitate';

  @override
  String get manage_availability_no_slots => 'Niciun interval';

  @override
  String get manage_availability_add_slot => 'Adaugă interval';

  @override
  String get manage_availability_start_time => 'Ora de început';

  @override
  String get manage_availability_end_time => 'Ora de sfârșit';

  @override
  String get manage_availability_end_after_start =>
      'Ora de sfârșit trebuie să fie după ora de început';

  @override
  String manage_availability_slot_overlap(String day) {
    return 'Intervalul se suprapune cu unul existent pentru $day';
  }

  @override
  String get manage_availability_updated => 'Disponibilitate actualizată';

  @override
  String get edit_provider_title => 'Editează profilul prestatorului';

  @override
  String get edit_provider_name_hint => 'Numele prestatorului';

  @override
  String get edit_provider_specialty_hint => 'Specialitate';

  @override
  String get edit_provider_phone_hint => 'Număr de telefon';

  @override
  String get edit_provider_description_hint => 'Descriere';

  @override
  String get edit_provider_bio_hint => 'Bio';

  @override
  String get edit_provider_name_required => 'Numele este obligatoriu';

  @override
  String get edit_provider_updated => 'Profil prestator actualizat';

  @override
  String get common_or_continue_with => 'sau continuă cu';
}
