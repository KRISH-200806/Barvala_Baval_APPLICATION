// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Hello`
  String get title {
    return Intl.message('Hello', name: 'title', desc: '', args: []);
  }

  /// `Hello World in description`
  String get description {
    return Intl.message(
      'Hello World in description',
      name: 'description',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get email {
    return Intl.message('Email', name: 'email', desc: '', args: []);
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Enter email`
  String get emailLabel {
    return Intl.message('Enter email', name: 'emailLabel', desc: '', args: []);
  }

  /// `Enter password`
  String get passwordLabel {
    return Intl.message(
      'Enter password',
      name: 'passwordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get nameLabel {
    return Intl.message('Name', name: 'nameLabel', desc: '', args: []);
  }

  /// `Phone Number`
  String get phoneNumberLabel {
    return Intl.message(
      'Phone Number',
      name: 'phoneNumberLabel',
      desc: '',
      args: [],
    );
  }

  /// `New Password`
  String get newPasswordLabel {
    return Intl.message(
      'New Password',
      name: 'newPasswordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Confirm new password`
  String get confirmPasswordLabel {
    return Intl.message(
      'Confirm new password',
      name: 'confirmPasswordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Verification Code`
  String get codeLabel {
    return Intl.message(
      'Verification Code',
      name: 'codeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Sign In`
  String get signin {
    return Intl.message('Sign In', name: 'signin', desc: '', args: []);
  }

  /// `Sign Up`
  String get signup {
    return Intl.message('Sign Up', name: 'signup', desc: '', args: []);
  }

  /// `Error`
  String get error {
    return Intl.message('Error', name: 'error', desc: '', args: []);
  }

  /// `Send Reset Link`
  String get sendResetLinkButton {
    return Intl.message(
      'Send Reset Link',
      name: 'sendResetLinkButton',
      desc: '',
      args: [],
    );
  }

  /// `Verify Code`
  String get verifyCode {
    return Intl.message('Verify Code', name: 'verifyCode', desc: '', args: []);
  }

  /// `Reset Password`
  String get resetPassword {
    return Intl.message(
      'Reset Password',
      name: 'resetPassword',
      desc: '',
      args: [],
    );
  }

  /// `Forgot Password?`
  String get forgotPassword {
    return Intl.message(
      'Forgot Password?',
      name: 'forgotPassword',
      desc: '',
      args: [],
    );
  }

  /// `Don't have an account? `
  String get registerRedirect {
    return Intl.message(
      'Don\'t have an account? ',
      name: 'registerRedirect',
      desc: '',
      args: [],
    );
  }

  /// `Already have an account? `
  String get loginRedirect {
    return Intl.message(
      'Already have an account? ',
      name: 'loginRedirect',
      desc: '',
      args: [],
    );
  }

  /// `Forgot your password?`
  String get forgotPasswordRedirect {
    return Intl.message(
      'Forgot your password?',
      name: 'forgotPasswordRedirect',
      desc: '',
      args: [],
    );
  }

  /// `Login successful`
  String get loginSuccess {
    return Intl.message(
      'Login successful',
      name: 'loginSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Login failed. Please try again`
  String get loginFailed {
    return Intl.message(
      'Login failed. Please try again',
      name: 'loginFailed',
      desc: '',
      args: [],
    );
  }

  /// `Registration successful`
  String get registerSuccess {
    return Intl.message(
      'Registration successful',
      name: 'registerSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Registration failed. Please try again`
  String get registerFailed {
    return Intl.message(
      'Registration failed. Please try again',
      name: 'registerFailed',
      desc: '',
      args: [],
    );
  }

  /// `Password reset email sent`
  String get passwordResetEmailSent {
    return Intl.message(
      'Password reset email sent',
      name: 'passwordResetEmailSent',
      desc: '',
      args: [],
    );
  }

  /// `Failed to send reset email`
  String get passwordResetFailed {
    return Intl.message(
      'Failed to send reset email',
      name: 'passwordResetFailed',
      desc: '',
      args: [],
    );
  }

  /// `Password reset successful`
  String get passwordResetSuccess {
    return Intl.message(
      'Password reset successful',
      name: 'passwordResetSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get passwordMismatch {
    return Intl.message(
      'Passwords do not match',
      name: 'passwordMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Code verification successful`
  String get codeVerificationSuccess {
    return Intl.message(
      'Code verification successful',
      name: 'codeVerificationSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Code verification failed`
  String get codeVerificationFailed {
    return Intl.message(
      'Code verification failed',
      name: 'codeVerificationFailed',
      desc: '',
      args: [],
    );
  }

  /// `Please enter an email address`
  String get emptyEmail {
    return Intl.message(
      'Please enter an email address',
      name: 'emptyEmail',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid email address`
  String get invalidEmail {
    return Intl.message(
      'Please enter a valid email address',
      name: 'invalidEmail',
      desc: '',
      args: [],
    );
  }

  /// `Please enter password`
  String get emptyPassword {
    return Intl.message(
      'Please enter password',
      name: 'emptyPassword',
      desc: '',
      args: [],
    );
  }

  /// `Name should not be empty`
  String get emptyName {
    return Intl.message(
      'Name should not be empty',
      name: 'emptyName',
      desc: '',
      args: [],
    );
  }

  /// `Please enter phone number`
  String get emptyPhoneNumber {
    return Intl.message(
      'Please enter phone number',
      name: 'emptyPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Please enter confirm password`
  String get emptyConfirmPassword {
    return Intl.message(
      'Please enter confirm password',
      name: 'emptyConfirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Please enter verification code`
  String get emptyVerificationCode {
    return Intl.message(
      'Please enter verification code',
      name: 'emptyVerificationCode',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred. Please try again later`
  String get apiError {
    return Intl.message(
      'An error occurred. Please try again later',
      name: 'apiError',
      desc: '',
      args: [],
    );
  }

  /// `Oops! Something went wrong. Please try again later.`
  String get apiErrorDescription {
    return Intl.message(
      'Oops! Something went wrong. Please try again later.',
      name: 'apiErrorDescription',
      desc: '',
      args: [],
    );
  }

  /// `Theme Demo`
  String get theme {
    return Intl.message('Theme Demo', name: 'theme', desc: '', args: []);
  }

  /// `Connection Timeout`
  String get connectionTimeout {
    return Intl.message(
      'Connection Timeout',
      name: 'connectionTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Oops! It seems the connection timed out. Please check your internet connection and try again.`
  String get connectionTimeoutDesc {
    return Intl.message(
      'Oops! It seems the connection timed out. Please check your internet connection and try again.',
      name: 'connectionTimeoutDesc',
      desc: '',
      args: [],
    );
  }

  /// `Connection Timeout`
  String get sendTimeout {
    return Intl.message(
      'Connection Timeout',
      name: 'sendTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Oops! It seems the connection timed out. Please check your internet connection and try again.`
  String get sendTimeoutDesc {
    return Intl.message(
      'Oops! It seems the connection timed out. Please check your internet connection and try again.',
      name: 'sendTimeoutDesc',
      desc: '',
      args: [],
    );
  }

  /// `Data Reception Issue`
  String get receiveTimeout {
    return Intl.message(
      'Data Reception Issue',
      name: 'receiveTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Oops! We're having trouble receiving data right now. Please try again later.`
  String get receiveTimeoutDesc {
    return Intl.message(
      'Oops! We\'re having trouble receiving data right now. Please try again later.',
      name: 'receiveTimeoutDesc',
      desc: '',
      args: [],
    );
  }

  /// `Security Certificate Problem`
  String get badCertificate {
    return Intl.message(
      'Security Certificate Problem',
      name: 'badCertificate',
      desc: '',
      args: [],
    );
  }

  /// `Sorry, there's a problem with the security certificate. Please contact support for assistance.`
  String get badCertificateDesc {
    return Intl.message(
      'Sorry, there\'s a problem with the security certificate. Please contact support for assistance.',
      name: 'badCertificateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Unexpected Server Response`
  String get badResponse {
    return Intl.message(
      'Unexpected Server Response',
      name: 'badResponse',
      desc: '',
      args: [],
    );
  }

  /// `Oh no! We received an unexpected response from the server. Please try again later.`
  String get badResponseDesc {
    return Intl.message(
      'Oh no! We received an unexpected response from the server. Please try again later.',
      name: 'badResponseDesc',
      desc: '',
      args: [],
    );
  }

  /// `Request Cancelled`
  String get cancel {
    return Intl.message(
      'Request Cancelled',
      name: 'cancel',
      desc: '',
      args: [],
    );
  }

  /// `Your request has been cancelled. Please try again.`
  String get cancelDesc {
    return Intl.message(
      'Your request has been cancelled. Please try again.',
      name: 'cancelDesc',
      desc: '',
      args: [],
    );
  }

  /// `Connection Issue`
  String get connectionError {
    return Intl.message(
      'Connection Issue',
      name: 'connectionError',
      desc: '',
      args: [],
    );
  }

  /// `We're having trouble connecting to the server. Please check your internet connection and try again.`
  String get connectionErrorDesc {
    return Intl.message(
      'We\'re having trouble connecting to the server. Please check your internet connection and try again.',
      name: 'connectionErrorDesc',
      desc: '',
      args: [],
    );
  }

  /// `Unknown Error`
  String get unknown {
    return Intl.message('Unknown Error', name: 'unknown', desc: '', args: []);
  }

  /// `Oops! Something went wrong. Please try again later.`
  String get unknownDesc {
    return Intl.message(
      'Oops! Something went wrong. Please try again later.',
      name: 'unknownDesc',
      desc: '',
      args: [],
    );
  }

  /// `The request was successful.`
  String get code200 {
    return Intl.message(
      'The request was successful.',
      name: 'code200',
      desc: '',
      args: [],
    );
  }

  /// `A new resource was created successfully.`
  String get code201 {
    return Intl.message(
      'A new resource was created successfully.',
      name: 'code201',
      desc: '',
      args: [],
    );
  }

  /// `The request was accepted for processing, but the processing has not been completed.`
  String get code202 {
    return Intl.message(
      'The request was accepted for processing, but the processing has not been completed.',
      name: 'code202',
      desc: '',
      args: [],
    );
  }

  /// `The resource has been permanently moved to a new location.`
  String get code301 {
    return Intl.message(
      'The resource has been permanently moved to a new location.',
      name: 'code301',
      desc: '',
      args: [],
    );
  }

  /// `The resource has been temporarily moved to a new location.`
  String get code302 {
    return Intl.message(
      'The resource has been temporarily moved to a new location.',
      name: 'code302',
      desc: '',
      args: [],
    );
  }

  /// `The resource has not been modified since the last request.`
  String get code304 {
    return Intl.message(
      'The resource has not been modified since the last request.',
      name: 'code304',
      desc: '',
      args: [],
    );
  }

  /// `The server could not understand the request due to malformed syntax.`
  String get code400 {
    return Intl.message(
      'The server could not understand the request due to malformed syntax.',
      name: 'code400',
      desc: '',
      args: [],
    );
  }

  /// `The request requires user authentication.`
  String get code401 {
    return Intl.message(
      'The request requires user authentication.',
      name: 'code401',
      desc: '',
      args: [],
    );
  }

  /// `The server understood the request, but refuses to fulfill it.`
  String get code403 {
    return Intl.message(
      'The server understood the request, but refuses to fulfill it.',
      name: 'code403',
      desc: '',
      args: [],
    );
  }

  /// `The requested resource could not be found.`
  String get code404 {
    return Intl.message(
      'The requested resource could not be found.',
      name: 'code404',
      desc: '',
      args: [],
    );
  }

  /// `The method specified in the request is not allowed for the requested resource.`
  String get code405 {
    return Intl.message(
      'The method specified in the request is not allowed for the requested resource.',
      name: 'code405',
      desc: '',
      args: [],
    );
  }

  /// `The request could not be completed due to a conflict with the current state of the resource.`
  String get code409 {
    return Intl.message(
      'The request could not be completed due to a conflict with the current state of the resource.',
      name: 'code409',
      desc: '',
      args: [],
    );
  }

  /// `The server encountered an unexpected condition which prevented it from fulfilling the request.`
  String get code500 {
    return Intl.message(
      'The server encountered an unexpected condition which prevented it from fulfilling the request.',
      name: 'code500',
      desc: '',
      args: [],
    );
  }

  /// `The server is currently unable to handle the request.`
  String get code503 {
    return Intl.message(
      'The server is currently unable to handle the request.',
      name: 'code503',
      desc: '',
      args: [],
    );
  }

  /// `Welcome {name}`
  String welcome(String name) {
    return Intl.message(
      'Welcome $name',
      name: 'welcome',
      desc: '',
      args: [name],
    );
  }

  /// `Login`
  String get lbl_login {
    return Intl.message('Login', name: 'lbl_login', desc: '', args: []);
  }

  /// `Email`
  String get lbl_email {
    return Intl.message('Email', name: 'lbl_email', desc: '', args: []);
  }

  /// `Login to your account`
  String get lbl_login_to_your_account {
    return Intl.message(
      'Login to your account',
      name: 'lbl_login_to_your_account',
      desc: '',
      args: [],
    );
  }

  /// `Baravala Baval`
  String get lbl_kathiriya_parivar_surat {
    return Intl.message(
      'Baravala Baval',
      name: 'lbl_kathiriya_parivar_surat',
      desc: '',
      args: [],
    );
  }

  /// `Baravala Baval`
  String get lbl_sabhaya_parivar_surat {
    return Intl.message(
      'Baravala Baval',
      name: 'lbl_sabhaya_parivar_surat',
      desc: '',
      args: [],
    );
  }

  /// `Email or Mobile`
  String get lbl_email_or_mobile {
    return Intl.message(
      'Email or Mobile',
      name: 'lbl_email_or_mobile',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get lbl_password {
    return Intl.message('Password', name: 'lbl_password', desc: '', args: []);
  }

  /// `Succsessful`
  String get lbl_successful {
    return Intl.message(
      'Succsessful',
      name: 'lbl_successful',
      desc: '',
      args: [],
    );
  }

  /// `Please enter new password`
  String get lbl_please_enter_new_password {
    return Intl.message(
      'Please enter new password',
      name: 'lbl_please_enter_new_password',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Password`
  String get lbl_confirm_password {
    return Intl.message(
      'Confirm Password',
      name: 'lbl_confirm_password',
      desc: '',
      args: [],
    );
  }

  /// `Create your account`
  String get lbl_create_your_account {
    return Intl.message(
      'Create your account',
      name: 'lbl_create_your_account',
      desc: '',
      args: [],
    );
  }

  /// `Please enter email or mobile number`
  String get lbl_empty_email_or_mobile {
    return Intl.message(
      'Please enter email or mobile number',
      name: 'lbl_empty_email_or_mobile',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid email or mobile number`
  String get lbl_invalid_email_or_mobile {
    return Intl.message(
      'Please enter a valid email or mobile number',
      name: 'lbl_invalid_email_or_mobile',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get lbl_name {
    return Intl.message('Name', name: 'lbl_name', desc: '', args: []);
  }

  /// `નામ`
  String get lbl_name_guj {
    return Intl.message('નામ', name: 'lbl_name_guj', desc: '', args: []);
  }

  /// `Father Name`
  String get lbl_father_name {
    return Intl.message(
      'Father Name',
      name: 'lbl_father_name',
      desc: '',
      args: [],
    );
  }

  /// `પિતાનું નામ`
  String get lbl_father_name_guj {
    return Intl.message(
      'પિતાનું નામ',
      name: 'lbl_father_name_guj',
      desc: '',
      args: [],
    );
  }

  /// `District (જિલ્લો)`
  String get lbl_district_with_guj {
    return Intl.message(
      'District (જિલ્લો)',
      name: 'lbl_district_with_guj',
      desc: '',
      args: [],
    );
  }

  /// `Sub-District (તાલુકો)`
  String get lbl_sub_district_with_guj {
    return Intl.message(
      'Sub-District (તાલુકો)',
      name: 'lbl_sub_district_with_guj',
      desc: '',
      args: [],
    );
  }

  /// `Village (ગામ)`
  String get lbl_vilage_with_guj {
    return Intl.message(
      'Village (ગામ)',
      name: 'lbl_vilage_with_guj',
      desc: '',
      args: [],
    );
  }

  /// `Mobile No`
  String get lbl_mobile_no {
    return Intl.message('Mobile No', name: 'lbl_mobile_no', desc: '', args: []);
  }

  /// `Register`
  String get lbl_register {
    return Intl.message('Register', name: 'lbl_register', desc: '', args: []);
  }

  /// `Have an account?`
  String get lbl_have_account {
    return Intl.message(
      'Have an account?',
      name: 'lbl_have_account',
      desc: '',
      args: [],
    );
  }

  /// `Don’t have an account?`
  String get lbl_dont_have_account {
    return Intl.message(
      'Don’t have an account?',
      name: 'lbl_dont_have_account',
      desc: '',
      args: [],
    );
  }

  /// `Please select a district`
  String get lbl_please_select_a_district {
    return Intl.message(
      'Please select a district',
      name: 'lbl_please_select_a_district',
      desc: '',
      args: [],
    );
  }

  /// `Please select a sub-district`
  String get lbl_please_select_a_sub_district {
    return Intl.message(
      'Please select a sub-district',
      name: 'lbl_please_select_a_sub_district',
      desc: '',
      args: [],
    );
  }

  /// `Please select a village`
  String get lbl_please_select_a_village {
    return Intl.message(
      'Please select a village',
      name: 'lbl_please_select_a_village',
      desc: '',
      args: [],
    );
  }

  /// `Forgot Password`
  String get lbl_forgot_password {
    return Intl.message(
      'Forgot Password',
      name: 'lbl_forgot_password',
      desc: '',
      args: [],
    );
  }

  /// `Enter Email to reset your password to get OTP.`
  String get lbl_reset_password_otp_message {
    return Intl.message(
      'Enter Email to reset your password to get OTP.',
      name: 'lbl_reset_password_otp_message',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get lbl_continue {
    return Intl.message('Continue', name: 'lbl_continue', desc: '', args: []);
  }

  /// `Verification`
  String get lbl_verification {
    return Intl.message(
      'Verification',
      name: 'lbl_verification',
      desc: '',
      args: [],
    );
  }

  /// `We've sent OTP to your email `
  String get lbl_verification_message {
    return Intl.message(
      'We\'ve sent OTP to your email ',
      name: 'lbl_verification_message',
      desc: '',
      args: [],
    );
  }

  /// `Plese enter 4 digits code you receive.`
  String get lbl_verification_message2 {
    return Intl.message(
      'Plese enter 4 digits code you receive.',
      name: 'lbl_verification_message2',
      desc: '',
      args: [],
    );
  }

  /// `Didn't receive code?`
  String get lbl_didnt_receive_code {
    return Intl.message(
      'Didn\'t receive code?',
      name: 'lbl_didnt_receive_code',
      desc: '',
      args: [],
    );
  }

  /// `Resent in `
  String get lbl_resent_in {
    return Intl.message(
      'Resent in ',
      name: 'lbl_resent_in',
      desc: '',
      args: [],
    );
  }

  /// `Resend `
  String get lbl_resend {
    return Intl.message('Resend ', name: 'lbl_resend', desc: '', args: []);
  }

  /// `Create New Password `
  String get lbl_create_new_password {
    return Intl.message(
      'Create New Password ',
      name: 'lbl_create_new_password',
      desc: '',
      args: [],
    );
  }

  /// `Create new password for your account `
  String get lbl_create_new_password_message {
    return Intl.message(
      'Create new password for your account ',
      name: 'lbl_create_new_password_message',
      desc: '',
      args: [],
    );
  }

  /// `New Password`
  String get lbl_new_password {
    return Intl.message(
      'New Password',
      name: 'lbl_new_password',
      desc: '',
      args: [],
    );
  }

  /// `Confirm new password`
  String get lbl_confirm_new_password {
    return Intl.message(
      'Confirm new password',
      name: 'lbl_confirm_new_password',
      desc: '',
      args: [],
    );
  }

  /// `Welcome!`
  String get lbl_welcome {
    return Intl.message('Welcome!', name: 'lbl_welcome', desc: '', args: []);
  }

  /// `Profile Completed`
  String get lbl_profile_completed {
    return Intl.message(
      'Profile Completed',
      name: 'lbl_profile_completed',
      desc: '',
      args: [],
    );
  }

  /// `View Profile`
  String get lbl_view_profile {
    return Intl.message(
      'View Profile',
      name: 'lbl_view_profile',
      desc: '',
      args: [],
    );
  }

  /// `Baravala Baval `
  String get lbl_kathiriya_parivar {
    return Intl.message(
      'Baravala Baval ',
      name: 'lbl_kathiriya_parivar',
      desc: '',
      args: [],
    );
  }

  /// `Baravala Baval `
  String get lbl_sabhaya_parivar {
    return Intl.message(
      'Baravala Baval ',
      name: 'lbl_sabhaya_parivar',
      desc: '',
      args: [],
    );
  }

  /// `Welfare `
  String get lbl_welfare {
    return Intl.message('Welfare ', name: 'lbl_welfare', desc: '', args: []);
  }

  /// `Volunteers`
  String get lbl_volunteers {
    return Intl.message(
      'Volunteers',
      name: 'lbl_volunteers',
      desc: '',
      args: [],
    );
  }

  /// `Businesses`
  String get lbl_businesses {
    return Intl.message(
      'Businesses',
      name: 'lbl_businesses',
      desc: '',
      args: [],
    );
  }

  /// `See More`
  String get lbl_see_more {
    return Intl.message('See More', name: 'lbl_see_more', desc: '', args: []);
  }

  /// `Recent Events`
  String get lbl_recent_events {
    return Intl.message(
      'Recent Events',
      name: 'lbl_recent_events',
      desc: '',
      args: [],
    );
  }

  /// `Announcements`
  String get lbl_announcements {
    return Intl.message(
      'Announcements',
      name: 'lbl_announcements',
      desc: '',
      args: [],
    );
  }

  /// `Search`
  String get lbl_search {
    return Intl.message('Search', name: 'lbl_search', desc: '', args: []);
  }

  /// `Home`
  String get lbl_home {
    return Intl.message('Home', name: 'lbl_home', desc: '', args: []);
  }

  /// `Profile`
  String get lbl_profile {
    return Intl.message('Profile', name: 'lbl_profile', desc: '', args: []);
  }

  /// `Settings`
  String get lbl_setting {
    return Intl.message('Settings', name: 'lbl_setting', desc: '', args: []);
  }

  /// `Language Settings`
  String get lbl_language_settings {
    return Intl.message(
      'Language Settings',
      name: 'lbl_language_settings',
      desc: '',
      args: [],
    );
  }

  /// `Select Language`
  String get lbl_select_language {
    return Intl.message(
      'Select Language',
      name: 'lbl_select_language',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get lbl_privacy_policy {
    return Intl.message(
      'Privacy Policy',
      name: 'lbl_privacy_policy',
      desc: '',
      args: [],
    );
  }

  /// `Delete Account`
  String get lbl_delete_account {
    return Intl.message(
      'Delete Account',
      name: 'lbl_delete_account',
      desc: '',
      args: [],
    );
  }

  /// `Delete this account?`
  String get lbl_delete_this_account {
    return Intl.message(
      'Delete this account?',
      name: 'lbl_delete_this_account',
      desc: '',
      args: [],
    );
  }

  /// `Deleting your account will remove all of your information from our database.`
  String get lbl_delete_this_account_subtitle {
    return Intl.message(
      'Deleting your account will remove all of your information from our database.',
      name: 'lbl_delete_this_account_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `Logout`
  String get lbl_logout {
    return Intl.message('Logout', name: 'lbl_logout', desc: '', args: []);
  }

  /// `Coming Soon`
  String get lbl_coming_soon {
    return Intl.message(
      'Coming Soon',
      name: 'lbl_coming_soon',
      desc: '',
      args: [],
    );
  }

  /// `ગુજરાતી`
  String get lbl_gujarati_gu {
    return Intl.message('ગુજરાતી', name: 'lbl_gujarati_gu', desc: '', args: []);
  }

  /// `English`
  String get lbl_english {
    return Intl.message('English', name: 'lbl_english', desc: '', args: []);
  }

  /// `I’m using a different account`
  String get lbl_reason_1 {
    return Intl.message(
      'I’m using a different account',
      name: 'lbl_reason_1',
      desc: '',
      args: [],
    );
  }

  /// `The app isn’t working properly`
  String get lbl_reason_2 {
    return Intl.message(
      'The app isn’t working properly',
      name: 'lbl_reason_2',
      desc: '',
      args: [],
    );
  }

  /// `I’m worried about my privacy`
  String get lbl_reason_3 {
    return Intl.message(
      'I’m worried about my privacy',
      name: 'lbl_reason_3',
      desc: '',
      args: [],
    );
  }

  /// `No one replies`
  String get lbl_reason_4 {
    return Intl.message(
      'No one replies',
      name: 'lbl_reason_4',
      desc: '',
      args: [],
    );
  }

  /// `I’m leaving because...`
  String get lbl_im_leaving_because {
    return Intl.message(
      'I’m leaving because...',
      name: 'lbl_im_leaving_because',
      desc: '',
      args: [],
    );
  }

  /// `Other`
  String get lbl_other {
    return Intl.message('Other', name: 'lbl_other', desc: '', args: []);
  }

  /// `Yes`
  String get lbl_yes {
    return Intl.message('Yes', name: 'lbl_yes', desc: '', args: []);
  }

  /// `No`
  String get lbl_no {
    return Intl.message('No', name: 'lbl_no', desc: '', args: []);
  }

  /// `Logout of your account?`
  String get lbl_logout_your_account_q {
    return Intl.message(
      'Logout of your account?',
      name: 'lbl_logout_your_account_q',
      desc: '',
      args: [],
    );
  }

  /// `Enter your reason`
  String get lbl_enter_your_reason {
    return Intl.message(
      'Enter your reason',
      name: 'lbl_enter_your_reason',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get lbl_cancel {
    return Intl.message('Cancel', name: 'lbl_cancel', desc: '', args: []);
  }

  /// `Yes, Delete`
  String get lbl_yes_delete {
    return Intl.message(
      'Yes, Delete',
      name: 'lbl_yes_delete',
      desc: '',
      args: [],
    );
  }

  /// `Yes, Logout`
  String get lbl_yes_logout {
    return Intl.message(
      'Yes, Logout',
      name: 'lbl_yes_logout',
      desc: '',
      args: [],
    );
  }

  /// `oh no! You’re leaving...\nAre you sure you went to log out?`
  String get lbl_logout_subtitle {
    return Intl.message(
      'oh no! You’re leaving...\nAre you sure you went to log out?',
      name: 'lbl_logout_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `Past Events`
  String get lbl_past_events {
    return Intl.message(
      'Past Events',
      name: 'lbl_past_events',
      desc: '',
      args: [],
    );
  }

  /// `Personal Information`
  String get lbl_personal_information {
    return Intl.message(
      'Personal Information',
      name: 'lbl_personal_information',
      desc: '',
      args: [],
    );
  }

  /// `Age`
  String get lbl_age {
    return Intl.message('Age', name: 'lbl_age', desc: '', args: []);
  }

  /// `Enter Blood Group`
  String get lbl_blood_group {
    return Intl.message(
      'Enter Blood Group',
      name: 'lbl_blood_group',
      desc: '',
      args: [],
    );
  }

  /// `Business`
  String get lbl_business {
    return Intl.message('Business', name: 'lbl_business', desc: '', args: []);
  }

  /// `Sub Division`
  String get lbl_sub_division {
    return Intl.message(
      'Sub Division',
      name: 'lbl_sub_division',
      desc: '',
      args: [],
    );
  }

  /// `Enter Education`
  String get lbl_add_education {
    return Intl.message(
      'Enter Education',
      name: 'lbl_add_education',
      desc: '',
      args: [],
    );
  }

  /// `Education`
  String get lbl_education {
    return Intl.message('Education', name: 'lbl_education', desc: '', args: []);
  }

  /// `District`
  String get lbl_district {
    return Intl.message('District', name: 'lbl_district', desc: '', args: []);
  }

  /// `Family Information`
  String get lbl_family_information {
    return Intl.message(
      'Family Information',
      name: 'lbl_family_information',
      desc: '',
      args: [],
    );
  }

  /// `Relationship`
  String get lbl_relationship {
    return Intl.message(
      'Relationship',
      name: 'lbl_relationship',
      desc: '',
      args: [],
    );
  }

  /// `Mo.`
  String get lbl_mo {
    return Intl.message('Mo.', name: 'lbl_mo', desc: '', args: []);
  }

  /// `My Business`
  String get lbl_my_businesses {
    return Intl.message(
      'My Business',
      name: 'lbl_my_businesses',
      desc: '',
      args: [],
    );
  }

  /// `Apply`
  String get lbl_apply {
    return Intl.message('Apply', name: 'lbl_apply', desc: '', args: []);
  }

  /// `Reset`
  String get lbl_reset {
    return Intl.message('Reset', name: 'lbl_reset', desc: '', args: []);
  }

  /// `Add Business`
  String get lbl_add_business {
    return Intl.message(
      'Add Business',
      name: 'lbl_add_business',
      desc: '',
      args: [],
    );
  }

  /// `Update Business`
  String get lbl_update_business {
    return Intl.message(
      'Update Business',
      name: 'lbl_update_business',
      desc: '',
      args: [],
    );
  }

  /// `Update Profile`
  String get lbl_update_profile {
    return Intl.message(
      'Update Profile',
      name: 'lbl_update_profile',
      desc: '',
      args: [],
    );
  }

  /// `Update`
  String get lbl_update {
    return Intl.message('Update', name: 'lbl_update', desc: '', args: []);
  }

  /// `Select Gender`
  String get lbl_select_gender {
    return Intl.message(
      'Select Gender',
      name: 'lbl_select_gender',
      desc: '',
      args: [],
    );
  }

  /// `Gender`
  String get lbl_gender {
    return Intl.message('Gender', name: 'lbl_gender', desc: '', args: []);
  }

  /// `Male`
  String get lbl_male {
    return Intl.message('Male', name: 'lbl_male', desc: '', args: []);
  }

  /// `Female`
  String get lbl_female {
    return Intl.message('Female', name: 'lbl_female', desc: '', args: []);
  }

  /// `Enter Resident Address`
  String get lbl_resident_address {
    return Intl.message(
      'Enter Resident Address',
      name: 'lbl_resident_address',
      desc: '',
      args: [],
    );
  }

  /// `Select Date Of Birth`
  String get lbl_date_of_birth {
    return Intl.message(
      'Select Date Of Birth',
      name: 'lbl_date_of_birth',
      desc: '',
      args: [],
    );
  }

  /// `Village`
  String get lbl_village {
    return Intl.message('Village', name: 'lbl_village', desc: '', args: []);
  }

  /// `Job / Business`
  String get lbl_job_business {
    return Intl.message(
      'Job / Business',
      name: 'lbl_job_business',
      desc: '',
      args: [],
    );
  }

  /// `All Members`
  String get lbl_all_members {
    return Intl.message(
      'All Members',
      name: 'lbl_all_members',
      desc: '',
      args: [],
    );
  }

  /// `Filter`
  String get lbl_filter {
    return Intl.message('Filter', name: 'lbl_filter', desc: '', args: []);
  }

  /// `No data found`
  String get lbl_no_data_found {
    return Intl.message(
      'No data found',
      name: 'lbl_no_data_found',
      desc: '',
      args: [],
    );
  }

  /// `No businesses match your filters`
  String get lbl_no_businesses_match_filters {
    return Intl.message(
      'No businesses match your filters',
      name: 'lbl_no_businesses_match_filters',
      desc: '',
      args: [],
    );
  }

  /// `No members match your filters`
  String get lbl_no_members_match_filters {
    return Intl.message(
      'No members match your filters',
      name: 'lbl_no_members_match_filters',
      desc: '',
      args: [],
    );
  }

  /// `No Data Available`
  String get lbl_no_data_available {
    return Intl.message(
      'No Data Available',
      name: 'lbl_no_data_available',
      desc: '',
      args: [],
    );
  }

  /// `Select Profile Picture`
  String get lbl_select_profile_picture {
    return Intl.message(
      'Select Profile Picture',
      name: 'lbl_select_profile_picture',
      desc: '',
      args: [],
    );
  }

  /// `Camera`
  String get lbl_camera {
    return Intl.message('Camera', name: 'lbl_camera', desc: '', args: []);
  }

  /// `Gallery`
  String get lbl_gallery {
    return Intl.message('Gallery', name: 'lbl_gallery', desc: '', args: []);
  }

  /// `Permission Required`
  String get lbl_permission_required {
    return Intl.message(
      'Permission Required',
      name: 'lbl_permission_required',
      desc: '',
      args: [],
    );
  }

  /// `Camera permission is required to take photos.`
  String get lbl_camera_permission_msg {
    return Intl.message(
      'Camera permission is required to take photos.',
      name: 'lbl_camera_permission_msg',
      desc: '',
      args: [],
    );
  }

  /// `Storage permission is required to select photos.`
  String get lbl_storage_permission_msg {
    return Intl.message(
      'Storage permission is required to select photos.',
      name: 'lbl_storage_permission_msg',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get lbl_settings {
    return Intl.message('Settings', name: 'lbl_settings', desc: '', args: []);
  }

  /// `Error`
  String get lbl_error {
    return Intl.message('Error', name: 'lbl_error', desc: '', args: []);
  }

  /// `Failed to pick image`
  String get lbl_failed_to_pick_image {
    return Intl.message(
      'Failed to pick image',
      name: 'lbl_failed_to_pick_image',
      desc: '',
      args: [],
    );
  }

  /// `Failed to fetch district data`
  String get lbl_failed_to_fetch_district {
    return Intl.message(
      'Failed to fetch district data',
      name: 'lbl_failed_to_fetch_district',
      desc: '',
      args: [],
    );
  }

  /// `Failed to fetch sub-district data`
  String get lbl_failed_to_fetch_sub_district {
    return Intl.message(
      'Failed to fetch sub-district data',
      name: 'lbl_failed_to_fetch_sub_district',
      desc: '',
      args: [],
    );
  }

  /// `Failed to fetch village data`
  String get lbl_failed_to_fetch_village {
    return Intl.message(
      'Failed to fetch village data',
      name: 'lbl_failed_to_fetch_village',
      desc: '',
      args: [],
    );
  }

  /// `Login Failed`
  String get lbl_login_failed {
    return Intl.message(
      'Login Failed',
      name: 'lbl_login_failed',
      desc: '',
      args: [],
    );
  }

  /// `Invalid email or password`
  String get lbl_invalid_email_or_password {
    return Intl.message(
      'Invalid email or password',
      name: 'lbl_invalid_email_or_password',
      desc: '',
      args: [],
    );
  }

  /// `Pending Approval`
  String get lbl_pending_approval {
    return Intl.message(
      'Pending Approval',
      name: 'lbl_pending_approval',
      desc: '',
      args: [],
    );
  }

  /// `Something went wrong during login.`
  String get lbl_something_went_wrong_login {
    return Intl.message(
      'Something went wrong during login.',
      name: 'lbl_something_went_wrong_login',
      desc: '',
      args: [],
    );
  }

  /// `Login failed. Please check your credentials.`
  String get lbl_login_failed_check_credentials {
    return Intl.message(
      'Login failed. Please check your credentials.',
      name: 'lbl_login_failed_check_credentials',
      desc: '',
      args: [],
    );
  }

  /// `Connection timeout. Please check your internet connection.`
  String get lbl_connection_timeout_msg {
    return Intl.message(
      'Connection timeout. Please check your internet connection.',
      name: 'lbl_connection_timeout_msg',
      desc: '',
      args: [],
    );
  }

  /// `No internet connection. Please check your network.`
  String get lbl_no_internet_msg {
    return Intl.message(
      'No internet connection. Please check your network.',
      name: 'lbl_no_internet_msg',
      desc: '',
      args: [],
    );
  }

  /// `An unexpected error occurred`
  String get lbl_unexpected_error {
    return Intl.message(
      'An unexpected error occurred',
      name: 'lbl_unexpected_error',
      desc: '',
      args: [],
    );
  }

  /// `Something went wrong. Please try again later.`
  String get lbl_something_went_wrong_try_later {
    return Intl.message(
      'Something went wrong. Please try again later.',
      name: 'lbl_something_went_wrong_try_later',
      desc: '',
      args: [],
    );
  }

  /// `Please fill all the required fields.`
  String get lbl_fill_all_required_fields {
    return Intl.message(
      'Please fill all the required fields.',
      name: 'lbl_fill_all_required_fields',
      desc: '',
      args: [],
    );
  }

  /// `Validation Error`
  String get lbl_validation_error {
    return Intl.message(
      'Validation Error',
      name: 'lbl_validation_error',
      desc: '',
      args: [],
    );
  }

  /// `All fields are required`
  String get lbl_all_fields_required {
    return Intl.message(
      'All fields are required',
      name: 'lbl_all_fields_required',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match.`
  String get lbl_passwords_do_not_match {
    return Intl.message(
      'Passwords do not match.',
      name: 'lbl_passwords_do_not_match',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get lbl_passwords_mismatch {
    return Intl.message(
      'Passwords do not match',
      name: 'lbl_passwords_mismatch',
      desc: '',
      args: [],
    );
  }

  /// `Failed to sign up. Please try again.`
  String get lbl_failed_to_sign_up {
    return Intl.message(
      'Failed to sign up. Please try again.',
      name: 'lbl_failed_to_sign_up',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load profile data`
  String get lbl_failed_to_load_profile {
    return Intl.message(
      'Failed to load profile data',
      name: 'lbl_failed_to_load_profile',
      desc: '',
      args: [],
    );
  }

  /// `All fields are required. Please fill in all the fields.`
  String get lbl_all_fields_required_fill {
    return Intl.message(
      'All fields are required. Please fill in all the fields.',
      name: 'lbl_all_fields_required_fill',
      desc: '',
      args: [],
    );
  }

  /// `Profile Update Failed`
  String get lbl_profile_update_failed {
    return Intl.message(
      'Profile Update Failed',
      name: 'lbl_profile_update_failed',
      desc: '',
      args: [],
    );
  }

  /// `Unable to update profile. Please try again.`
  String get lbl_unable_to_update_profile {
    return Intl.message(
      'Unable to update profile. Please try again.',
      name: 'lbl_unable_to_update_profile',
      desc: '',
      args: [],
    );
  }

  /// `Failed to update profile`
  String get lbl_failed_to_update_profile {
    return Intl.message(
      'Failed to update profile',
      name: 'lbl_failed_to_update_profile',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your registered email address.`
  String get lbl_enter_registered_email {
    return Intl.message(
      'Please enter your registered email address.',
      name: 'lbl_enter_registered_email',
      desc: '',
      args: [],
    );
  }

  /// `Failed`
  String get lbl_failed {
    return Intl.message('Failed', name: 'lbl_failed', desc: '', args: []);
  }

  /// `Unable to send OTP. Please try again later.`
  String get lbl_unable_to_send_otp {
    return Intl.message(
      'Unable to send OTP. Please try again later.',
      name: 'lbl_unable_to_send_otp',
      desc: '',
      args: [],
    );
  }

  /// `Please enter both Email and OTP`
  String get lbl_enter_email_and_otp {
    return Intl.message(
      'Please enter both Email and OTP',
      name: 'lbl_enter_email_and_otp',
      desc: '',
      args: [],
    );
  }

  /// `Failed to verify OTP`
  String get lbl_failed_to_verify_otp {
    return Intl.message(
      'Failed to verify OTP',
      name: 'lbl_failed_to_verify_otp',
      desc: '',
      args: [],
    );
  }

  /// `Something went wrong. Please try again.`
  String get lbl_something_went_wrong_try_again {
    return Intl.message(
      'Something went wrong. Please try again.',
      name: 'lbl_something_went_wrong_try_again',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a new password.`
  String get lbl_enter_new_password {
    return Intl.message(
      'Please enter a new password.',
      name: 'lbl_enter_new_password',
      desc: '',
      args: [],
    );
  }

  /// `Reset Failed`
  String get lbl_reset_failed {
    return Intl.message(
      'Reset Failed',
      name: 'lbl_reset_failed',
      desc: '',
      args: [],
    );
  }

  /// `Something went wrong while resetting password.`
  String get lbl_something_went_wrong_resetting_password {
    return Intl.message(
      'Something went wrong while resetting password.',
      name: 'lbl_something_went_wrong_resetting_password',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load profile completion data`
  String get lbl_failed_to_load_profile_completion {
    return Intl.message(
      'Failed to load profile completion data',
      name: 'lbl_failed_to_load_profile_completion',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load user profile`
  String get lbl_failed_to_load_user_profile {
    return Intl.message(
      'Failed to load user profile',
      name: 'lbl_failed_to_load_user_profile',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load member data`
  String get lbl_failed_to_load_member_data {
    return Intl.message(
      'Failed to load member data',
      name: 'lbl_failed_to_load_member_data',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load business data`
  String get lbl_failed_to_load_business_data {
    return Intl.message(
      'Failed to load business data',
      name: 'lbl_failed_to_load_business_data',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load main category`
  String get lbl_failed_to_load_main_category {
    return Intl.message(
      'Failed to load main category',
      name: 'lbl_failed_to_load_main_category',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load sub category`
  String get lbl_failed_to_load_sub_category {
    return Intl.message(
      'Failed to load sub category',
      name: 'lbl_failed_to_load_sub_category',
      desc: '',
      args: [],
    );
  }

  /// `Invalid Request type`
  String get lbl_invalid_request_type {
    return Intl.message(
      'Invalid Request type',
      name: 'lbl_invalid_request_type',
      desc: '',
      args: [],
    );
  }

  /// `Network error occurred. Please try again.`
  String get lbl_network_error {
    return Intl.message(
      'Network error occurred. Please try again.',
      name: 'lbl_network_error',
      desc: '',
      args: [],
    );
  }

  /// `Request was cancelled.`
  String get lbl_request_cancelled {
    return Intl.message(
      'Request was cancelled.',
      name: 'lbl_request_cancelled',
      desc: '',
      args: [],
    );
  }

  /// `Select Main Category`
  String get lbl_select_main_category {
    return Intl.message(
      'Select Main Category',
      name: 'lbl_select_main_category',
      desc: '',
      args: [],
    );
  }

  /// `Select Sub Category`
  String get lbl_select_sub_category {
    return Intl.message(
      'Select Sub Category',
      name: 'lbl_select_sub_category',
      desc: '',
      args: [],
    );
  }

  /// `No businesses found`
  String get lbl_no_businesses_found {
    return Intl.message(
      'No businesses found',
      name: 'lbl_no_businesses_found',
      desc: '',
      args: [],
    );
  }

  /// `No businesses available`
  String get lbl_no_businesses_available {
    return Intl.message(
      'No businesses available',
      name: 'lbl_no_businesses_available',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load register village`
  String get lbl_failed_to_load_register_village {
    return Intl.message(
      'Failed to load register village',
      name: 'lbl_failed_to_load_register_village',
      desc: '',
      args: [],
    );
  }

  /// `Select Register Village`
  String get lbl_select_register_village {
    return Intl.message(
      'Select Register Village',
      name: 'lbl_select_register_village',
      desc: '',
      args: [],
    );
  }

  /// `Business Name`
  String get lbl_business_name {
    return Intl.message(
      'Business Name',
      name: 'lbl_business_name',
      desc: '',
      args: [],
    );
  }

  /// `Business Address`
  String get lbl_business_address {
    return Intl.message(
      'Business Address',
      name: 'lbl_business_address',
      desc: '',
      args: [],
    );
  }

  /// `Phone Number`
  String get lbl_phone_number {
    return Intl.message(
      'Phone Number',
      name: 'lbl_phone_number',
      desc: '',
      args: [],
    );
  }

  /// `WhatsApp Number`
  String get lbl_whatsapp_number {
    return Intl.message(
      'WhatsApp Number',
      name: 'lbl_whatsapp_number',
      desc: '',
      args: [],
    );
  }

  /// `Main Category`
  String get lbl_main_category {
    return Intl.message(
      'Main Category',
      name: 'lbl_main_category',
      desc: '',
      args: [],
    );
  }

  /// `Sub Category`
  String get lbl_sub_category {
    return Intl.message(
      'Sub Category',
      name: 'lbl_sub_category',
      desc: '',
      args: [],
    );
  }

  /// `Create Business`
  String get lbl_create_business {
    return Intl.message(
      'Create Business',
      name: 'lbl_create_business',
      desc: '',
      args: [],
    );
  }

  /// `Loading Categories...`
  String get lbl_loading_categories {
    return Intl.message(
      'Loading Categories...',
      name: 'lbl_loading_categories',
      desc: '',
      args: [],
    );
  }

  /// `No Categories Available`
  String get lbl_no_categories_available {
    return Intl.message(
      'No Categories Available',
      name: 'lbl_no_categories_available',
      desc: '',
      args: [],
    );
  }

  /// `Select Main Category First`
  String get lbl_select_main_category_first {
    return Intl.message(
      'Select Main Category First',
      name: 'lbl_select_main_category_first',
      desc: '',
      args: [],
    );
  }

  /// `No Sub Categories Available`
  String get lbl_no_sub_categories_available {
    return Intl.message(
      'No Sub Categories Available',
      name: 'lbl_no_sub_categories_available',
      desc: '',
      args: [],
    );
  }

  /// `Please enter business name`
  String get lbl_please_enter_business_name {
    return Intl.message(
      'Please enter business name',
      name: 'lbl_please_enter_business_name',
      desc: '',
      args: [],
    );
  }

  /// `Please enter phone number`
  String get lbl_please_enter_phone_number {
    return Intl.message(
      'Please enter phone number',
      name: 'lbl_please_enter_phone_number',
      desc: '',
      args: [],
    );
  }

  /// `Phone number must be 10 digits`
  String get lbl_phone_number_must_be_10_digits {
    return Intl.message(
      'Phone number must be 10 digits',
      name: 'lbl_phone_number_must_be_10_digits',
      desc: '',
      args: [],
    );
  }

  /// `WhatsApp number must be 10 digits`
  String get lbl_whatsapp_number_must_be_10_digits {
    return Intl.message(
      'WhatsApp number must be 10 digits',
      name: 'lbl_whatsapp_number_must_be_10_digits',
      desc: '',
      args: [],
    );
  }

  /// `Please select a main category`
  String get lbl_please_select_main_category {
    return Intl.message(
      'Please select a main category',
      name: 'lbl_please_select_main_category',
      desc: '',
      args: [],
    );
  }

  /// `Business saved successfully`
  String get lbl_business_saved_successfully {
    return Intl.message(
      'Business saved successfully',
      name: 'lbl_business_saved_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Success`
  String get lbl_success {
    return Intl.message('Success', name: 'lbl_success', desc: '', args: []);
  }

  /// `Add Business Banner`
  String get lbl_add_business_banner {
    return Intl.message(
      'Add Business Banner',
      name: 'lbl_add_business_banner',
      desc: '',
      args: [],
    );
  }

  /// `Tap to upload image`
  String get lbl_tap_to_upload_image {
    return Intl.message(
      'Tap to upload image',
      name: 'lbl_tap_to_upload_image',
      desc: '',
      args: [],
    );
  }

  /// `Options`
  String get lbl_options {
    return Intl.message('Options', name: 'lbl_options', desc: '', args: []);
  }

  /// `Edit Business`
  String get lbl_edit_business {
    return Intl.message(
      'Edit Business',
      name: 'lbl_edit_business',
      desc: '',
      args: [],
    );
  }

  /// `Delete Business`
  String get lbl_delete_business {
    return Intl.message(
      'Delete Business',
      name: 'lbl_delete_business',
      desc: '',
      args: [],
    );
  }

  /// `Rejection Reason`
  String get lbl_rejection_reason {
    return Intl.message(
      'Rejection Reason',
      name: 'lbl_rejection_reason',
      desc: '',
      args: [],
    );
  }

  /// `Please enter business address`
  String get lbl_please_enter_business_address {
    return Intl.message(
      'Please enter business address',
      name: 'lbl_please_enter_business_address',
      desc: '',
      args: [],
    );
  }

  /// `Please enter WhatsApp number`
  String get lbl_please_enter_whatsapp_number {
    return Intl.message(
      'Please enter WhatsApp number',
      name: 'lbl_please_enter_whatsapp_number',
      desc: '',
      args: [],
    );
  }

  /// `Please select a sub category`
  String get lbl_please_select_sub_category {
    return Intl.message(
      'Please select a sub category',
      name: 'lbl_please_select_sub_category',
      desc: '',
      args: [],
    );
  }

  /// `Please select a business banner image`
  String get lbl_please_select_business_banner {
    return Intl.message(
      'Please select a business banner image',
      name: 'lbl_please_select_business_banner',
      desc: '',
      args: [],
    );
  }

  /// `Failed to create business. Please try again.`
  String get lbl_failed_to_create_business {
    return Intl.message(
      'Failed to create business. Please try again.',
      name: 'lbl_failed_to_create_business',
      desc: '',
      args: [],
    );
  }

  /// `Failed to update business. Please try again.`
  String get lbl_failed_to_update_business {
    return Intl.message(
      'Failed to update business. Please try again.',
      name: 'lbl_failed_to_update_business',
      desc: '',
      args: [],
    );
  }

  /// `Failed to delete business. Please try again.`
  String get lbl_failed_to_delete_business {
    return Intl.message(
      'Failed to delete business. Please try again.',
      name: 'lbl_failed_to_delete_business',
      desc: '',
      args: [],
    );
  }

  /// `Error loading data`
  String get lbl_error_loading_data {
    return Intl.message(
      'Error loading data',
      name: 'lbl_error_loading_data',
      desc: '',
      args: [],
    );
  }

  /// `Approved`
  String get lbl_status_approved {
    return Intl.message(
      'Approved',
      name: 'lbl_status_approved',
      desc: '',
      args: [],
    );
  }

  /// `Rejected`
  String get lbl_status_rejected {
    return Intl.message(
      'Rejected',
      name: 'lbl_status_rejected',
      desc: '',
      args: [],
    );
  }

  /// `Pending`
  String get lbl_status_pending {
    return Intl.message(
      'Pending',
      name: 'lbl_status_pending',
      desc: '',
      args: [],
    );
  }

  /// `Could not launch phone dialer`
  String get lbl_error_phone_dialer {
    return Intl.message(
      'Could not launch phone dialer',
      name: 'lbl_error_phone_dialer',
      desc: '',
      args: [],
    );
  }

  /// `Failed to launch phone dialer`
  String get lbl_error_phone_dialer_failed {
    return Intl.message(
      'Failed to launch phone dialer',
      name: 'lbl_error_phone_dialer_failed',
      desc: '',
      args: [],
    );
  }

  /// `Could not launch WhatsApp`
  String get lbl_error_whatsapp {
    return Intl.message(
      'Could not launch WhatsApp',
      name: 'lbl_error_whatsapp',
      desc: '',
      args: [],
    );
  }

  /// `Failed to launch WhatsApp`
  String get lbl_error_whatsapp_failed {
    return Intl.message(
      'Failed to launch WhatsApp',
      name: 'lbl_error_whatsapp_failed',
      desc: '',
      args: [],
    );
  }

  /// `Exit App`
  String get lbl_exit_app {
    return Intl.message('Exit App', name: 'lbl_exit_app', desc: '', args: []);
  }

  /// `Are you sure you want to exit the app?`
  String get lbl_exit_app_message {
    return Intl.message(
      'Are you sure you want to exit the app?',
      name: 'lbl_exit_app_message',
      desc: '',
      args: [],
    );
  }

  /// `Exit`
  String get lbl_exit {
    return Intl.message('Exit', name: 'lbl_exit', desc: '', args: []);
  }

  /// `Failed to find your email. Please check and try again.`
  String get lbl_failed_to_find_your_email {
    return Intl.message(
      'Failed to find your email. Please check and try again.',
      name: 'lbl_failed_to_find_your_email',
      desc: '',
      args: [],
    );
  }

  /// `Failed to reset password. Please try again.`
  String get lbl_failed_to_reset_password {
    return Intl.message(
      'Failed to reset password. Please try again.',
      name: 'lbl_failed_to_reset_password',
      desc: '',
      args: [],
    );
  }

  /// `Delete Account Failed`
  String get lbl_delete_account_failed {
    return Intl.message(
      'Delete Account Failed',
      name: 'lbl_delete_account_failed',
      desc: '',
      args: [],
    );
  }

  /// `Something went wrong while deleting account. Please try again.`
  String get lbl_something_went_wrong_deleting_account {
    return Intl.message(
      'Something went wrong while deleting account. Please try again.',
      name: 'lbl_something_went_wrong_deleting_account',
      desc: '',
      args: [],
    );
  }

  /// `No Pending Approvals`
  String get lbl_no_pending_approvals {
    return Intl.message(
      'No Pending Approvals',
      name: 'lbl_no_pending_approvals',
      desc: '',
      args: [],
    );
  }

  /// `All user registrations have been processed`
  String get lbl_all_registrations_processed {
    return Intl.message(
      'All user registrations have been processed',
      name: 'lbl_all_registrations_processed',
      desc: '',
      args: [],
    );
  }

  /// `Approve User`
  String get lbl_approve_user {
    return Intl.message(
      'Approve User',
      name: 'lbl_approve_user',
      desc: '',
      args: [],
    );
  }

  /// `Business Approval`
  String get lbl_business_approval {
    return Intl.message(
      'Business Approval',
      name: 'lbl_business_approval',
      desc: '',
      args: [],
    );
  }

  /// `No Pending Businesses`
  String get lbl_no_pending_businesses {
    return Intl.message(
      'No Pending Businesses',
      name: 'lbl_no_pending_businesses',
      desc: '',
      args: [],
    );
  }

  /// `All business registrations have been processed`
  String get lbl_all_business_processed {
    return Intl.message(
      'All business registrations have been processed',
      name: 'lbl_all_business_processed',
      desc: '',
      args: [],
    );
  }

  /// `Decline`
  String get lbl_decline {
    return Intl.message('Decline', name: 'lbl_decline', desc: '', args: []);
  }

  /// `Approve`
  String get lbl_approve {
    return Intl.message('Approve', name: 'lbl_approve', desc: '', args: []);
  }

  /// `Decline Business`
  String get lbl_decline_business {
    return Intl.message(
      'Decline Business',
      name: 'lbl_decline_business',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to decline this business? Please provide a reason.`
  String get lbl_decline_business_msg {
    return Intl.message(
      'Are you sure you want to decline this business? Please provide a reason.',
      name: 'lbl_decline_business_msg',
      desc: '',
      args: [],
    );
  }

  /// `Decline User`
  String get lbl_decline_user {
    return Intl.message(
      'Decline User',
      name: 'lbl_decline_user',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to decline this user? Please provide a reason.`
  String get lbl_decline_user_msg {
    return Intl.message(
      'Are you sure you want to decline this user? Please provide a reason.',
      name: 'lbl_decline_user_msg',
      desc: '',
      args: [],
    );
  }

  /// `User registration declined`
  String get lbl_user_declined_success {
    return Intl.message(
      'User registration declined',
      name: 'lbl_user_declined_success',
      desc: '',
      args: [],
    );
  }

  /// `Enter decline reason`
  String get lbl_enter_decline_reason {
    return Intl.message(
      'Enter decline reason',
      name: 'lbl_enter_decline_reason',
      desc: '',
      args: [],
    );
  }

  /// `User Approval`
  String get lbl_user_approval {
    return Intl.message(
      'User Approval',
      name: 'lbl_user_approval',
      desc: '',
      args: [],
    );
  }

  /// `Add Announcement`
  String get lbl_add_announcement {
    return Intl.message(
      'Add Announcement',
      name: 'lbl_add_announcement',
      desc: '',
      args: [],
    );
  }

  /// `Edit Announcement`
  String get lbl_edit_announcement {
    return Intl.message(
      'Edit Announcement',
      name: 'lbl_edit_announcement',
      desc: '',
      args: [],
    );
  }

  /// `Delete Announcement`
  String get lbl_delete_announcement {
    return Intl.message(
      'Delete Announcement',
      name: 'lbl_delete_announcement',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this announcement?`
  String get lbl_delete_announcement_confirmation {
    return Intl.message(
      'Are you sure you want to delete this announcement?',
      name: 'lbl_delete_announcement_confirmation',
      desc: '',
      args: [],
    );
  }

  /// `No Announcements Available`
  String get lbl_no_announcements_available {
    return Intl.message(
      'No Announcements Available',
      name: 'lbl_no_announcements_available',
      desc: '',
      args: [],
    );
  }

  /// `Tap the + button to create your first announcement`
  String get lbl_create_first_announcement {
    return Intl.message(
      'Tap the + button to create your first announcement',
      name: 'lbl_create_first_announcement',
      desc: '',
      args: [],
    );
  }

  /// `Announcement Image`
  String get lbl_announcement_image {
    return Intl.message(
      'Announcement Image',
      name: 'lbl_announcement_image',
      desc: '',
      args: [],
    );
  }

  /// `Tap to select image`
  String get lbl_tap_to_select_image {
    return Intl.message(
      'Tap to select image',
      name: 'lbl_tap_to_select_image',
      desc: '',
      args: [],
    );
  }

  /// `Enter title`
  String get lbl_enter_title {
    return Intl.message(
      'Enter title',
      name: 'lbl_enter_title',
      desc: '',
      args: [],
    );
  }

  /// `Title`
  String get lbl_title {
    return Intl.message('Title', name: 'lbl_title', desc: '', args: []);
  }

  /// `Title is required`
  String get lbl_title_required {
    return Intl.message(
      'Title is required',
      name: 'lbl_title_required',
      desc: '',
      args: [],
    );
  }

  /// `Select date`
  String get lbl_select_date {
    return Intl.message(
      'Select date',
      name: 'lbl_select_date',
      desc: '',
      args: [],
    );
  }

  /// `Date`
  String get lbl_date {
    return Intl.message('Date', name: 'lbl_date', desc: '', args: []);
  }

  /// `Date is required`
  String get lbl_date_required {
    return Intl.message(
      'Date is required',
      name: 'lbl_date_required',
      desc: '',
      args: [],
    );
  }

  /// `Please select an image`
  String get lbl_please_select_image {
    return Intl.message(
      'Please select an image',
      name: 'lbl_please_select_image',
      desc: '',
      args: [],
    );
  }

  /// `Create Announcement`
  String get lbl_create_announcement {
    return Intl.message(
      'Create Announcement',
      name: 'lbl_create_announcement',
      desc: '',
      args: [],
    );
  }

  /// `Update Announcement`
  String get lbl_update_announcement {
    return Intl.message(
      'Update Announcement',
      name: 'lbl_update_announcement',
      desc: '',
      args: [],
    );
  }

  /// `Please wait...`
  String get lbl_please_wait {
    return Intl.message(
      'Please wait...',
      name: 'lbl_please_wait',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get lbl_edit {
    return Intl.message('Edit', name: 'lbl_edit', desc: '', args: []);
  }

  /// `Delete`
  String get lbl_delete {
    return Intl.message('Delete', name: 'lbl_delete', desc: '', args: []);
  }

  /// `Update Available`
  String get lbl_update_available {
    return Intl.message(
      'Update Available',
      name: 'lbl_update_available',
      desc: '',
      args: [],
    );
  }

  /// `A new version of the app is available. Please update to continue.`
  String get lbl_new_version_available_msg {
    return Intl.message(
      'A new version of the app is available. Please update to continue.',
      name: 'lbl_new_version_available_msg',
      desc: '',
      args: [],
    );
  }

  /// `Current`
  String get lbl_current {
    return Intl.message('Current', name: 'lbl_current', desc: '', args: []);
  }

  /// `Latest`
  String get lbl_latest {
    return Intl.message('Latest', name: 'lbl_latest', desc: '', args: []);
  }

  /// `Update App`
  String get lbl_update_app {
    return Intl.message(
      'Update App',
      name: 'lbl_update_app',
      desc: '',
      args: [],
    );
  }

  /// `Could not open Play Store`
  String get lbl_could_not_open_play_store {
    return Intl.message(
      'Could not open Play Store',
      name: 'lbl_could_not_open_play_store',
      desc: '',
      args: [],
    );
  }

  /// `Business Details`
  String get lbl_business_details {
    return Intl.message(
      'Business Details',
      name: 'lbl_business_details',
      desc: '',
      args: [],
    );
  }

  /// `Business Info`
  String get lbl_business_info {
    return Intl.message(
      'Business Info',
      name: 'lbl_business_info',
      desc: '',
      args: [],
    );
  }

  /// `Category`
  String get lbl_category {
    return Intl.message('Category', name: 'lbl_category', desc: '', args: []);
  }

  /// `Address`
  String get lbl_address {
    return Intl.message('Address', name: 'lbl_address', desc: '', args: []);
  }

  /// `Contact Info`
  String get lbl_contact_info {
    return Intl.message(
      'Contact Info',
      name: 'lbl_contact_info',
      desc: '',
      args: [],
    );
  }

  /// `Call`
  String get lbl_call {
    return Intl.message('Call', name: 'lbl_call', desc: '', args: []);
  }

  /// `Add mine`
  String get lbl_add_mine {
    return Intl.message('Add mine', name: 'lbl_add_mine', desc: '', args: []);
  }

  /// `listings`
  String get lbl_listings {
    return Intl.message('listings', name: 'lbl_listings', desc: '', args: []);
  }

  /// `Search business or service`
  String get lbl_search_business_or_service {
    return Intl.message(
      'Search business or service',
      name: 'lbl_search_business_or_service',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get lbl_all {
    return Intl.message('All', name: 'lbl_all', desc: '', args: []);
  }

  /// `Notifications`
  String get lbl_notifications {
    return Intl.message(
      'Notifications',
      name: 'lbl_notifications',
      desc: '',
      args: [],
    );
  }

  /// `Villages · ગામ`
  String get lbl_villages_title {
    return Intl.message(
      'Villages · ગામ',
      name: 'lbl_villages_title',
      desc: '',
      args: [],
    );
  }

  /// `Search village or taluka`
  String get lbl_search_village_or_taluka {
    return Intl.message(
      'Search village or taluka',
      name: 'lbl_search_village_or_taluka',
      desc: '',
      args: [],
    );
  }

  /// `No villages found`
  String get lbl_no_villages_found {
    return Intl.message(
      'No villages found',
      name: 'lbl_no_villages_found',
      desc: '',
      args: [],
    );
  }

  /// `taluka`
  String get lbl_taluka {
    return Intl.message('taluka', name: 'lbl_taluka', desc: '', args: []);
  }

  /// `DISTRICT`
  String get lbl_district_upper {
    return Intl.message(
      'DISTRICT',
      name: 'lbl_district_upper',
      desc: '',
      args: [],
    );
  }

  /// `No member records available in the directory.`
  String get lbl_no_members_subtitle {
    return Intl.message(
      'No member records available in the directory.',
      name: 'lbl_no_members_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `No business listings available at the moment.`
  String get lbl_no_businesses_subtitle {
    return Intl.message(
      'No business listings available at the moment.',
      name: 'lbl_no_businesses_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `No business added yet`
  String get lbl_no_my_businesses_found {
    return Intl.message(
      'No business added yet',
      name: 'lbl_no_my_businesses_found',
      desc: '',
      args: [],
    );
  }

  /// `You haven't added any business information yet.`
  String get lbl_no_my_businesses_subtitle {
    return Intl.message(
      'You haven\'t added any business information yet.',
      name: 'lbl_no_my_businesses_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `Tap the + button to create your first announcement.`
  String get lbl_no_announcements_subtitle {
    return Intl.message(
      'Tap the + button to create your first announcement.',
      name: 'lbl_no_announcements_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `No village records match your search or filters.`
  String get lbl_no_villages_subtitle {
    return Intl.message(
      'No village records match your search or filters.',
      name: 'lbl_no_villages_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `No results found`
  String get lbl_no_search_results {
    return Intl.message(
      'No results found',
      name: 'lbl_no_search_results',
      desc: '',
      args: [],
    );
  }

  /// `Try searching with different keywords or clearing active filters.`
  String get lbl_no_search_results_subtitle {
    return Intl.message(
      'Try searching with different keywords or clearing active filters.',
      name: 'lbl_no_search_results_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `વ્યવસાય`
  String get lbl_business_gujarati {
    return Intl.message(
      'વ્યવસાય',
      name: 'lbl_business_gujarati',
      desc: '',
      args: [],
    );
  }

  /// `Members`
  String get lbl_members {
    return Intl.message('Members', name: 'lbl_members', desc: '', args: []);
  }

  /// `People`
  String get lbl_people {
    return Intl.message('People', name: 'lbl_people', desc: '', args: []);
  }

  /// `Villages`
  String get lbl_villages {
    return Intl.message('Villages', name: 'lbl_villages', desc: '', args: []);
  }

  /// `Search by name, village, district...`
  String get lbl_search_members_hint {
    return Intl.message(
      'Search by name, village, district...',
      name: 'lbl_search_members_hint',
      desc: '',
      args: [],
    );
  }

  /// `Sorting`
  String get lbl_sorting {
    return Intl.message('Sorting', name: 'lbl_sorting', desc: '', args: []);
  }

  /// `Sorted A to Z`
  String get lbl_sorted_a_to_z {
    return Intl.message(
      'Sorted A to Z',
      name: 'lbl_sorted_a_to_z',
      desc: '',
      args: [],
    );
  }

  /// `Sorted Z to A`
  String get lbl_sorted_z_to_a {
    return Intl.message(
      'Sorted Z to A',
      name: 'lbl_sorted_z_to_a',
      desc: '',
      args: [],
    );
  }

  /// `Taluka`
  String get lbl_taluka_title {
    return Intl.message('Taluka', name: 'lbl_taluka_title', desc: '', args: []);
  }

  /// `Village`
  String get lbl_village_title {
    return Intl.message(
      'Village',
      name: 'lbl_village_title',
      desc: '',
      args: [],
    );
  }

  /// `Select district`
  String get lbl_select_district {
    return Intl.message(
      'Select district',
      name: 'lbl_select_district',
      desc: '',
      args: [],
    );
  }

  /// `Select taluka`
  String get lbl_select_taluka {
    return Intl.message(
      'Select taluka',
      name: 'lbl_select_taluka',
      desc: '',
      args: [],
    );
  }

  /// `Select village`
  String get lbl_select_village {
    return Intl.message(
      'Select village',
      name: 'lbl_select_village',
      desc: '',
      args: [],
    );
  }

  /// `Terms & Conditions`
  String get lbl_terms_and_conditions {
    return Intl.message(
      'Terms & Conditions',
      name: 'lbl_terms_and_conditions',
      desc: '',
      args: [],
    );
  }

  /// `Open in Browser`
  String get lbl_open_in_browser {
    return Intl.message(
      'Open in Browser',
      name: 'lbl_open_in_browser',
      desc: '',
      args: [],
    );
  }

  /// `Page link is currently unavailable.`
  String get lbl_page_unavailable {
    return Intl.message(
      'Page link is currently unavailable.',
      name: 'lbl_page_unavailable',
      desc: '',
      args: [],
    );
  }

  /// `Open this page in your browser to view the full document.`
  String get lbl_open_external_hint {
    return Intl.message(
      'Open this page in your browser to view the full document.',
      name: 'lbl_open_external_hint',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'gu'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
