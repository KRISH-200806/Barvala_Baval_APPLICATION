// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(name) => "Welcome ${name}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "apiError": MessageLookupByLibrary.simpleMessage(
      "An error occurred. Please try again later",
    ),
    "apiErrorDescription": MessageLookupByLibrary.simpleMessage(
      "Oops! Something went wrong. Please try again later.",
    ),
    "badCertificate": MessageLookupByLibrary.simpleMessage(
      "Security Certificate Problem",
    ),
    "badCertificateDesc": MessageLookupByLibrary.simpleMessage(
      "Sorry, there\'s a problem with the security certificate. Please contact support for assistance.",
    ),
    "badResponse": MessageLookupByLibrary.simpleMessage(
      "Unexpected Server Response",
    ),
    "badResponseDesc": MessageLookupByLibrary.simpleMessage(
      "Oh no! We received an unexpected response from the server. Please try again later.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Request Cancelled"),
    "cancelDesc": MessageLookupByLibrary.simpleMessage(
      "Your request has been cancelled. Please try again.",
    ),
    "code200": MessageLookupByLibrary.simpleMessage(
      "The request was successful.",
    ),
    "code201": MessageLookupByLibrary.simpleMessage(
      "A new resource was created successfully.",
    ),
    "code202": MessageLookupByLibrary.simpleMessage(
      "The request was accepted for processing, but the processing has not been completed.",
    ),
    "code301": MessageLookupByLibrary.simpleMessage(
      "The resource has been permanently moved to a new location.",
    ),
    "code302": MessageLookupByLibrary.simpleMessage(
      "The resource has been temporarily moved to a new location.",
    ),
    "code304": MessageLookupByLibrary.simpleMessage(
      "The resource has not been modified since the last request.",
    ),
    "code400": MessageLookupByLibrary.simpleMessage(
      "The server could not understand the request due to malformed syntax.",
    ),
    "code401": MessageLookupByLibrary.simpleMessage(
      "The request requires user authentication.",
    ),
    "code403": MessageLookupByLibrary.simpleMessage(
      "The server understood the request, but refuses to fulfill it.",
    ),
    "code404": MessageLookupByLibrary.simpleMessage(
      "The requested resource could not be found.",
    ),
    "code405": MessageLookupByLibrary.simpleMessage(
      "The method specified in the request is not allowed for the requested resource.",
    ),
    "code409": MessageLookupByLibrary.simpleMessage(
      "The request could not be completed due to a conflict with the current state of the resource.",
    ),
    "code500": MessageLookupByLibrary.simpleMessage(
      "The server encountered an unexpected condition which prevented it from fulfilling the request.",
    ),
    "code503": MessageLookupByLibrary.simpleMessage(
      "The server is currently unable to handle the request.",
    ),
    "codeLabel": MessageLookupByLibrary.simpleMessage("Verification Code"),
    "codeVerificationFailed": MessageLookupByLibrary.simpleMessage(
      "Code verification failed",
    ),
    "codeVerificationSuccess": MessageLookupByLibrary.simpleMessage(
      "Code verification successful",
    ),
    "confirmPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Confirm new password",
    ),
    "connectionError": MessageLookupByLibrary.simpleMessage("Connection Issue"),
    "connectionErrorDesc": MessageLookupByLibrary.simpleMessage(
      "We\'re having trouble connecting to the server. Please check your internet connection and try again.",
    ),
    "connectionTimeout": MessageLookupByLibrary.simpleMessage(
      "Connection Timeout",
    ),
    "connectionTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Oops! It seems the connection timed out. Please check your internet connection and try again.",
    ),
    "description": MessageLookupByLibrary.simpleMessage(
      "Hello World in description",
    ),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Enter email"),
    "emptyConfirmPassword": MessageLookupByLibrary.simpleMessage(
      "Please enter confirm password",
    ),
    "emptyEmail": MessageLookupByLibrary.simpleMessage(
      "Please enter an email address",
    ),
    "emptyName": MessageLookupByLibrary.simpleMessage(
      "Name should not be empty",
    ),
    "emptyPassword": MessageLookupByLibrary.simpleMessage(
      "Please enter password",
    ),
    "emptyPhoneNumber": MessageLookupByLibrary.simpleMessage(
      "Please enter phone number",
    ),
    "emptyVerificationCode": MessageLookupByLibrary.simpleMessage(
      "Please enter verification code",
    ),
    "error": MessageLookupByLibrary.simpleMessage("Error"),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("Forgot Password?"),
    "forgotPasswordRedirect": MessageLookupByLibrary.simpleMessage(
      "Forgot your password?",
    ),
    "invalidEmail": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid email address",
    ),
    "lbl_add_announcement": MessageLookupByLibrary.simpleMessage(
      "Add Announcement",
    ),
    "lbl_add_business": MessageLookupByLibrary.simpleMessage("Add Business"),
    "lbl_add_business_banner": MessageLookupByLibrary.simpleMessage(
      "Add Business Banner",
    ),
    "lbl_add_education": MessageLookupByLibrary.simpleMessage(
      "Enter Education",
    ),
    "lbl_add_mine": MessageLookupByLibrary.simpleMessage("Add mine"),
    "lbl_address": MessageLookupByLibrary.simpleMessage("Address"),
    "lbl_age": MessageLookupByLibrary.simpleMessage("Age"),
    "lbl_all": MessageLookupByLibrary.simpleMessage("All"),
    "lbl_all_business_processed": MessageLookupByLibrary.simpleMessage(
      "All business registrations have been processed",
    ),
    "lbl_all_fields_required": MessageLookupByLibrary.simpleMessage(
      "All fields are required",
    ),
    "lbl_all_fields_required_fill": MessageLookupByLibrary.simpleMessage(
      "All fields are required. Please fill in all the fields.",
    ),
    "lbl_all_members": MessageLookupByLibrary.simpleMessage("All Members"),
    "lbl_all_registrations_processed": MessageLookupByLibrary.simpleMessage(
      "All user registrations have been processed",
    ),
    "lbl_announcement_image": MessageLookupByLibrary.simpleMessage(
      "Announcement Image",
    ),
    "lbl_announcements": MessageLookupByLibrary.simpleMessage("Announcements"),
    "lbl_apply": MessageLookupByLibrary.simpleMessage("Apply"),
    "lbl_approve": MessageLookupByLibrary.simpleMessage("Approve"),
    "lbl_approve_user": MessageLookupByLibrary.simpleMessage("Approve User"),
    "lbl_blood_group": MessageLookupByLibrary.simpleMessage(
      "Enter Blood Group",
    ),
    "lbl_business": MessageLookupByLibrary.simpleMessage("Business"),
    "lbl_business_address": MessageLookupByLibrary.simpleMessage(
      "Business Address",
    ),
    "lbl_business_approval": MessageLookupByLibrary.simpleMessage(
      "Business Approval",
    ),
    "lbl_business_details": MessageLookupByLibrary.simpleMessage(
      "Business Details",
    ),
    "lbl_business_gujarati": MessageLookupByLibrary.simpleMessage("વ્યવસાય"),
    "lbl_business_info": MessageLookupByLibrary.simpleMessage("Business Info"),
    "lbl_business_name": MessageLookupByLibrary.simpleMessage("Business Name"),
    "lbl_business_saved_successfully": MessageLookupByLibrary.simpleMessage(
      "Business saved successfully",
    ),
    "lbl_businesses": MessageLookupByLibrary.simpleMessage("Businesses"),
    "lbl_call": MessageLookupByLibrary.simpleMessage("Call"),
    "lbl_camera": MessageLookupByLibrary.simpleMessage("Camera"),
    "lbl_camera_permission_msg": MessageLookupByLibrary.simpleMessage(
      "Camera permission is required to take photos.",
    ),
    "lbl_cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "lbl_category": MessageLookupByLibrary.simpleMessage("Category"),
    "lbl_coming_soon": MessageLookupByLibrary.simpleMessage("Coming Soon"),
    "lbl_confirm_new_password": MessageLookupByLibrary.simpleMessage(
      "Confirm new password",
    ),
    "lbl_confirm_password": MessageLookupByLibrary.simpleMessage(
      "Confirm Password",
    ),
    "lbl_connection_timeout_msg": MessageLookupByLibrary.simpleMessage(
      "Connection timeout. Please check your internet connection.",
    ),
    "lbl_contact_info": MessageLookupByLibrary.simpleMessage("Contact Info"),
    "lbl_continue": MessageLookupByLibrary.simpleMessage("Continue"),
    "lbl_could_not_open_play_store": MessageLookupByLibrary.simpleMessage(
      "Could not open Play Store",
    ),
    "lbl_create_announcement": MessageLookupByLibrary.simpleMessage(
      "Create Announcement",
    ),
    "lbl_create_business": MessageLookupByLibrary.simpleMessage(
      "Create Business",
    ),
    "lbl_create_first_announcement": MessageLookupByLibrary.simpleMessage(
      "Tap the + button to create your first announcement",
    ),
    "lbl_create_new_password": MessageLookupByLibrary.simpleMessage(
      "Create New Password ",
    ),
    "lbl_create_new_password_message": MessageLookupByLibrary.simpleMessage(
      "Create new password for your account ",
    ),
    "lbl_create_your_account": MessageLookupByLibrary.simpleMessage(
      "Create your account",
    ),
    "lbl_current": MessageLookupByLibrary.simpleMessage("Current"),
    "lbl_date": MessageLookupByLibrary.simpleMessage("Date"),
    "lbl_date_of_birth": MessageLookupByLibrary.simpleMessage(
      "Select Date Of Birth",
    ),
    "lbl_date_required": MessageLookupByLibrary.simpleMessage(
      "Date is required",
    ),
    "lbl_decline": MessageLookupByLibrary.simpleMessage("Decline"),
    "lbl_decline_business": MessageLookupByLibrary.simpleMessage(
      "Decline Business",
    ),
    "lbl_decline_business_msg": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to decline this business? Please provide a reason.",
    ),
    "lbl_decline_user": MessageLookupByLibrary.simpleMessage("Decline User"),
    "lbl_decline_user_msg": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to decline this user? Please provide a reason.",
    ),
    "lbl_delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "lbl_delete_account": MessageLookupByLibrary.simpleMessage(
      "Delete Account",
    ),
    "lbl_delete_account_failed": MessageLookupByLibrary.simpleMessage(
      "Delete Account Failed",
    ),
    "lbl_delete_announcement": MessageLookupByLibrary.simpleMessage(
      "Delete Announcement",
    ),
    "lbl_delete_announcement_confirmation":
        MessageLookupByLibrary.simpleMessage(
          "Are you sure you want to delete this announcement?",
        ),
    "lbl_delete_business": MessageLookupByLibrary.simpleMessage(
      "Delete Business",
    ),
    "lbl_delete_this_account": MessageLookupByLibrary.simpleMessage(
      "Delete this account?",
    ),
    "lbl_delete_this_account_subtitle": MessageLookupByLibrary.simpleMessage(
      "Deleting your account will remove all of your information from our database.",
    ),
    "lbl_didnt_receive_code": MessageLookupByLibrary.simpleMessage(
      "Didn\'t receive code?",
    ),
    "lbl_district": MessageLookupByLibrary.simpleMessage("District"),
    "lbl_district_upper": MessageLookupByLibrary.simpleMessage("DISTRICT"),
    "lbl_district_with_guj": MessageLookupByLibrary.simpleMessage(
      "District (જિલ્લો)",
    ),
    "lbl_dont_have_account": MessageLookupByLibrary.simpleMessage(
      "Don’t have an account?",
    ),
    "lbl_edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "lbl_edit_announcement": MessageLookupByLibrary.simpleMessage(
      "Edit Announcement",
    ),
    "lbl_edit_business": MessageLookupByLibrary.simpleMessage("Edit Business"),
    "lbl_education": MessageLookupByLibrary.simpleMessage("Education"),
    "lbl_email": MessageLookupByLibrary.simpleMessage("Email"),
    "lbl_email_or_mobile": MessageLookupByLibrary.simpleMessage(
      "Email or Mobile",
    ),
    "lbl_empty_email_or_mobile": MessageLookupByLibrary.simpleMessage(
      "Please enter email or mobile number",
    ),
    "lbl_english": MessageLookupByLibrary.simpleMessage("English"),
    "lbl_enter_decline_reason": MessageLookupByLibrary.simpleMessage(
      "Enter decline reason",
    ),
    "lbl_enter_email_and_otp": MessageLookupByLibrary.simpleMessage(
      "Please enter both Email and OTP",
    ),
    "lbl_enter_new_password": MessageLookupByLibrary.simpleMessage(
      "Please enter a new password.",
    ),
    "lbl_enter_registered_email": MessageLookupByLibrary.simpleMessage(
      "Please enter your registered email address.",
    ),
    "lbl_enter_title": MessageLookupByLibrary.simpleMessage("Enter title"),
    "lbl_enter_your_reason": MessageLookupByLibrary.simpleMessage(
      "Enter your reason",
    ),
    "lbl_error": MessageLookupByLibrary.simpleMessage("Error"),
    "lbl_error_loading_data": MessageLookupByLibrary.simpleMessage(
      "Error loading data",
    ),
    "lbl_error_phone_dialer": MessageLookupByLibrary.simpleMessage(
      "Could not launch phone dialer",
    ),
    "lbl_error_phone_dialer_failed": MessageLookupByLibrary.simpleMessage(
      "Failed to launch phone dialer",
    ),
    "lbl_error_whatsapp": MessageLookupByLibrary.simpleMessage(
      "Could not launch WhatsApp",
    ),
    "lbl_error_whatsapp_failed": MessageLookupByLibrary.simpleMessage(
      "Failed to launch WhatsApp",
    ),
    "lbl_exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "lbl_exit_app": MessageLookupByLibrary.simpleMessage("Exit App"),
    "lbl_exit_app_message": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to exit the app?",
    ),
    "lbl_failed": MessageLookupByLibrary.simpleMessage("Failed"),
    "lbl_failed_to_create_business": MessageLookupByLibrary.simpleMessage(
      "Failed to create business. Please try again.",
    ),
    "lbl_failed_to_delete_business": MessageLookupByLibrary.simpleMessage(
      "Failed to delete business. Please try again.",
    ),
    "lbl_failed_to_fetch_district": MessageLookupByLibrary.simpleMessage(
      "Failed to fetch district data",
    ),
    "lbl_failed_to_fetch_sub_district": MessageLookupByLibrary.simpleMessage(
      "Failed to fetch sub-district data",
    ),
    "lbl_failed_to_fetch_village": MessageLookupByLibrary.simpleMessage(
      "Failed to fetch village data",
    ),
    "lbl_failed_to_find_your_email": MessageLookupByLibrary.simpleMessage(
      "Failed to find your email. Please check and try again.",
    ),
    "lbl_failed_to_load_business_data": MessageLookupByLibrary.simpleMessage(
      "Failed to load business data",
    ),
    "lbl_failed_to_load_main_category": MessageLookupByLibrary.simpleMessage(
      "Failed to load main category",
    ),
    "lbl_failed_to_load_member_data": MessageLookupByLibrary.simpleMessage(
      "Failed to load member data",
    ),
    "lbl_failed_to_load_profile": MessageLookupByLibrary.simpleMessage(
      "Failed to load profile data",
    ),
    "lbl_failed_to_load_profile_completion":
        MessageLookupByLibrary.simpleMessage(
          "Failed to load profile completion data",
        ),
    "lbl_failed_to_load_register_village": MessageLookupByLibrary.simpleMessage(
      "Failed to load register village",
    ),
    "lbl_failed_to_load_sub_category": MessageLookupByLibrary.simpleMessage(
      "Failed to load sub category",
    ),
    "lbl_failed_to_load_user_profile": MessageLookupByLibrary.simpleMessage(
      "Failed to load user profile",
    ),
    "lbl_failed_to_pick_image": MessageLookupByLibrary.simpleMessage(
      "Failed to pick image",
    ),
    "lbl_failed_to_reset_password": MessageLookupByLibrary.simpleMessage(
      "Failed to reset password. Please try again.",
    ),
    "lbl_failed_to_sign_up": MessageLookupByLibrary.simpleMessage(
      "Failed to sign up. Please try again.",
    ),
    "lbl_failed_to_update_business": MessageLookupByLibrary.simpleMessage(
      "Failed to update business. Please try again.",
    ),
    "lbl_failed_to_update_profile": MessageLookupByLibrary.simpleMessage(
      "Failed to update profile",
    ),
    "lbl_failed_to_verify_otp": MessageLookupByLibrary.simpleMessage(
      "Failed to verify OTP",
    ),
    "lbl_family_information": MessageLookupByLibrary.simpleMessage(
      "Family Information",
    ),
    "lbl_father_name": MessageLookupByLibrary.simpleMessage("Father Name"),
    "lbl_father_name_guj": MessageLookupByLibrary.simpleMessage("પિતાનું નામ"),
    "lbl_female": MessageLookupByLibrary.simpleMessage("Female"),
    "lbl_fill_all_required_fields": MessageLookupByLibrary.simpleMessage(
      "Please fill all the required fields.",
    ),
    "lbl_filter": MessageLookupByLibrary.simpleMessage("Filter"),
    "lbl_forgot_password": MessageLookupByLibrary.simpleMessage(
      "Forgot Password",
    ),
    "lbl_gallery": MessageLookupByLibrary.simpleMessage("Gallery"),
    "lbl_gender": MessageLookupByLibrary.simpleMessage("Gender"),
    "lbl_gujarati_gu": MessageLookupByLibrary.simpleMessage("ગુજરાતી"),
    "lbl_have_account": MessageLookupByLibrary.simpleMessage(
      "Have an account?",
    ),
    "lbl_home": MessageLookupByLibrary.simpleMessage("Home"),
    "lbl_im_leaving_because": MessageLookupByLibrary.simpleMessage(
      "I’m leaving because...",
    ),
    "lbl_invalid_email_or_mobile": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid email or mobile number",
    ),
    "lbl_invalid_email_or_password": MessageLookupByLibrary.simpleMessage(
      "Invalid email or password",
    ),
    "lbl_invalid_request_type": MessageLookupByLibrary.simpleMessage(
      "Invalid Request type",
    ),
    "lbl_job_business": MessageLookupByLibrary.simpleMessage("Job / Business"),
    "lbl_kathiriya_parivar": MessageLookupByLibrary.simpleMessage(
      "Baravala Baval ",
    ),
    "lbl_kathiriya_parivar_surat": MessageLookupByLibrary.simpleMessage(
      "Baravala Baval",
    ),
    "lbl_language_settings": MessageLookupByLibrary.simpleMessage(
      "Language Settings",
    ),
    "lbl_latest": MessageLookupByLibrary.simpleMessage("Latest"),
    "lbl_listings": MessageLookupByLibrary.simpleMessage("listings"),
    "lbl_loading_categories": MessageLookupByLibrary.simpleMessage(
      "Loading Categories...",
    ),
    "lbl_login": MessageLookupByLibrary.simpleMessage("Login"),
    "lbl_login_failed": MessageLookupByLibrary.simpleMessage("Login Failed"),
    "lbl_login_failed_check_credentials": MessageLookupByLibrary.simpleMessage(
      "Login failed. Please check your credentials.",
    ),
    "lbl_login_to_your_account": MessageLookupByLibrary.simpleMessage(
      "Login to your account",
    ),
    "lbl_logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "lbl_logout_subtitle": MessageLookupByLibrary.simpleMessage(
      "oh no! You’re leaving...\nAre you sure you went to log out?",
    ),
    "lbl_logout_your_account_q": MessageLookupByLibrary.simpleMessage(
      "Logout of your account?",
    ),
    "lbl_main_category": MessageLookupByLibrary.simpleMessage("Main Category"),
    "lbl_male": MessageLookupByLibrary.simpleMessage("Male"),
    "lbl_members": MessageLookupByLibrary.simpleMessage("Members"),
    "lbl_mo": MessageLookupByLibrary.simpleMessage("Mo."),
    "lbl_mobile_no": MessageLookupByLibrary.simpleMessage("Mobile No"),
    "lbl_my_businesses": MessageLookupByLibrary.simpleMessage("My Business"),
    "lbl_name": MessageLookupByLibrary.simpleMessage("Name"),
    "lbl_name_guj": MessageLookupByLibrary.simpleMessage("નામ"),
    "lbl_network_error": MessageLookupByLibrary.simpleMessage(
      "Network error occurred. Please try again.",
    ),
    "lbl_new_password": MessageLookupByLibrary.simpleMessage("New Password"),
    "lbl_new_version_available_msg": MessageLookupByLibrary.simpleMessage(
      "A new version of the app is available. Please update to continue.",
    ),
    "lbl_no": MessageLookupByLibrary.simpleMessage("No"),
    "lbl_no_announcements_available": MessageLookupByLibrary.simpleMessage(
      "No Announcements Available",
    ),
    "lbl_no_announcements_subtitle": MessageLookupByLibrary.simpleMessage(
      "Tap the + button to create your first announcement.",
    ),
    "lbl_no_businesses_available": MessageLookupByLibrary.simpleMessage(
      "No businesses available",
    ),
    "lbl_no_businesses_found": MessageLookupByLibrary.simpleMessage(
      "No businesses found",
    ),
    "lbl_no_businesses_match_filters": MessageLookupByLibrary.simpleMessage(
      "No businesses match your filters",
    ),
    "lbl_no_businesses_subtitle": MessageLookupByLibrary.simpleMessage(
      "No business listings available at the moment.",
    ),
    "lbl_no_categories_available": MessageLookupByLibrary.simpleMessage(
      "No Categories Available",
    ),
    "lbl_no_data_available": MessageLookupByLibrary.simpleMessage(
      "No Data Available",
    ),
    "lbl_no_data_found": MessageLookupByLibrary.simpleMessage("No data found"),
    "lbl_no_internet_msg": MessageLookupByLibrary.simpleMessage(
      "No internet connection. Please check your network.",
    ),
    "lbl_no_members_match_filters": MessageLookupByLibrary.simpleMessage(
      "No members match your filters",
    ),
    "lbl_no_members_subtitle": MessageLookupByLibrary.simpleMessage(
      "No member records available in the directory.",
    ),
    "lbl_no_my_businesses_found": MessageLookupByLibrary.simpleMessage(
      "No business added yet",
    ),
    "lbl_no_my_businesses_subtitle": MessageLookupByLibrary.simpleMessage(
      "You haven\'t added any business information yet.",
    ),
    "lbl_no_pending_approvals": MessageLookupByLibrary.simpleMessage(
      "No Pending Approvals",
    ),
    "lbl_no_pending_businesses": MessageLookupByLibrary.simpleMessage(
      "No Pending Businesses",
    ),
    "lbl_no_search_results": MessageLookupByLibrary.simpleMessage(
      "No results found",
    ),
    "lbl_no_search_results_subtitle": MessageLookupByLibrary.simpleMessage(
      "Try searching with different keywords or clearing active filters.",
    ),
    "lbl_no_sub_categories_available": MessageLookupByLibrary.simpleMessage(
      "No Sub Categories Available",
    ),
    "lbl_no_villages_found": MessageLookupByLibrary.simpleMessage(
      "No villages found",
    ),
    "lbl_no_villages_subtitle": MessageLookupByLibrary.simpleMessage(
      "No village records match your search or filters.",
    ),
    "lbl_notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "lbl_open_external_hint": MessageLookupByLibrary.simpleMessage(
      "Open this page in your browser to view the full document.",
    ),
    "lbl_open_in_browser": MessageLookupByLibrary.simpleMessage(
      "Open in Browser",
    ),
    "lbl_options": MessageLookupByLibrary.simpleMessage("Options"),
    "lbl_other": MessageLookupByLibrary.simpleMessage("Other"),
    "lbl_page_unavailable": MessageLookupByLibrary.simpleMessage(
      "Page link is currently unavailable.",
    ),
    "lbl_password": MessageLookupByLibrary.simpleMessage("Password"),
    "lbl_passwords_do_not_match": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match.",
    ),
    "lbl_passwords_mismatch": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match",
    ),
    "lbl_past_events": MessageLookupByLibrary.simpleMessage("Past Events"),
    "lbl_pending_approval": MessageLookupByLibrary.simpleMessage(
      "Pending Approval",
    ),
    "lbl_people": MessageLookupByLibrary.simpleMessage("People"),
    "lbl_permission_required": MessageLookupByLibrary.simpleMessage(
      "Permission Required",
    ),
    "lbl_personal_information": MessageLookupByLibrary.simpleMessage(
      "Personal Information",
    ),
    "lbl_phone_number": MessageLookupByLibrary.simpleMessage("Phone Number"),
    "lbl_phone_number_must_be_10_digits": MessageLookupByLibrary.simpleMessage(
      "Phone number must be 10 digits",
    ),
    "lbl_please_enter_business_address": MessageLookupByLibrary.simpleMessage(
      "Please enter business address",
    ),
    "lbl_please_enter_business_name": MessageLookupByLibrary.simpleMessage(
      "Please enter business name",
    ),
    "lbl_please_enter_new_password": MessageLookupByLibrary.simpleMessage(
      "Please enter new password",
    ),
    "lbl_please_enter_phone_number": MessageLookupByLibrary.simpleMessage(
      "Please enter phone number",
    ),
    "lbl_please_enter_whatsapp_number": MessageLookupByLibrary.simpleMessage(
      "Please enter WhatsApp number",
    ),
    "lbl_please_select_a_district": MessageLookupByLibrary.simpleMessage(
      "Please select a district",
    ),
    "lbl_please_select_a_sub_district": MessageLookupByLibrary.simpleMessage(
      "Please select a sub-district",
    ),
    "lbl_please_select_a_village": MessageLookupByLibrary.simpleMessage(
      "Please select a village",
    ),
    "lbl_please_select_business_banner": MessageLookupByLibrary.simpleMessage(
      "Please select a business banner image",
    ),
    "lbl_please_select_image": MessageLookupByLibrary.simpleMessage(
      "Please select an image",
    ),
    "lbl_please_select_main_category": MessageLookupByLibrary.simpleMessage(
      "Please select a main category",
    ),
    "lbl_please_select_sub_category": MessageLookupByLibrary.simpleMessage(
      "Please select a sub category",
    ),
    "lbl_please_wait": MessageLookupByLibrary.simpleMessage("Please wait..."),
    "lbl_privacy_policy": MessageLookupByLibrary.simpleMessage(
      "Privacy Policy",
    ),
    "lbl_profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "lbl_profile_completed": MessageLookupByLibrary.simpleMessage(
      "Profile Completed",
    ),
    "lbl_profile_update_failed": MessageLookupByLibrary.simpleMessage(
      "Profile Update Failed",
    ),
    "lbl_reason_1": MessageLookupByLibrary.simpleMessage(
      "I’m using a different account",
    ),
    "lbl_reason_2": MessageLookupByLibrary.simpleMessage(
      "The app isn’t working properly",
    ),
    "lbl_reason_3": MessageLookupByLibrary.simpleMessage(
      "I’m worried about my privacy",
    ),
    "lbl_reason_4": MessageLookupByLibrary.simpleMessage("No one replies"),
    "lbl_recent_events": MessageLookupByLibrary.simpleMessage("Recent Events"),
    "lbl_register": MessageLookupByLibrary.simpleMessage("Register"),
    "lbl_rejection_reason": MessageLookupByLibrary.simpleMessage(
      "Rejection Reason",
    ),
    "lbl_relationship": MessageLookupByLibrary.simpleMessage("Relationship"),
    "lbl_request_cancelled": MessageLookupByLibrary.simpleMessage(
      "Request was cancelled.",
    ),
    "lbl_resend": MessageLookupByLibrary.simpleMessage("Resend "),
    "lbl_resent_in": MessageLookupByLibrary.simpleMessage("Resent in "),
    "lbl_reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "lbl_reset_failed": MessageLookupByLibrary.simpleMessage("Reset Failed"),
    "lbl_reset_password_otp_message": MessageLookupByLibrary.simpleMessage(
      "Enter Email to reset your password to get OTP.",
    ),
    "lbl_resident_address": MessageLookupByLibrary.simpleMessage(
      "Enter Resident Address",
    ),
    "lbl_sabhaya_parivar": MessageLookupByLibrary.simpleMessage(
      "Baravala Baval ",
    ),
    "lbl_sabhaya_parivar_surat": MessageLookupByLibrary.simpleMessage(
      "Baravala Baval",
    ),
    "lbl_search": MessageLookupByLibrary.simpleMessage("Search"),
    "lbl_search_business_or_service": MessageLookupByLibrary.simpleMessage(
      "Search business or service",
    ),
    "lbl_search_members_hint": MessageLookupByLibrary.simpleMessage(
      "Search by name, village, district...",
    ),
    "lbl_search_village_or_taluka": MessageLookupByLibrary.simpleMessage(
      "Search village or taluka",
    ),
    "lbl_see_more": MessageLookupByLibrary.simpleMessage("See More"),
    "lbl_select_date": MessageLookupByLibrary.simpleMessage("Select date"),
    "lbl_select_district": MessageLookupByLibrary.simpleMessage(
      "Select district",
    ),
    "lbl_select_gender": MessageLookupByLibrary.simpleMessage("Select Gender"),
    "lbl_select_language": MessageLookupByLibrary.simpleMessage(
      "Select Language",
    ),
    "lbl_select_main_category": MessageLookupByLibrary.simpleMessage(
      "Select Main Category",
    ),
    "lbl_select_main_category_first": MessageLookupByLibrary.simpleMessage(
      "Select Main Category First",
    ),
    "lbl_select_profile_picture": MessageLookupByLibrary.simpleMessage(
      "Select Profile Picture",
    ),
    "lbl_select_register_village": MessageLookupByLibrary.simpleMessage(
      "Select Register Village",
    ),
    "lbl_select_sub_category": MessageLookupByLibrary.simpleMessage(
      "Select Sub Category",
    ),
    "lbl_select_taluka": MessageLookupByLibrary.simpleMessage("Select taluka"),
    "lbl_select_village": MessageLookupByLibrary.simpleMessage(
      "Select village",
    ),
    "lbl_setting": MessageLookupByLibrary.simpleMessage("Settings"),
    "lbl_settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "lbl_something_went_wrong_deleting_account":
        MessageLookupByLibrary.simpleMessage(
          "Something went wrong while deleting account. Please try again.",
        ),
    "lbl_something_went_wrong_login": MessageLookupByLibrary.simpleMessage(
      "Something went wrong during login.",
    ),
    "lbl_something_went_wrong_resetting_password":
        MessageLookupByLibrary.simpleMessage(
          "Something went wrong while resetting password.",
        ),
    "lbl_something_went_wrong_try_again": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Please try again.",
    ),
    "lbl_something_went_wrong_try_later": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Please try again later.",
    ),
    "lbl_sorted_a_to_z": MessageLookupByLibrary.simpleMessage("Sorted A to Z"),
    "lbl_sorted_z_to_a": MessageLookupByLibrary.simpleMessage("Sorted Z to A"),
    "lbl_sorting": MessageLookupByLibrary.simpleMessage("Sorting"),
    "lbl_status_approved": MessageLookupByLibrary.simpleMessage("Approved"),
    "lbl_status_pending": MessageLookupByLibrary.simpleMessage("Pending"),
    "lbl_status_rejected": MessageLookupByLibrary.simpleMessage("Rejected"),
    "lbl_storage_permission_msg": MessageLookupByLibrary.simpleMessage(
      "Storage permission is required to select photos.",
    ),
    "lbl_sub_category": MessageLookupByLibrary.simpleMessage("Sub Category"),
    "lbl_sub_district_with_guj": MessageLookupByLibrary.simpleMessage(
      "Sub-District (તાલુકો)",
    ),
    "lbl_sub_division": MessageLookupByLibrary.simpleMessage("Sub Division"),
    "lbl_success": MessageLookupByLibrary.simpleMessage("Success"),
    "lbl_successful": MessageLookupByLibrary.simpleMessage("Succsessful"),
    "lbl_taluka": MessageLookupByLibrary.simpleMessage("taluka"),
    "lbl_taluka_title": MessageLookupByLibrary.simpleMessage("Taluka"),
    "lbl_tap_to_select_image": MessageLookupByLibrary.simpleMessage(
      "Tap to select image",
    ),
    "lbl_tap_to_upload_image": MessageLookupByLibrary.simpleMessage(
      "Tap to upload image",
    ),
    "lbl_terms_and_conditions": MessageLookupByLibrary.simpleMessage(
      "Terms & Conditions",
    ),
    "lbl_title": MessageLookupByLibrary.simpleMessage("Title"),
    "lbl_title_required": MessageLookupByLibrary.simpleMessage(
      "Title is required",
    ),
    "lbl_unable_to_send_otp": MessageLookupByLibrary.simpleMessage(
      "Unable to send OTP. Please try again later.",
    ),
    "lbl_unable_to_update_profile": MessageLookupByLibrary.simpleMessage(
      "Unable to update profile. Please try again.",
    ),
    "lbl_unexpected_error": MessageLookupByLibrary.simpleMessage(
      "An unexpected error occurred",
    ),
    "lbl_update": MessageLookupByLibrary.simpleMessage("Update"),
    "lbl_update_announcement": MessageLookupByLibrary.simpleMessage(
      "Update Announcement",
    ),
    "lbl_update_app": MessageLookupByLibrary.simpleMessage("Update App"),
    "lbl_update_available": MessageLookupByLibrary.simpleMessage(
      "Update Available",
    ),
    "lbl_update_business": MessageLookupByLibrary.simpleMessage(
      "Update Business",
    ),
    "lbl_update_profile": MessageLookupByLibrary.simpleMessage(
      "Update Profile",
    ),
    "lbl_user_approval": MessageLookupByLibrary.simpleMessage("User Approval"),
    "lbl_user_declined_success": MessageLookupByLibrary.simpleMessage(
      "User registration declined",
    ),
    "lbl_validation_error": MessageLookupByLibrary.simpleMessage(
      "Validation Error",
    ),
    "lbl_verification": MessageLookupByLibrary.simpleMessage("Verification"),
    "lbl_verification_message": MessageLookupByLibrary.simpleMessage(
      "We\'ve sent OTP to your email ",
    ),
    "lbl_verification_message2": MessageLookupByLibrary.simpleMessage(
      "Plese enter 4 digits code you receive.",
    ),
    "lbl_view_profile": MessageLookupByLibrary.simpleMessage("View Profile"),
    "lbl_vilage_with_guj": MessageLookupByLibrary.simpleMessage(
      "Village (ગામ)",
    ),
    "lbl_village": MessageLookupByLibrary.simpleMessage("Village"),
    "lbl_village_title": MessageLookupByLibrary.simpleMessage("Village"),
    "lbl_villages": MessageLookupByLibrary.simpleMessage("Villages"),
    "lbl_villages_title": MessageLookupByLibrary.simpleMessage(
      "Villages · ગામ",
    ),
    "lbl_volunteers": MessageLookupByLibrary.simpleMessage("Volunteers"),
    "lbl_welcome": MessageLookupByLibrary.simpleMessage("Welcome!"),
    "lbl_welfare": MessageLookupByLibrary.simpleMessage("Welfare "),
    "lbl_whatsapp_number": MessageLookupByLibrary.simpleMessage(
      "WhatsApp Number",
    ),
    "lbl_whatsapp_number_must_be_10_digits":
        MessageLookupByLibrary.simpleMessage(
          "WhatsApp number must be 10 digits",
        ),
    "lbl_yes": MessageLookupByLibrary.simpleMessage("Yes"),
    "lbl_yes_delete": MessageLookupByLibrary.simpleMessage("Yes, Delete"),
    "lbl_yes_logout": MessageLookupByLibrary.simpleMessage("Yes, Logout"),
    "loginFailed": MessageLookupByLibrary.simpleMessage(
      "Login failed. Please try again",
    ),
    "loginRedirect": MessageLookupByLibrary.simpleMessage(
      "Already have an account? ",
    ),
    "loginSuccess": MessageLookupByLibrary.simpleMessage("Login successful"),
    "nameLabel": MessageLookupByLibrary.simpleMessage("Name"),
    "newPasswordLabel": MessageLookupByLibrary.simpleMessage("New Password"),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "passwordLabel": MessageLookupByLibrary.simpleMessage("Enter password"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match",
    ),
    "passwordResetEmailSent": MessageLookupByLibrary.simpleMessage(
      "Password reset email sent",
    ),
    "passwordResetFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to send reset email",
    ),
    "passwordResetSuccess": MessageLookupByLibrary.simpleMessage(
      "Password reset successful",
    ),
    "phoneNumberLabel": MessageLookupByLibrary.simpleMessage("Phone Number"),
    "receiveTimeout": MessageLookupByLibrary.simpleMessage(
      "Data Reception Issue",
    ),
    "receiveTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Oops! We\'re having trouble receiving data right now. Please try again later.",
    ),
    "registerFailed": MessageLookupByLibrary.simpleMessage(
      "Registration failed. Please try again",
    ),
    "registerRedirect": MessageLookupByLibrary.simpleMessage(
      "Don\'t have an account? ",
    ),
    "registerSuccess": MessageLookupByLibrary.simpleMessage(
      "Registration successful",
    ),
    "resetPassword": MessageLookupByLibrary.simpleMessage("Reset Password"),
    "sendResetLinkButton": MessageLookupByLibrary.simpleMessage(
      "Send Reset Link",
    ),
    "sendTimeout": MessageLookupByLibrary.simpleMessage("Connection Timeout"),
    "sendTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Oops! It seems the connection timed out. Please check your internet connection and try again.",
    ),
    "signin": MessageLookupByLibrary.simpleMessage("Sign In"),
    "signup": MessageLookupByLibrary.simpleMessage("Sign Up"),
    "theme": MessageLookupByLibrary.simpleMessage("Theme Demo"),
    "title": MessageLookupByLibrary.simpleMessage("Hello"),
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown Error"),
    "unknownDesc": MessageLookupByLibrary.simpleMessage(
      "Oops! Something went wrong. Please try again later.",
    ),
    "verifyCode": MessageLookupByLibrary.simpleMessage("Verify Code"),
    "welcome": m0,
  };
}
