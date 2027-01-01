import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ur'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sallaamti Nikah Counselor'**
  String get appName;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @urdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get urdu;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Nikah Counselor Login'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the credentials you were given when you were certified.'**
  String get loginSubtitle;

  /// No description provided for @emailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Email or Phone'**
  String get emailOrPhone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginButton;

  /// No description provided for @notCounselorAccount.
  ///
  /// In en, this message translates to:
  /// **'This account isn\'t a Nikah Counselor account. Contact Sallaamti if you believe this is a mistake.'**
  String get notCounselorAccount;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'Not a counselor yet?'**
  String get noAccountYet;

  /// No description provided for @applyHere.
  ///
  /// In en, this message translates to:
  /// **'Apply Here'**
  String get applyHere;

  /// No description provided for @pendingApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Application Under Review'**
  String get pendingApprovalTitle;

  /// No description provided for @pendingApprovalMessage.
  ///
  /// In en, this message translates to:
  /// **'Your application is still being reviewed by our team. You\'ll get full access to the app as soon as you\'re certified.'**
  String get pendingApprovalMessage;

  /// No description provided for @pendingApprovalContactWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Contact Support on WhatsApp'**
  String get pendingApprovalContactWhatsapp;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address on your counselor account and we\'ll send you a 6-digit reset code.'**
  String get forgotPasswordIntro;

  /// No description provided for @sendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get sendResetCode;

  /// No description provided for @resetCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a 6-digit code to {email}, if that address is registered. It expires in 10 minutes.'**
  String resetCodeSentTo(String email);

  /// No description provided for @resetCode.
  ///
  /// In en, this message translates to:
  /// **'Reset Code'**
  String get resetCode;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @resetPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPasswordButton;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Those passwords don\'t match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogin;

  /// No description provided for @useADifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get useADifferentEmail;

  /// No description provided for @applyTitle.
  ///
  /// In en, this message translates to:
  /// **'Become a Nikah Counselor'**
  String get applyTitle;

  /// No description provided for @applySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill this out and our team will review your application. Once approved and certified, you\'ll be able to log in and start working.'**
  String get applySubtitle;

  /// No description provided for @applyWhatsappLabel.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Number (if different)'**
  String get applyWhatsappLabel;

  /// No description provided for @applyAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get applyAgeLabel;

  /// No description provided for @applyMaritalStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Marital Status'**
  String get applyMaritalStatusLabel;

  /// No description provided for @applyQualificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get applyQualificationLabel;

  /// No description provided for @applySelfieLabel.
  ///
  /// In en, this message translates to:
  /// **'Selfie Photo'**
  String get applySelfieLabel;

  /// No description provided for @applyAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get applyAreaLabel;

  /// No description provided for @applyAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get applyAddressLabel;

  /// No description provided for @applyPayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Commission Payout Details'**
  String get applyPayoutTitle;

  /// No description provided for @applyPayoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is where we\'ll send your commission once you\'re certified.'**
  String get applyPayoutSubtitle;

  /// No description provided for @applyPayoutTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Title'**
  String get applyPayoutTitleLabel;

  /// No description provided for @applyPayoutNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Account / Mobile Number'**
  String get applyPayoutNumberLabel;

  /// No description provided for @applyPayoutBankLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get applyPayoutBankLabel;

  /// No description provided for @applyConsentText.
  ///
  /// In en, this message translates to:
  /// **'I consent to Sallaamti verifying my identity and processing my application.'**
  String get applyConsentText;

  /// No description provided for @applyTermsText.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Nikah Counselor terms and code of conduct.'**
  String get applyTermsText;

  /// No description provided for @applyReadCodeOfConduct.
  ///
  /// In en, this message translates to:
  /// **'Read the Code of Conduct'**
  String get applyReadCodeOfConduct;

  /// No description provided for @applyPasswordSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a Login Password'**
  String get applyPasswordSectionTitle;

  /// No description provided for @applyPasswordSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For logging into the website and this app once you\'re certified.'**
  String get applyPasswordSectionSubtitle;

  /// No description provided for @applyConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get applyConfirmPasswordLabel;

  /// No description provided for @applyPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get applyPasswordTooShort;

  /// No description provided for @applyPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get applyPasswordMismatch;

  /// No description provided for @applyConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept both checkboxes to continue.'**
  String get applyConsentRequired;

  /// No description provided for @applyPhotosRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add your selfie photo.'**
  String get applyPhotosRequired;

  /// No description provided for @applySelfieStillUploading.
  ///
  /// In en, this message translates to:
  /// **'Your selfie is still uploading. Please wait a moment.'**
  String get applySelfieStillUploading;

  /// No description provided for @applyInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number.'**
  String get applyInvalidNumber;

  /// No description provided for @applySubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit Application'**
  String get applySubmit;

  /// No description provided for @applySubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your application has been received. Our team will review it and be in touch soon.'**
  String get applySubmitted;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @statNewLeads.
  ///
  /// In en, this message translates to:
  /// **'New Leads'**
  String get statNewLeads;

  /// No description provided for @statFollowUpsDue.
  ///
  /// In en, this message translates to:
  /// **'Calls Due Today'**
  String get statFollowUpsDue;

  /// No description provided for @statRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get statRegistered;

  /// No description provided for @statActiveBatches.
  ///
  /// In en, this message translates to:
  /// **'Active Batches'**
  String get statActiveBatches;

  /// No description provided for @statAwaitingResponse.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Response'**
  String get statAwaitingResponse;

  /// No description provided for @statInterestedThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Interested This Week'**
  String get statInterestedThisWeek;

  /// No description provided for @followUpsDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Calls Due Today'**
  String get followUpsDueTitle;

  /// No description provided for @recentActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivityTitle;

  /// No description provided for @noFollowUpsDue.
  ///
  /// In en, this message translates to:
  /// **'No calls due today.'**
  String get noFollowUpsDue;

  /// No description provided for @noRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity yet.'**
  String get noRecentActivity;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get navClients;

  /// No description provided for @navBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get navBrowse;

  /// No description provided for @navInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get navInterests;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @clientsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Clients'**
  String get clientsTitle;

  /// No description provided for @clientsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Number in any form, name, city or #'**
  String get clientsSearchHint;

  /// No description provided for @clientsFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get clientsFilterStatus;

  /// No description provided for @clientsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get clientsAll;

  /// No description provided for @clientsAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add Client'**
  String get clientsAddNew;

  /// No description provided for @clientsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No clients yet. Add your first one.'**
  String get clientsEmpty;

  /// No description provided for @clientNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get clientNameLabel;

  /// No description provided for @clientGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get clientGenderLabel;

  /// No description provided for @clientPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get clientPhoneLabel;

  /// No description provided for @clientEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get clientEmailLabel;

  /// No description provided for @clientLookingForLabel.
  ///
  /// In en, this message translates to:
  /// **'Registering For'**
  String get clientLookingForLabel;

  /// No description provided for @clientSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get clientSourceLabel;

  /// No description provided for @clientStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get clientStatusLabel;

  /// No description provided for @clientNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get clientNotesLabel;

  /// No description provided for @clientFollowUpLabel.
  ///
  /// In en, this message translates to:
  /// **'Next Follow-up'**
  String get clientFollowUpLabel;

  /// No description provided for @clientSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get clientSave;

  /// No description provided for @clientSaved.
  ///
  /// In en, this message translates to:
  /// **'Client saved.'**
  String get clientSaved;

  /// No description provided for @clientTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get clientTabOverview;

  /// No description provided for @clientTabRequirements.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get clientTabRequirements;

  /// No description provided for @clientTabShortlist.
  ///
  /// In en, this message translates to:
  /// **'Shortlist'**
  String get clientTabShortlist;

  /// No description provided for @clientTabConsent.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get clientTabConsent;

  /// No description provided for @clientTabBatches.
  ///
  /// In en, this message translates to:
  /// **'Proposals'**
  String get clientTabBatches;

  /// No description provided for @convertToProfile.
  ///
  /// In en, this message translates to:
  /// **'Register Nikah Profile'**
  String get convertToProfile;

  /// No description provided for @profileAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'Nikah profile linked'**
  String get profileAlreadyLinked;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// No description provided for @requirementsSaved.
  ///
  /// In en, this message translates to:
  /// **'Requirements saved.'**
  String get requirementsSaved;

  /// No description provided for @shortlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Shortlist'**
  String get shortlistTitle;

  /// No description provided for @shortlistEmpty.
  ///
  /// In en, this message translates to:
  /// **'No candidates shortlisted yet.'**
  String get shortlistEmpty;

  /// No description provided for @shortlistAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to Shortlist'**
  String get shortlistAdd;

  /// No description provided for @shortlistRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get shortlistRemove;

  /// No description provided for @shortlistShare.
  ///
  /// In en, this message translates to:
  /// **'Share on WhatsApp'**
  String get shortlistShare;

  /// No description provided for @shortlistMarkFinal.
  ///
  /// In en, this message translates to:
  /// **'Mark Final'**
  String get shortlistMarkFinal;

  /// No description provided for @shortlistMarkFinalExplain.
  ///
  /// In en, this message translates to:
  /// **'Records the client\'s consent and moves this candidate straight into Proposals.'**
  String get shortlistMarkFinalExplain;

  /// No description provided for @shortlistFinalized.
  ///
  /// In en, this message translates to:
  /// **'Candidate finalized. Moved to Proposals.'**
  String get shortlistFinalized;

  /// No description provided for @shortlistNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get shortlistNoteLabel;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get consentTitle;

  /// No description provided for @consentRecord.
  ///
  /// In en, this message translates to:
  /// **'Record Consent'**
  String get consentRecord;

  /// No description provided for @consentRequest.
  ///
  /// In en, this message translates to:
  /// **'Request via Link'**
  String get consentRequest;

  /// No description provided for @consentRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get consentRevoke;

  /// No description provided for @consentTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Consent Type'**
  String get consentTypeLabel;

  /// No description provided for @consentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'How Obtained'**
  String get consentMethodLabel;

  /// No description provided for @consentActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get consentActive;

  /// No description provided for @consentRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get consentRevoked;

  /// No description provided for @consentPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting on client'**
  String get consentPending;

  /// No description provided for @loginPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Client Login Password'**
  String get loginPasswordTitle;

  /// No description provided for @loginPasswordExplain.
  ///
  /// In en, this message translates to:
  /// **'Set a temporary password so this client can log into the Sallaamti app themselves. They\'ll be prompted to choose their own on first login.'**
  String get loginPasswordExplain;

  /// No description provided for @loginPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'Set Login Password'**
  String get loginPasswordSet;

  /// No description provided for @loginPasswordFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Temporary Password'**
  String get loginPasswordFieldLabel;

  /// No description provided for @loginPasswordGenerateButton.
  ///
  /// In en, this message translates to:
  /// **'Generate Strong Password'**
  String get loginPasswordGenerateButton;

  /// No description provided for @loginPasswordCopyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get loginPasswordCopyButton;

  /// No description provided for @loginPasswordCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get loginPasswordCopied;

  /// No description provided for @loginPasswordConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get loginPasswordConfirmButton;

  /// No description provided for @loginPasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password set. Share it with the client now.'**
  String get loginPasswordSuccess;

  /// No description provided for @newCredentialsTitle.
  ///
  /// In en, this message translates to:
  /// **'New Client Credentials: Send This Now'**
  String get newCredentialsTitle;

  /// No description provided for @newCredentialsExplain.
  ///
  /// In en, this message translates to:
  /// **'Shown once. Copy and send it now. If you miss it, use \"Set Login Password\" below to set a new one.'**
  String get newCredentialsExplain;

  /// No description provided for @newCredentialsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy Credentials'**
  String get newCredentialsCopy;

  /// No description provided for @newCredentialsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it into WhatsApp now'**
  String get newCredentialsCopied;

  /// No description provided for @newCredentialsOpenStore.
  ///
  /// In en, this message translates to:
  /// **'Open Play Store Link'**
  String get newCredentialsOpenStore;

  /// No description provided for @batchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Proposal Batches'**
  String get batchesTitle;

  /// No description provided for @batchesNew.
  ///
  /// In en, this message translates to:
  /// **'New Batch'**
  String get batchesNew;

  /// No description provided for @batchAddCandidate.
  ///
  /// In en, this message translates to:
  /// **'Add Candidate'**
  String get batchAddCandidate;

  /// No description provided for @batchSend.
  ///
  /// In en, this message translates to:
  /// **'Send Batch'**
  String get batchSend;

  /// No description provided for @batchStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get batchStatusDraft;

  /// No description provided for @batchStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get batchStatusSent;

  /// No description provided for @batchStatusPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'⏳ Waiting for approval'**
  String get batchStatusPendingApproval;

  /// No description provided for @batchFinalMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Final Match: Client Interested'**
  String get batchFinalMatchTitle;

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Share Link'**
  String get shareLink;

  /// No description provided for @regenerateLink.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Link'**
  String get regenerateLink;

  /// No description provided for @walkInWizardTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Nikah Profile'**
  String get walkInWizardTitle;

  /// No description provided for @walkInStepAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get walkInStepAccount;

  /// No description provided for @walkInStepBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic Details'**
  String get walkInStepBasic;

  /// No description provided for @walkInStepFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get walkInStepFamily;

  /// No description provided for @walkInStepDeen.
  ///
  /// In en, this message translates to:
  /// **'Religious Practice'**
  String get walkInStepDeen;

  /// No description provided for @walkInStepAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get walkInStepAbout;

  /// No description provided for @walkInStepPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get walkInStepPayment;

  /// No description provided for @walkInIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Client\'s Email or Phone (for their login)'**
  String get walkInIdentifierLabel;

  /// No description provided for @walkInDateOfBirthLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get walkInDateOfBirthLabel;

  /// No description provided for @walkInCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get walkInCityLabel;

  /// No description provided for @walkInGuardianNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Guardian Name'**
  String get walkInGuardianNameLabel;

  /// No description provided for @walkInGuardianContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Guardian Contact'**
  String get walkInGuardianContactLabel;

  /// No description provided for @walkInCnicNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'CNIC Number'**
  String get walkInCnicNumberLabel;

  /// No description provided for @walkInSaveStep.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get walkInSaveStep;

  /// No description provided for @walkInFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get walkInFinish;

  /// No description provided for @walkInPaymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get walkInPaymentMethodLabel;

  /// No description provided for @walkInPaymentReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference (optional)'**
  String get walkInPaymentReferenceLabel;

  /// No description provided for @walkInPaymentScreenshotLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Screenshot'**
  String get walkInPaymentScreenshotLabel;

  /// No description provided for @walkInSubmitPayment.
  ///
  /// In en, this message translates to:
  /// **'Submit Payment'**
  String get walkInSubmitPayment;

  /// No description provided for @browseTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse Profiles'**
  String get browseTitle;

  /// No description provided for @browseFilterGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get browseFilterGender;

  /// No description provided for @browseFilterCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get browseFilterCity;

  /// No description provided for @browseFilterSect.
  ///
  /// In en, this message translates to:
  /// **'Sect'**
  String get browseFilterSect;

  /// No description provided for @browseFilterMaritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital Status'**
  String get browseFilterMaritalStatus;

  /// No description provided for @browseRequestContact.
  ///
  /// In en, this message translates to:
  /// **'Request Contact Details'**
  String get browseRequestContact;

  /// No description provided for @browseRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Contact request sent to admin for review.'**
  String get browseRequestSent;

  /// No description provided for @browseEmpty.
  ///
  /// In en, this message translates to:
  /// **'No profiles match these filters.'**
  String get browseEmpty;

  /// No description provided for @interestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Mutual Interest Inbox'**
  String get interestsTitle;

  /// No description provided for @interestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pending interests right now.'**
  String get interestsEmpty;

  /// No description provided for @interestAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get interestAccept;

  /// No description provided for @interestDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get interestDecline;

  /// No description provided for @commissionTitle.
  ///
  /// In en, this message translates to:
  /// **'My Commission'**
  String get commissionTitle;

  /// No description provided for @commissionPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get commissionPending;

  /// No description provided for @commissionApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get commissionApproved;

  /// No description provided for @commissionPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get commissionPaid;

  /// No description provided for @commissionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No commission entries yet.'**
  String get commissionEmpty;

  /// No description provided for @commissionFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get commissionFlagged;

  /// No description provided for @performanceTitle.
  ///
  /// In en, this message translates to:
  /// **'My Performance'**
  String get performanceTitle;

  /// No description provided for @performanceQualityScore.
  ///
  /// In en, this message translates to:
  /// **'Quality Score'**
  String get performanceQualityScore;

  /// No description provided for @performanceVerificationRate.
  ///
  /// In en, this message translates to:
  /// **'Verification Rate'**
  String get performanceVerificationRate;

  /// No description provided for @performancePaidConversion.
  ///
  /// In en, this message translates to:
  /// **'Paid Conversion'**
  String get performancePaidConversion;

  /// No description provided for @performanceCompliance.
  ///
  /// In en, this message translates to:
  /// **'Compliance'**
  String get performanceCompliance;

  /// No description provided for @performanceCommissionEarned.
  ///
  /// In en, this message translates to:
  /// **'Total Commission Earned'**
  String get performanceCommissionEarned;

  /// No description provided for @performanceNextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next Level: {level}'**
  String performanceNextLevel(String level);

  /// No description provided for @performanceMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the top level 🎉'**
  String get performanceMaxLevel;

  /// No description provided for @performanceVerifiedProfiles.
  ///
  /// In en, this message translates to:
  /// **'Verified profiles'**
  String get performanceVerifiedProfiles;

  /// No description provided for @performanceDaysAsCounselor.
  ///
  /// In en, this message translates to:
  /// **'Days as counselor'**
  String get performanceDaysAsCounselor;

  /// No description provided for @performanceCommissionByLevel.
  ///
  /// In en, this message translates to:
  /// **'Commission by Level'**
  String get performanceCommissionByLevel;

  /// No description provided for @performanceCommissionByLevelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Package commission rate, set by admin, updates automatically as you level up.'**
  String get performanceCommissionByLevelSubtitle;

  /// No description provided for @performanceCurrentLevelTag.
  ///
  /// In en, this message translates to:
  /// **'Your level'**
  String get performanceCurrentLevelTag;

  /// No description provided for @performanceNotCertifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Your Nikah Counselor certification isn\'t on file yet. Contact your admin if this looks wrong.'**
  String get performanceNotCertifiedYet;

  /// No description provided for @referralTitle.
  ///
  /// In en, this message translates to:
  /// **'My Referral'**
  String get referralTitle;

  /// No description provided for @referralCode.
  ///
  /// In en, this message translates to:
  /// **'Counselor Code'**
  String get referralCode;

  /// No description provided for @referralLink.
  ///
  /// In en, this message translates to:
  /// **'Referral Link'**
  String get referralLink;

  /// No description provided for @referralCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get referralCopy;

  /// No description provided for @referralShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get referralShare;

  /// No description provided for @referralCount.
  ///
  /// In en, this message translates to:
  /// **'Referred Registrations'**
  String get referralCount;

  /// No description provided for @applicationTitle.
  ///
  /// In en, this message translates to:
  /// **'My Certification'**
  String get applicationTitle;

  /// No description provided for @applicationLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get applicationLevel;

  /// No description provided for @applicationCounselorCode.
  ///
  /// In en, this message translates to:
  /// **'Counselor ID'**
  String get applicationCounselorCode;

  /// No description provided for @applicationAgreementAccepted.
  ///
  /// In en, this message translates to:
  /// **'Agreement & NDA Accepted'**
  String get applicationAgreementAccepted;

  /// No description provided for @applicationNotAccepted.
  ///
  /// In en, this message translates to:
  /// **'Not yet accepted'**
  String get applicationNotAccepted;

  /// No description provided for @certificateTitle.
  ///
  /// In en, this message translates to:
  /// **'Nikah Counselor ID Card'**
  String get certificateTitle;

  /// No description provided for @certificateDownload.
  ///
  /// In en, this message translates to:
  /// **'Download Certificate PDF'**
  String get certificateDownload;

  /// No description provided for @certificateCardSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Physical Card'**
  String get certificateCardSectionTitle;

  /// No description provided for @certificateCardRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested {date}, admin will print and mail it'**
  String certificateCardRequested(String date);

  /// No description provided for @certificateCardDispatched.
  ///
  /// In en, this message translates to:
  /// **'Dispatched {date}'**
  String certificateCardDispatched(String date);

  /// No description provided for @certificateRequestCard.
  ///
  /// In en, this message translates to:
  /// **'Request Card Dispatch'**
  String get certificateRequestCard;

  /// No description provided for @paymentAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sallaamti Bank Accounts'**
  String get paymentAccountsTitle;

  /// No description provided for @paymentAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share these with a client paying by JazzCash, EasyPaisa, or bank transfer.'**
  String get paymentAccountsSubtitle;

  /// No description provided for @paymentAccountsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get paymentAccountsCopied;

  /// No description provided for @paymentAccountsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payment accounts are configured yet.'**
  String get paymentAccountsEmpty;

  /// No description provided for @packagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Nikah Packages'**
  String get packagesTitle;

  /// No description provided for @packagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The current packages and what each one includes, same details a client sees when choosing one.'**
  String get packagesSubtitle;

  /// No description provided for @packagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No packages are configured yet.'**
  String get packagesEmpty;

  /// No description provided for @packagesOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get packagesOneTime;

  /// No description provided for @packagesDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String packagesDays(int count);

  /// No description provided for @packagesUnlimitedProposals.
  ///
  /// In en, this message translates to:
  /// **'Unlimited proposals'**
  String get packagesUnlimitedProposals;

  /// No description provided for @packagesProposalLimit.
  ///
  /// In en, this message translates to:
  /// **'{count} proposals'**
  String packagesProposalLimit(int count);

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Check your internet connection.'**
  String get errorNetwork;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up. Nothing needs your attention right now.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsFollowUpsSection.
  ///
  /// In en, this message translates to:
  /// **'Calls Due Today'**
  String get notificationsFollowUpsSection;

  /// No description provided for @notificationsActivitySection.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get notificationsActivitySection;

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'Nikah Counselor Guide'**
  String get guideTitle;

  /// No description provided for @featureLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not unlocked yet'**
  String get featureLockedTitle;

  /// No description provided for @featureLockedMessage.
  ///
  /// In en, this message translates to:
  /// **'This feature unlocks at your next stage.'**
  String get featureLockedMessage;

  /// No description provided for @moreTrainingGuide.
  ///
  /// In en, this message translates to:
  /// **'Training Guide & Quiz'**
  String get moreTrainingGuide;

  /// No description provided for @dashboardTrainingBanner.
  ///
  /// In en, this message translates to:
  /// **'📘 Complete your Training Guide & take the Assessment to unlock more features'**
  String get dashboardTrainingBanner;

  /// No description provided for @trainingGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Training Guide'**
  String get trainingGuideTitle;

  /// No description provided for @trainingGuideTakeAssessment.
  ///
  /// In en, this message translates to:
  /// **'Take the Assessment'**
  String get trainingGuideTakeAssessment;

  /// No description provided for @trainingQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get trainingQuizTitle;

  /// No description provided for @trainingQuizSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get trainingQuizSubmit;

  /// No description provided for @trainingQuizScoreResult.
  ///
  /// In en, this message translates to:
  /// **'You scored {score}/{total}'**
  String trainingQuizScoreResult(int score, int total);

  /// No description provided for @trainingQuizPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed!'**
  String get trainingQuizPassed;

  /// No description provided for @trainingQuizFailed.
  ///
  /// In en, this message translates to:
  /// **'Not passed yet, read the guide again and retake the assessment any time.'**
  String get trainingQuizFailed;

  /// No description provided for @trainingQuizPromoted.
  ///
  /// In en, this message translates to:
  /// **'🎉 You\'re now Assessed, more features just unlocked!'**
  String get trainingQuizPromoted;

  /// No description provided for @trainingQuizViewAttempts.
  ///
  /// In en, this message translates to:
  /// **'My past attempts'**
  String get trainingQuizViewAttempts;

  /// No description provided for @trainingQuizNoAttempts.
  ///
  /// In en, this message translates to:
  /// **'No attempts yet.'**
  String get trainingQuizNoAttempts;

  /// No description provided for @trainingQuizRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get trainingQuizRetake;

  /// No description provided for @repMessageGeneral.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum, I am Nikah Counselor {counselor}. I need some help, please.'**
  String repMessageGeneral(String counselor);

  /// No description provided for @repMessageVerify.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum, I am Nikah Counselor {counselor}. Please get my client {client} (Profile # {profileId}) verified and complete their payment.'**
  String repMessageVerify(String counselor, String client, String profileId);

  /// No description provided for @whatsappOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open WhatsApp.'**
  String get whatsappOpenFailed;

  /// No description provided for @phoneCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get phoneCopied;

  /// No description provided for @phoneTapToCopy.
  ///
  /// In en, this message translates to:
  /// **'Tap to copy the number'**
  String get phoneTapToCopy;

  /// No description provided for @vsNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'Not registered'**
  String get vsNotRegistered;

  /// No description provided for @vsPending.
  ///
  /// In en, this message translates to:
  /// **'Verification pending'**
  String get vsPending;

  /// No description provided for @vsRejected.
  ///
  /// In en, this message translates to:
  /// **'Verification rejected'**
  String get vsRejected;

  /// No description provided for @vsVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified, start work'**
  String get vsVerified;

  /// No description provided for @vsNotRegisteredExplain.
  ///
  /// In en, this message translates to:
  /// **'This client is not registered yet. Make their profile first, then collect the verification fee.'**
  String get vsNotRegisteredExplain;

  /// No description provided for @vsRegisterButton.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get vsRegisterButton;

  /// No description provided for @vsPendingExplain.
  ///
  /// In en, this message translates to:
  /// **'This client isn\'t verified yet. Don\'t send matches yet. Collect the fee and upload the receipt (CR checks, the admin verifies), or tell customer service.'**
  String get vsPendingExplain;

  /// No description provided for @vsTellRepresentative.
  ///
  /// In en, this message translates to:
  /// **'Tell representative'**
  String get vsTellRepresentative;

  /// No description provided for @vsRejectedExplain.
  ///
  /// In en, this message translates to:
  /// **'This verification was rejected. Talk to customer service to find out why and fix it.'**
  String get vsRejectedExplain;

  /// No description provided for @vsVerifiedExplain.
  ///
  /// In en, this message translates to:
  /// **'Verified and paid. Ask their preferences, offer a package and find matches.'**
  String get vsVerifiedExplain;

  /// No description provided for @vsLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Locked until verified'**
  String get vsLockedTitle;

  /// No description provided for @vsLockedExplain.
  ///
  /// In en, this message translates to:
  /// **'Matches can only be chosen and sent once this client is verified.'**
  String get vsLockedExplain;

  /// No description provided for @helpWhatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do here'**
  String get helpWhatToDo;

  /// No description provided for @helpBeCareful.
  ///
  /// In en, this message translates to:
  /// **'Be careful'**
  String get helpBeCareful;

  /// No description provided for @helpGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get helpGotIt;

  /// No description provided for @helpStripLabel.
  ///
  /// In en, this message translates to:
  /// **'What do I do here? Tap to see'**
  String get helpStripLabel;

  /// No description provided for @clientTabProposals.
  ///
  /// In en, this message translates to:
  /// **'Proposals'**
  String get clientTabProposals;

  /// No description provided for @clientTabMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get clientTabMessages;

  /// No description provided for @requirementsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Match preferences'**
  String get requirementsScreenTitle;

  /// No description provided for @reqMinAge.
  ///
  /// In en, this message translates to:
  /// **'Minimum age'**
  String get reqMinAge;

  /// No description provided for @reqMaxAge.
  ///
  /// In en, this message translates to:
  /// **'Maximum age'**
  String get reqMaxAge;

  /// No description provided for @reqCity.
  ///
  /// In en, this message translates to:
  /// **'Preferred city'**
  String get reqCity;

  /// No description provided for @reqSect.
  ///
  /// In en, this message translates to:
  /// **'Preferred sect'**
  String get reqSect;

  /// No description provided for @reqEducation.
  ///
  /// In en, this message translates to:
  /// **'Preferred education'**
  String get reqEducation;

  /// No description provided for @reqMaritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Preferred marital status'**
  String get reqMaritalStatus;

  /// No description provided for @reqIncome.
  ///
  /// In en, this message translates to:
  /// **'Preferred income / business worth'**
  String get reqIncome;

  /// No description provided for @reqOther.
  ///
  /// In en, this message translates to:
  /// **'Other preferences'**
  String get reqOther;

  /// No description provided for @reqFilledCount.
  ///
  /// In en, this message translates to:
  /// **'{count} preferences saved'**
  String reqFilledCount(int count);

  /// No description provided for @reqNotFilled.
  ///
  /// In en, this message translates to:
  /// **'Not filled yet. Tap to ask the client'**
  String get reqNotFilled;

  /// No description provided for @maritalNeverMarried.
  ///
  /// In en, this message translates to:
  /// **'Never married'**
  String get maritalNeverMarried;

  /// No description provided for @maritalDivorced.
  ///
  /// In en, this message translates to:
  /// **'Divorced'**
  String get maritalDivorced;

  /// No description provided for @maritalWidowed.
  ///
  /// In en, this message translates to:
  /// **'Widowed'**
  String get maritalWidowed;

  /// No description provided for @maritalSeparated.
  ///
  /// In en, this message translates to:
  /// **'Separated'**
  String get maritalSeparated;

  /// No description provided for @maritalMarried.
  ///
  /// In en, this message translates to:
  /// **'Married'**
  String get maritalMarried;

  /// No description provided for @clientDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'Client\'s details (name, phone, status)'**
  String get clientDetailsSection;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @pkgActive.
  ///
  /// In en, this message translates to:
  /// **'Package active'**
  String get pkgActive;

  /// No description provided for @pkgUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Package payment under review'**
  String get pkgUnderReview;

  /// No description provided for @pkgUnderReviewSub.
  ///
  /// In en, this message translates to:
  /// **'Admin will confirm shortly'**
  String get pkgUnderReviewSub;

  /// No description provided for @pkgRejected.
  ///
  /// In en, this message translates to:
  /// **'Package payment rejected'**
  String get pkgRejected;

  /// No description provided for @pkgRejectedSub.
  ///
  /// In en, this message translates to:
  /// **'Submit a new payment'**
  String get pkgRejectedSub;

  /// No description provided for @pkgNone.
  ///
  /// In en, this message translates to:
  /// **'No package yet'**
  String get pkgNone;

  /// No description provided for @shareProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Send this profile to a match family'**
  String get shareProfileTitle;

  /// No description provided for @shareProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Profile number and details only, no name, phone or photo. Your number is added for contact.'**
  String get shareProfileSub;

  /// No description provided for @shareProfileWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp / Share'**
  String get shareProfileWhatsapp;

  /// No description provided for @shareProfileCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get shareProfileCopy;

  /// No description provided for @shareProfileCopied.
  ///
  /// In en, this message translates to:
  /// **'Profile copied. Paste it in WhatsApp.'**
  String get shareProfileCopied;

  /// No description provided for @pkgNoneSub.
  ///
  /// In en, this message translates to:
  /// **'Tell the client about the packages and select one'**
  String get pkgNoneSub;

  /// No description provided for @pkgRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pkgRetry;

  /// No description provided for @pkgSelect.
  ///
  /// In en, this message translates to:
  /// **'Select package'**
  String get pkgSelect;

  /// No description provided for @appInactiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Not using the member app'**
  String get appInactiveTitle;

  /// No description provided for @appInactiveSub.
  ///
  /// In en, this message translates to:
  /// **'Talk on WhatsApp or by phone for now'**
  String get appInactiveSub;

  /// No description provided for @appActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Active in the member app'**
  String get appActiveTitle;

  /// No description provided for @appActiveSub.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String appActiveSub(String time);

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String agoMinutes(int count);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{count} hr ago'**
  String agoHours(int count);

  /// No description provided for @agoDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String agoDays(int count);

  /// No description provided for @shareCandidateTitle.
  ///
  /// In en, this message translates to:
  /// **'Match profile'**
  String get shareCandidateTitle;

  /// No description provided for @shareAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get shareAge;

  /// No description provided for @shareCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get shareCity;

  /// No description provided for @shareMaritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital status'**
  String get shareMaritalStatus;

  /// No description provided for @shareHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get shareHeight;

  /// No description provided for @shareSect.
  ///
  /// In en, this message translates to:
  /// **'Sect'**
  String get shareSect;

  /// No description provided for @shareEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get shareEducation;

  /// No description provided for @shareProfession.
  ///
  /// In en, this message translates to:
  /// **'Profession'**
  String get shareProfession;

  /// No description provided for @shareFooter.
  ///
  /// In en, this message translates to:
  /// **'Shared via Sallaamti Nikah Counselor'**
  String get shareFooter;

  /// No description provided for @candidateAgeCity.
  ///
  /// In en, this message translates to:
  /// **'{age} yrs, {city}'**
  String candidateAgeCity(String age, String city);

  /// No description provided for @batchNumber.
  ///
  /// In en, this message translates to:
  /// **'Batch #{number}'**
  String batchNumber(String number);

  /// No description provided for @proposalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No proposals yet. In Shortlist, press \"Mark final\" on a match the client likes. It will appear here.'**
  String get proposalsEmpty;

  /// No description provided for @proposalInterested.
  ///
  /// In en, this message translates to:
  /// **'Client is interested'**
  String get proposalInterested;

  /// No description provided for @proposalNotInterested.
  ///
  /// In en, this message translates to:
  /// **'Client not interested'**
  String get proposalNotInterested;

  /// No description provided for @proposalAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for reply'**
  String get proposalAwaiting;

  /// No description provided for @proposalNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get proposalNotSent;

  /// No description provided for @walkInNeedChildren.
  ///
  /// In en, this message translates to:
  /// **'Please say whether the client has children.'**
  String get walkInNeedChildren;

  /// No description provided for @walkInNeedLivingSituation.
  ///
  /// In en, this message translates to:
  /// **'Please say who the client currently lives with.'**
  String get walkInNeedLivingSituation;

  /// No description provided for @walkInRegisteredTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration complete'**
  String get walkInRegisteredTitle;

  /// No description provided for @walkInPendingExplain.
  ///
  /// In en, this message translates to:
  /// **'Now the verification fee: if you collected it, upload the receipt on the client\'s page (CR checks it, the admin verifies). If not, press the button below to tell customer service. Don\'t send matches until the client is verified.'**
  String get walkInPendingExplain;

  /// No description provided for @walkInFillPreferences.
  ///
  /// In en, this message translates to:
  /// **'Fill match preferences now'**
  String get walkInFillPreferences;

  /// No description provided for @walkInBackToClient.
  ///
  /// In en, this message translates to:
  /// **'Back to client\'s page'**
  String get walkInBackToClient;

  /// No description provided for @walkInCnicNote.
  ///
  /// In en, this message translates to:
  /// **'CNIC and photo aren\'t collected here, customer service collects them when they call the client to verify.'**
  String get walkInCnicNote;

  /// No description provided for @profileNumber.
  ///
  /// In en, this message translates to:
  /// **'Profile #{id}'**
  String profileNumber(String id);

  /// No description provided for @leadStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get leadStatusNew;

  /// No description provided for @leadStatusLate.
  ///
  /// In en, this message translates to:
  /// **'Late: no contact'**
  String get leadStatusLate;

  /// No description provided for @leadStatusContacted.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get leadStatusContacted;

  /// No description provided for @leadStatusReached.
  ///
  /// In en, this message translates to:
  /// **'Contacted'**
  String get leadStatusReached;

  /// No description provided for @leadStatusNoWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'No WhatsApp'**
  String get leadStatusNoWhatsapp;

  /// No description provided for @leadStatusNotInterested.
  ///
  /// In en, this message translates to:
  /// **'Not Interested'**
  String get leadStatusNotInterested;

  /// No description provided for @leadStatusWrongNumber.
  ///
  /// In en, this message translates to:
  /// **'Wrong Number'**
  String get leadStatusWrongNumber;

  /// No description provided for @leadStatusAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account Created'**
  String get leadStatusAccountCreated;

  /// No description provided for @leadStatusPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Profile · Payment Pending'**
  String get leadStatusPaymentPending;

  /// No description provided for @leadStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get leadStatusVerified;

  /// No description provided for @leadStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get leadStatusClosed;

  /// No description provided for @perfPackagesSold.
  ///
  /// In en, this message translates to:
  /// **'Packages sold'**
  String get perfPackagesSold;

  /// No description provided for @perfVerifiedClients.
  ///
  /// In en, this message translates to:
  /// **'Verified clients'**
  String get perfVerifiedClients;

  /// No description provided for @perfIntroduced.
  ///
  /// In en, this message translates to:
  /// **'Clients introduced'**
  String get perfIntroduced;

  /// No description provided for @perfProposals.
  ///
  /// In en, this message translates to:
  /// **'Proposals sent'**
  String get perfProposals;

  /// No description provided for @perfMutualInterests.
  ///
  /// In en, this message translates to:
  /// **'Mutual interests'**
  String get perfMutualInterests;

  /// No description provided for @perfReferrals.
  ///
  /// In en, this message translates to:
  /// **'Referrals'**
  String get perfReferrals;

  /// No description provided for @perfPackageConversion.
  ///
  /// In en, this message translates to:
  /// **'Package conversion'**
  String get perfPackageConversion;

  /// No description provided for @perfScoreExplain.
  ///
  /// In en, this message translates to:
  /// **'Your Quality Score is the share of your verified clients who bought a package.'**
  String get perfScoreExplain;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s work'**
  String get navToday;

  /// No description provided for @navMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get navMatches;

  /// No description provided for @navHelpMore.
  ///
  /// In en, this message translates to:
  /// **'Help & more'**
  String get navHelpMore;

  /// No description provided for @todayGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum, {name}'**
  String todayGreeting(String name);

  /// No description provided for @todayTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have 1 task today} other{You have {count} tasks today}}'**
  String todayTaskCount(int count);

  /// No description provided for @todayNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks right now'**
  String get todayNoTasks;

  /// No description provided for @todayAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done! Add a new client when you get one.'**
  String get todayAllDone;

  /// No description provided for @todayMyReport.
  ///
  /// In en, this message translates to:
  /// **'My report'**
  String get todayMyReport;

  /// No description provided for @taskCall.
  ///
  /// In en, this message translates to:
  /// **'Call now'**
  String get taskCall;

  /// No description provided for @taskCallSub.
  ///
  /// In en, this message translates to:
  /// **'Call today and update their status'**
  String get taskCallSub;

  /// No description provided for @taskRegisterSub.
  ///
  /// In en, this message translates to:
  /// **'Not registered yet'**
  String get taskRegisterSub;

  /// No description provided for @taskVerifySub.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the fee and verification'**
  String get taskVerifySub;

  /// No description provided for @taskRequirements.
  ///
  /// In en, this message translates to:
  /// **'Ask preferences'**
  String get taskRequirements;

  /// No description provided for @taskRequirementsSub.
  ///
  /// In en, this message translates to:
  /// **'Call the client and ask what kind of match they want'**
  String get taskRequirementsSub;

  /// No description provided for @taskPackageSub.
  ///
  /// In en, this message translates to:
  /// **'Verified, offer a package and take the payment'**
  String get taskPackageSub;

  /// No description provided for @taskShortlist.
  ///
  /// In en, this message translates to:
  /// **'Find matches'**
  String get taskShortlist;

  /// No description provided for @taskShortlistSub.
  ///
  /// In en, this message translates to:
  /// **'Choose matches for this client'**
  String get taskShortlistSub;

  /// No description provided for @taskSend.
  ///
  /// In en, this message translates to:
  /// **'Send matches'**
  String get taskSend;

  /// No description provided for @taskSendSub.
  ///
  /// In en, this message translates to:
  /// **'Matches chosen. Send them to the client'**
  String get taskSendSub;

  /// No description provided for @taskOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get taskOpen;

  /// No description provided for @taskOpenSub.
  ///
  /// In en, this message translates to:
  /// **'Open the client\'s page'**
  String get taskOpenSub;

  /// No description provided for @browseOpenInterests.
  ///
  /// In en, this message translates to:
  /// **'People interested in your clients'**
  String get browseOpenInterests;

  /// No description provided for @moreContactRepresentative.
  ///
  /// In en, this message translates to:
  /// **'Customer service (WhatsApp)'**
  String get moreContactRepresentative;

  /// No description provided for @moreContactRepresentativeSub.
  ///
  /// In en, this message translates to:
  /// **'For verification, payments or any help'**
  String get moreContactRepresentativeSub;

  /// No description provided for @coachHelpStrip.
  ///
  /// In en, this message translates to:
  /// **'Stuck on any screen? Tap this strip. It tells you what to do there.'**
  String get coachHelpStrip;

  /// No description provided for @coachTaskButton.
  ///
  /// In en, this message translates to:
  /// **'This is your work for today. Just press the big button on each card.'**
  String get coachTaskButton;

  /// No description provided for @coachClientsColours.
  ///
  /// In en, this message translates to:
  /// **'The colour on each client tells you what to do: green = start work, orange = wait for verification.'**
  String get coachClientsColours;

  /// No description provided for @coachAddClient.
  ///
  /// In en, this message translates to:
  /// **'Got a new client? Press here to add them.'**
  String get coachAddClient;

  /// No description provided for @coachRoad.
  ///
  /// In en, this message translates to:
  /// **'This is the client\'s journey. Green ticks are done; the glowing circle is the step to do now.'**
  String get coachRoad;

  /// No description provided for @coachBanner.
  ///
  /// In en, this message translates to:
  /// **'This coloured box tells you what to do next. Press its button.'**
  String get coachBanner;

  /// No description provided for @coachNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get coachNext;

  /// No description provided for @coachDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get coachDone;

  /// No description provided for @moreReplayTours.
  ///
  /// In en, this message translates to:
  /// **'Show the hand guide again'**
  String get moreReplayTours;

  /// No description provided for @moreReplayToursDone.
  ///
  /// In en, this message translates to:
  /// **'Done, the guide will show again on each screen.'**
  String get moreReplayToursDone;

  /// No description provided for @roadTitle.
  ///
  /// In en, this message translates to:
  /// **'Client\'s journey'**
  String get roadTitle;

  /// No description provided for @roadAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get roadAdded;

  /// No description provided for @roadRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get roadRegistered;

  /// No description provided for @roadVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get roadVerified;

  /// No description provided for @roadPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get roadPreferences;

  /// No description provided for @roadPackage.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get roadPackage;

  /// No description provided for @roadSent.
  ///
  /// In en, this message translates to:
  /// **'Matches sent'**
  String get roadSent;

  /// No description provided for @createNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please write the client\'s name'**
  String get createNameRequired;

  /// No description provided for @createWhereFrom.
  ///
  /// In en, this message translates to:
  /// **'Where did this client come from?'**
  String get createWhereFrom;

  /// No description provided for @createMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details (optional)'**
  String get createMoreDetails;

  /// No description provided for @srcWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get srcWhatsapp;

  /// No description provided for @srcFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get srcFacebook;

  /// No description provided for @srcInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get srcInstagram;

  /// No description provided for @srcReferral.
  ///
  /// In en, this message translates to:
  /// **'Referral'**
  String get srcReferral;

  /// No description provided for @srcWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get srcWebsite;

  /// No description provided for @srcPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone call'**
  String get srcPhone;

  /// No description provided for @srcWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get srcWalkIn;

  /// No description provided for @srcManual.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get srcManual;

  /// No description provided for @reqAgePreset.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} yrs'**
  String reqAgePreset(int min, int max);

  /// No description provided for @reqAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get reqAny;

  /// No description provided for @browseProfileNumber.
  ///
  /// In en, this message translates to:
  /// **'Search by Profile #'**
  String get browseProfileNumber;

  /// No description provided for @walkInStepDeenEducation.
  ///
  /// In en, this message translates to:
  /// **'Deen & Education'**
  String get walkInStepDeenEducation;

  /// No description provided for @walkInStepFamilyGuardian.
  ///
  /// In en, this message translates to:
  /// **'Family & Guardian'**
  String get walkInStepFamilyGuardian;

  /// No description provided for @walkInStepAboutPrefs.
  ///
  /// In en, this message translates to:
  /// **'About & Partner Preferences'**
  String get walkInStepAboutPrefs;

  /// No description provided for @walkInGuardianRelationLabel.
  ///
  /// In en, this message translates to:
  /// **'Guardian\'s relation to the client'**
  String get walkInGuardianRelationLabel;

  /// No description provided for @walkInMaritalKhula.
  ///
  /// In en, this message translates to:
  /// **'Khula'**
  String get walkInMaritalKhula;

  /// No description provided for @walkInEducationNA.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get walkInEducationNA;

  /// No description provided for @walkInEducationOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Write the education'**
  String get walkInEducationOtherHint;

  /// No description provided for @walkInHeightFeetInches.
  ///
  /// In en, this message translates to:
  /// **'{feet} ft {inches} in'**
  String walkInHeightFeetInches(String feet, String inches);

  /// No description provided for @walkInPrefMinAge.
  ///
  /// In en, this message translates to:
  /// **'Preferred Min Age'**
  String get walkInPrefMinAge;

  /// No description provided for @walkInPrefMaxAge.
  ///
  /// In en, this message translates to:
  /// **'Preferred Max Age'**
  String get walkInPrefMaxAge;

  /// No description provided for @walkInPrefSect.
  ///
  /// In en, this message translates to:
  /// **'Preferred Sect'**
  String get walkInPrefSect;

  /// No description provided for @walkInPrefMarital.
  ///
  /// In en, this message translates to:
  /// **'Preferred Marital Status'**
  String get walkInPrefMarital;

  /// No description provided for @walkInPickOneOrMoreOrAny.
  ///
  /// In en, this message translates to:
  /// **'Pick one or more, or Any.'**
  String get walkInPickOneOrMoreOrAny;

  /// No description provided for @walkInNeedBasics.
  ///
  /// In en, this message translates to:
  /// **'Gender, date of birth, marital status and city are required'**
  String get walkInNeedBasics;

  /// No description provided for @walkInNeedEducationOther.
  ///
  /// In en, this message translates to:
  /// **'Please write the education'**
  String get walkInNeedEducationOther;

  /// No description provided for @walkInNeedGuardian.
  ///
  /// In en, this message translates to:
  /// **'Please enter the guardian\'s name and choose their relation to the client'**
  String get walkInNeedGuardian;

  /// No description provided for @walkInNeedAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Please enter the preferred minimum and maximum age (18 to 100, max not below min)'**
  String get walkInNeedAgeRange;

  /// No description provided for @walkInNeedPrefSect.
  ///
  /// In en, this message translates to:
  /// **'Please choose a preferred sect, or Any'**
  String get walkInNeedPrefSect;

  /// No description provided for @walkInNeedPrefMarital.
  ///
  /// In en, this message translates to:
  /// **'Please choose a preferred marital status, or Any'**
  String get walkInNeedPrefMarital;

  /// No description provided for @walkInGenderFromAccount.
  ///
  /// In en, this message translates to:
  /// **'Taken from the client\'s account.'**
  String get walkInGenderFromAccount;

  /// No description provided for @inAppUpdateReady.
  ///
  /// In en, this message translates to:
  /// **'A new version of the app is downloaded.'**
  String get inAppUpdateReady;

  /// No description provided for @inAppUpdateInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get inAppUpdateInstall;

  /// No description provided for @feeUploadButton.
  ///
  /// In en, this message translates to:
  /// **'Upload fee receipt'**
  String get feeUploadButton;

  /// No description provided for @feeScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification fee receipt'**
  String get feeScreenTitle;

  /// No description provided for @feeToCollect.
  ///
  /// In en, this message translates to:
  /// **'Fee to collect: Rs {amount}'**
  String feeToCollect(String amount);

  /// No description provided for @feeScreenExplain.
  ///
  /// In en, this message translates to:
  /// **'Ask the client to pay, then upload the receipt they send you on WhatsApp. Admin checks it against the account and confirms it. Once confirmed, the profile is verified and the commission is yours.'**
  String get feeScreenExplain;

  /// No description provided for @feeMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get feeMethodLabel;

  /// No description provided for @feeMethodJazzcash.
  ///
  /// In en, this message translates to:
  /// **'JazzCash'**
  String get feeMethodJazzcash;

  /// No description provided for @feeMethodBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get feeMethodBank;

  /// No description provided for @feeMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get feeMethodCash;

  /// No description provided for @feeMethodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feeMethodOther;

  /// No description provided for @feeReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID (TID), optional'**
  String get feeReferenceLabel;

  /// No description provided for @feeReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'The receipt photo is enough. If you add the TID, copy it exactly.'**
  String get feeReferenceHint;

  /// No description provided for @feeReferenceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the transaction ID from the receipt.'**
  String get feeReferenceRequired;

  /// No description provided for @feePickReceipt.
  ///
  /// In en, this message translates to:
  /// **'Choose receipt picture'**
  String get feePickReceipt;

  /// No description provided for @feeReceiptChosen.
  ///
  /// In en, this message translates to:
  /// **'Receipt picture chosen'**
  String get feeReceiptChosen;

  /// No description provided for @feeReceiptRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose the receipt picture.'**
  String get feeReceiptRequired;

  /// No description provided for @feeGalleryError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the photo gallery. Allow photo access for this app in your phone\'s Settings, then try again.'**
  String get feeGalleryError;

  /// No description provided for @feeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send to admin'**
  String get feeSubmit;

  /// No description provided for @feeSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Receipt sent to admin'**
  String get feeSubmitted;

  /// No description provided for @feeSubmittedExplain.
  ///
  /// In en, this message translates to:
  /// **'Admin will check it and confirm. You will see the client turn Verified.'**
  String get feeSubmittedExplain;

  /// No description provided for @feeDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get feeDone;

  /// No description provided for @feeWaitingAdmin.
  ///
  /// In en, this message translates to:
  /// **'Receipt is with admin for confirmation.'**
  String get feeWaitingAdmin;

  /// No description provided for @feeRejectedReason.
  ///
  /// In en, this message translates to:
  /// **'Admin rejected the last receipt: {reason}'**
  String feeRejectedReason(String reason);

  /// No description provided for @feeHonestyNote.
  ///
  /// In en, this message translates to:
  /// **'Only upload a real receipt for money that was actually paid. Every receipt is checked against the account statement.'**
  String get feeHonestyNote;

  /// No description provided for @quickUpdateButton.
  ///
  /// In en, this message translates to:
  /// **'Call done? Update'**
  String get quickUpdateButton;

  /// No description provided for @quickUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update status & next call'**
  String get quickUpdateTitle;

  /// No description provided for @quickUpdateStatus.
  ///
  /// In en, this message translates to:
  /// **'New status'**
  String get quickUpdateStatus;

  /// No description provided for @quickUpdateNextCall.
  ///
  /// In en, this message translates to:
  /// **'Next call date'**
  String get quickUpdateNextCall;

  /// No description provided for @quickUpdateNoCallNeeded.
  ///
  /// In en, this message translates to:
  /// **'No next call is needed for this status.'**
  String get quickUpdateNoCallNeeded;

  /// No description provided for @quickUpdateNote.
  ///
  /// In en, this message translates to:
  /// **'What happened on the call? (optional)'**
  String get quickUpdateNote;

  /// No description provided for @quickUpdateSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get quickUpdateSave;

  /// No description provided for @quickUpdateSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Status and next call updated.'**
  String get quickUpdateSaved;

  /// No description provided for @followUpLate.
  ///
  /// In en, this message translates to:
  /// **'{count} days late'**
  String followUpLate(int count);

  /// No description provided for @followUpToday.
  ///
  /// In en, this message translates to:
  /// **'Call today'**
  String get followUpToday;

  /// No description provided for @followUpOn.
  ///
  /// In en, this message translates to:
  /// **'Next call: {date}'**
  String followUpOn(String date);

  /// No description provided for @followUpNone.
  ///
  /// In en, this message translates to:
  /// **'No call date'**
  String get followUpNone;

  /// No description provided for @leadStatusCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Lead status'**
  String get leadStatusCardTitle;

  /// No description provided for @clientsCallsDue.
  ///
  /// In en, this message translates to:
  /// **'Calls due'**
  String get clientsCallsDue;

  /// No description provided for @dashMyLeads.
  ///
  /// In en, this message translates to:
  /// **'My leads'**
  String get dashMyLeads;

  /// No description provided for @dashTapToSee.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to see its clients below'**
  String get dashTapToSee;

  /// No description provided for @dashSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get dashSeeAll;

  /// No description provided for @dashPanelEmpty.
  ///
  /// In en, this message translates to:
  /// **'No clients here right now.'**
  String get dashPanelEmpty;

  /// No description provided for @pickerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get pickerDone;

  /// No description provided for @applyAgeTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose your date of birth; the age is filled in for you'**
  String get applyAgeTapHint;

  /// No description provided for @applyDobTitle.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get applyDobTitle;

  /// No description provided for @phoneFormatHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0300 1234567 or +44 7700 900123'**
  String get phoneFormatHint;

  /// No description provided for @phoneInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a correct mobile number (Pakistan: 03XX XXXXXXX; abroad: with the country code, e.g. +44)'**
  String get phoneInvalidMessage;

  /// No description provided for @cnicFormatHint.
  ///
  /// In en, this message translates to:
  /// **'13 digits, dashes are added for you'**
  String get cnicFormatHint;

  /// No description provided for @cnicInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'CNIC must have 13 digits'**
  String get cnicInvalidMessage;

  /// No description provided for @callButton.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callButton;

  /// No description provided for @callOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the phone dialer.'**
  String get callOpenFailed;

  /// No description provided for @closeRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Close request waiting for the admin'**
  String get closeRequestPending;

  /// No description provided for @closeRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Admin did not approve the close: keep working on this lead.'**
  String get closeRequestRejected;

  /// No description provided for @closeRequestApproved.
  ///
  /// In en, this message translates to:
  /// **'Admin approved the close.'**
  String get closeRequestApproved;

  /// No description provided for @closeRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Close request sent to the admin. The lead stays open until it is approved.'**
  String get closeRequestSent;

  /// No description provided for @closeNeedsApproval.
  ///
  /// In en, this message translates to:
  /// **'Closing needs the admin\'s approval. Write why (at least 10 letters); the admin may call the client to check.'**
  String get closeNeedsApproval;

  /// No description provided for @closeReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Why should this lead be closed?'**
  String get closeReasonLabel;

  /// No description provided for @closeReasonTooShort.
  ///
  /// In en, this message translates to:
  /// **'Write the reason for closing (at least 10 letters).'**
  String get closeReasonTooShort;

  /// No description provided for @followUpRules.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 follow-ups per lead, each at most 30 days ahead. After that the admin decides.'**
  String get followUpRules;

  /// No description provided for @clientDetailsLocked.
  ///
  /// In en, this message translates to:
  /// **'The client\'s name, phone, email, gender and source come from the office and cannot be changed. If something is wrong, ask the admin. An empty one you can fill.'**
  String get clientDetailsLocked;

  /// No description provided for @followUpCount.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups: {count} of {limit}'**
  String followUpCount(int count, int limit);

  /// No description provided for @notesAppendOnly.
  ///
  /// In en, this message translates to:
  /// **'Add your note after the existing text; what is already written stays.'**
  String get notesAppendOnly;

  /// No description provided for @interestsTabReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get interestsTabReceived;

  /// No description provided for @interestsTabSent.
  ///
  /// In en, this message translates to:
  /// **'Sent by my clients'**
  String get interestsTabSent;

  /// No description provided for @interestFor.
  ///
  /// In en, this message translates to:
  /// **'Proposal for {name}'**
  String interestFor(String name);

  /// No description provided for @interestFrom.
  ///
  /// In en, this message translates to:
  /// **'Interest from'**
  String get interestFrom;

  /// No description provided for @interestSentBy.
  ///
  /// In en, this message translates to:
  /// **'{name} sent interest to'**
  String interestSentBy(String name);

  /// No description provided for @interestAgeCity.
  ///
  /// In en, this message translates to:
  /// **'{age} yrs · {city}'**
  String interestAgeCity(String age, String city);

  /// No description provided for @interestViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get interestViewProfile;

  /// No description provided for @interestOpenClient.
  ///
  /// In en, this message translates to:
  /// **'Open client'**
  String get interestOpenClient;

  /// No description provided for @interestVerifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'✓ Verified'**
  String get interestVerifiedBadge;

  /// No description provided for @interestAskFamilyHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the client or family first, then accept or decline.'**
  String get interestAskFamilyHint;

  /// No description provided for @interestAcceptConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept for {name}?'**
  String interestAcceptConfirmTitle(String name);

  /// No description provided for @interestAcceptConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Did the client or family agree? Guardian contact details will open for both sides.'**
  String get interestAcceptConfirmBody;

  /// No description provided for @interestDeclineConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline for {name}?'**
  String interestDeclineConfirmTitle(String name);

  /// No description provided for @interestDeclineConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Did the client or family say no? The other side will be told.'**
  String get interestDeclineConfirmBody;

  /// No description provided for @interestStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for answer'**
  String get interestStatusPending;

  /// No description provided for @interestStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get interestStatusAccepted;

  /// No description provided for @interestStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get interestStatusDeclined;

  /// No description provided for @interestsSentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your clients sent no interests in the last 60 days.'**
  String get interestsSentEmpty;

  /// No description provided for @moreSetPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add your photo'**
  String get moreSetPhoto;

  /// No description provided for @moreChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get moreChangePhoto;

  /// No description provided for @morePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Clients and the office see this picture.'**
  String get morePhotoHint;

  /// No description provided for @morePhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get morePhotoCamera;

  /// No description provided for @morePhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get morePhotoGallery;

  /// No description provided for @morePhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the picture. Please try again.'**
  String get morePhotoFailed;

  /// No description provided for @reopenRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My reopen requests'**
  String get reopenRequestsTitle;

  /// No description provided for @reopenRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Closed clients you asked to reopen, and the admin\'s answer (last 60 days).'**
  String get reopenRequestsHint;

  /// No description provided for @reopenRequestsChip.
  ///
  /// In en, this message translates to:
  /// **'Reopen requests'**
  String get reopenRequestsChip;

  /// No description provided for @reopenStatePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the admin'**
  String get reopenStatePending;

  /// No description provided for @reopenStateApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get reopenStateApproved;

  /// No description provided for @reopenStateRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get reopenStateRejected;

  /// No description provided for @reopenStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get reopenStateCancelled;

  /// No description provided for @reopenAdminNote.
  ///
  /// In en, this message translates to:
  /// **'Admin: {note}'**
  String reopenAdminNote(String note);

  /// No description provided for @reopenAskedOn.
  ///
  /// In en, this message translates to:
  /// **'Asked {date}'**
  String reopenAskedOn(String date);

  /// No description provided for @reopenOpenClient.
  ///
  /// In en, this message translates to:
  /// **'Open client'**
  String get reopenOpenClient;

  /// No description provided for @reopenRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no reopen requests.'**
  String get reopenRequestsEmpty;

  /// No description provided for @attendanceConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'How your work is recorded'**
  String get attendanceConsentTitle;

  /// No description provided for @attendanceConsentText.
  ///
  /// In en, this message translates to:
  /// **'While you work, the app records your activity: Online / Break / Offline, calls and status changes. Office counselors share their location only when they press Online. Nothing is tracked in secret.'**
  String get attendanceConsentText;

  /// No description provided for @attendanceIUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get attendanceIUnderstand;

  /// No description provided for @attendanceNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get attendanceNotNow;

  /// No description provided for @attendanceLocationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Turn on location so we can check you are at the office, then press Online again.'**
  String get attendanceLocationNeeded;

  /// No description provided for @attendanceBreakWhy.
  ///
  /// In en, this message translates to:
  /// **'Why are you taking a break?'**
  String get attendanceBreakWhy;

  /// No description provided for @attendanceYouAreOnline.
  ///
  /// In en, this message translates to:
  /// **'You are Online'**
  String get attendanceYouAreOnline;

  /// No description provided for @attendanceOnlineSub.
  ///
  /// In en, this message translates to:
  /// **'Your work time is counting.'**
  String get attendanceOnlineSub;

  /// No description provided for @attendanceOnBreak.
  ///
  /// In en, this message translates to:
  /// **'On a break'**
  String get attendanceOnBreak;

  /// No description provided for @attendanceYouAreOffline.
  ///
  /// In en, this message translates to:
  /// **'You are Offline'**
  String get attendanceYouAreOffline;

  /// No description provided for @attendanceOfflineSub.
  ///
  /// In en, this message translates to:
  /// **'Press Online when you start work.'**
  String get attendanceOfflineSub;

  /// No description provided for @attendanceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get attendanceOnline;

  /// No description provided for @attendanceBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get attendanceBreak;

  /// No description provided for @attendanceOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get attendanceOffline;

  /// No description provided for @todayLeadsGiven.
  ///
  /// In en, this message translates to:
  /// **'Given today'**
  String get todayLeadsGiven;

  /// No description provided for @todayLeadsTouched.
  ///
  /// In en, this message translates to:
  /// **'Touched today'**
  String get todayLeadsTouched;

  /// No description provided for @todayVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified today'**
  String get todayVerified;

  /// No description provided for @todayFollowUpsLeft.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups left'**
  String get todayFollowUpsLeft;

  /// No description provided for @clientsGivenToday.
  ///
  /// In en, this message translates to:
  /// **'Given today'**
  String get clientsGivenToday;

  /// No description provided for @clientsChangedToday.
  ///
  /// In en, this message translates to:
  /// **'Changed today'**
  String get clientsChangedToday;

  /// No description provided for @myWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'My work'**
  String get myWorkTitle;

  /// No description provided for @myWorkToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get myWorkToday;

  /// No description provided for @myWorkComparedWith.
  ///
  /// In en, this message translates to:
  /// **'Compared with {dates}'**
  String myWorkComparedWith(String dates);

  /// No description provided for @myWorkVerifiedTarget.
  ///
  /// In en, this message translates to:
  /// **'Verified against your target'**
  String get myWorkVerifiedTarget;

  /// No description provided for @myWorkTargetPerDay.
  ///
  /// In en, this message translates to:
  /// **'Target: {n} verified a day.'**
  String myWorkTargetPerDay(int n);

  /// No description provided for @myWorkWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened in this period'**
  String get myWorkWhatHappened;

  /// No description provided for @myWorkRightNow.
  ///
  /// In en, this message translates to:
  /// **'Your leads right now'**
  String get myWorkRightNow;

  /// No description provided for @myWorkOverdue.
  ///
  /// In en, this message translates to:
  /// **'{n} calls are late (date passed)'**
  String myWorkOverdue(int n);

  /// No description provided for @myWorkBefore.
  ///
  /// In en, this message translates to:
  /// **'before: {n}'**
  String myWorkBefore(int n);

  /// No description provided for @clientsTotal.
  ///
  /// In en, this message translates to:
  /// **'{n} clients'**
  String clientsTotal(int n);

  /// No description provided for @clientsMetricNote.
  ///
  /// In en, this message translates to:
  /// **'Only clients still with you are listed; closed or moved ones are counted on the dashboard but not shown.'**
  String get clientsMetricNote;

  /// No description provided for @clientsClearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear filter'**
  String get clientsClearFilter;

  /// No description provided for @verifyQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify queue'**
  String get verifyQueueTitle;

  /// No description provided for @verifyQueueSub.
  ///
  /// In en, this message translates to:
  /// **'Check receipts and profiles; the admin verifies.'**
  String get verifyQueueSub;

  /// No description provided for @verifyQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting. Every client with a receipt is verified.'**
  String get verifyQueueEmpty;

  /// No description provided for @verifyHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get verifyHowItWorks;

  /// No description provided for @verifyStep1.
  ///
  /// In en, this message translates to:
  /// **'Open the receipt: is the amount right, is the transaction ID real, is it not used on another profile?'**
  String get verifyStep1;

  /// No description provided for @verifyStep2.
  ///
  /// In en, this message translates to:
  /// **'Check the profile: name, age, city and photo look real?'**
  String get verifyStep2;

  /// No description provided for @verifyStep3.
  ///
  /// In en, this message translates to:
  /// **'All good: press \"Checked\". Something wrong: press \"Problem\" and write what.'**
  String get verifyStep3;

  /// No description provided for @verifyStep4.
  ///
  /// In en, this message translates to:
  /// **'The admin then confirms the payment and verifies the profile.'**
  String get verifyStep4;

  /// No description provided for @verifyCheckedAllGood.
  ///
  /// In en, this message translates to:
  /// **'Checked, all good'**
  String get verifyCheckedAllGood;

  /// No description provided for @verifyChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get verifyChecked;

  /// No description provided for @verifyProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get verifyProblem;

  /// No description provided for @verifyNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get verifyNoteOptional;

  /// No description provided for @verifyProblemHint.
  ///
  /// In en, this message translates to:
  /// **'What is wrong? e.g. amount is less, receipt is old, photo is not real'**
  String get verifyProblemHint;

  /// No description provided for @verifyProblemTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please write what is wrong (at least 5 letters).'**
  String get verifyProblemTooShort;

  /// No description provided for @verifyYears.
  ///
  /// In en, this message translates to:
  /// **'yrs'**
  String get verifyYears;

  /// No description provided for @verifyEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get verifyEditProfile;

  /// No description provided for @verifyCounselor.
  ///
  /// In en, this message translates to:
  /// **'Counselor'**
  String get verifyCounselor;

  /// No description provided for @verifyRef.
  ///
  /// In en, this message translates to:
  /// **'Ref'**
  String get verifyRef;

  /// No description provided for @verifyPaymentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed by admin'**
  String get verifyPaymentConfirmed;

  /// No description provided for @verifyPaymentNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment not confirmed yet'**
  String get verifyPaymentNotConfirmed;

  /// No description provided for @verifyDuplicateReceipt.
  ///
  /// In en, this message translates to:
  /// **'This receipt or transaction ID is also on another profile.'**
  String get verifyDuplicateReceipt;

  /// No description provided for @verifySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get verifySave;

  /// No description provided for @verifySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get verifySaved;

  /// No description provided for @closeReasonWrongNumber.
  ///
  /// In en, this message translates to:
  /// **'Wrong number'**
  String get closeReasonWrongNumber;

  /// No description provided for @closeReasonNotInterested.
  ///
  /// In en, this message translates to:
  /// **'Not interested'**
  String get closeReasonNotInterested;

  /// No description provided for @closeReasonNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'Phone always off / no answer'**
  String get closeReasonNoAnswer;

  /// No description provided for @closeReasonMarried.
  ///
  /// In en, this message translates to:
  /// **'Already married / rishta done'**
  String get closeReasonMarried;

  /// No description provided for @factsNoProfile.
  ///
  /// In en, this message translates to:
  /// **'No profile yet'**
  String get factsNoProfile;

  /// No description provided for @factsProfileDeleted.
  ///
  /// In en, this message translates to:
  /// **'Profile deleted'**
  String get factsProfileDeleted;

  /// No description provided for @factsFeeDue.
  ///
  /// In en, this message translates to:
  /// **'Fee due'**
  String get factsFeeDue;

  /// No description provided for @factsFeeSent.
  ///
  /// In en, this message translates to:
  /// **'Fee sent, admin checking'**
  String get factsFeeSent;

  /// No description provided for @factsPackagePaymentSent.
  ///
  /// In en, this message translates to:
  /// **'Package payment sent'**
  String get factsPackagePaymentSent;

  /// No description provided for @factsMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get factsMatched;

  /// No description provided for @factsProposalSent.
  ///
  /// In en, this message translates to:
  /// **'Proposal sent'**
  String get factsProposalSent;

  /// No description provided for @factsShortlisted.
  ///
  /// In en, this message translates to:
  /// **'Shortlisted ({n})'**
  String factsShortlisted(int n);

  /// No description provided for @factsRequirementsSet.
  ///
  /// In en, this message translates to:
  /// **'Requirements set'**
  String get factsRequirementsSet;

  /// No description provided for @factsGivenOn.
  ///
  /// In en, this message translates to:
  /// **'given {date}'**
  String factsGivenOn(String date);

  /// No description provided for @factsMakeProfile.
  ///
  /// In en, this message translates to:
  /// **'Make profile'**
  String get factsMakeProfile;

  /// No description provided for @factsCompleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete profile'**
  String get factsCompleteProfile;

  /// No description provided for @newNikahProfile.
  ///
  /// In en, this message translates to:
  /// **'New Nikah Profile'**
  String get newNikahProfile;

  /// No description provided for @newNikahProfileSteps.
  ///
  /// In en, this message translates to:
  /// **'Step 1: who the client is. Step 2: the profile wizard opens with these details filled in, and the profile is linked to this client.'**
  String get newNikahProfileSteps;

  /// No description provided for @newNikahProfileNext.
  ///
  /// In en, this message translates to:
  /// **'Next: profile wizard →'**
  String get newNikahProfileNext;

  /// No description provided for @paymentAccountsCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all account details'**
  String get paymentAccountsCopyAll;

  /// No description provided for @paymentAccountsAllCopied.
  ///
  /// In en, this message translates to:
  /// **'All account details copied. Paste them on WhatsApp.'**
  String get paymentAccountsAllCopied;

  /// No description provided for @okLabel.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okLabel;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted'**
  String get deleteAccountWarningTitle;

  /// No description provided for @deleteAccountWarningBody.
  ///
  /// In en, this message translates to:
  /// **'You are logged out on every device and can no longer work as a Nikah Counselor with this account. Your data is kept safe for 30 days: log in again in that time to bring your account back. After 30 days it is deleted for good. Ask for any approved commission before you delete.'**
  String get deleteAccountWarningBody;

  /// No description provided for @deleteAccountPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get deleteAccountPasswordLabel;

  /// No description provided for @deleteAccountTypeDeleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get deleteAccountTypeDeleteLabel;

  /// No description provided for @deleteAccountPasswordNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm.'**
  String get deleteAccountPasswordNeeded;

  /// No description provided for @deleteAccountTypeDelete.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm.'**
  String get deleteAccountTypeDelete;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You can still bring it back by logging in within 30 days.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @deleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get deleteAccountDoneTitle;

  /// No description provided for @dailyReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s report'**
  String get dailyReportTitle;

  /// No description provided for @dailyReportSub.
  ///
  /// In en, this message translates to:
  /// **'Today\'s work is filled in by itself. Write one line about your day, then you go Offline.'**
  String get dailyReportSub;

  /// No description provided for @dailyReportNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'One line about your day'**
  String get dailyReportNoteLabel;

  /// No description provided for @dailyReportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Called 12 clients, 2 will send the fee tomorrow'**
  String get dailyReportNoteHint;

  /// No description provided for @dailyReportNoteNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write one line about your day.'**
  String get dailyReportNoteNeeded;

  /// No description provided for @dailyReportSendAndGoOffline.
  ///
  /// In en, this message translates to:
  /// **'Send report & go Offline'**
  String get dailyReportSendAndGoOffline;

  /// No description provided for @withdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw commission'**
  String get withdrawTitle;

  /// No description provided for @withdrawAvailable.
  ///
  /// In en, this message translates to:
  /// **'Ready to withdraw: {amount}'**
  String withdrawAvailable(String amount);

  /// No description provided for @withdrawMinimum.
  ///
  /// In en, this message translates to:
  /// **'You can withdraw once it reaches {amount}.'**
  String withdrawMinimum(String amount);

  /// No description provided for @withdrawRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} more to reach the minimum.'**
  String withdrawRemaining(String amount);

  /// No description provided for @withdrawButton.
  ///
  /// In en, this message translates to:
  /// **'Withdraw {amount}'**
  String withdrawButton(String amount);

  /// No description provided for @withdrawWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your request for {amount} is with the office. The money will be sent soon.'**
  String withdrawWaiting(String amount);

  /// No description provided for @withdrawHistory.
  ///
  /// In en, this message translates to:
  /// **'Past withdrawals'**
  String get withdrawHistory;

  /// No description provided for @withdrawPaidRef.
  ///
  /// In en, this message translates to:
  /// **'Paid · Ref: {ref}'**
  String withdrawPaidRef(String ref);

  /// No description provided for @withdrawRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved: {reason}'**
  String withdrawRejected(String reason);

  /// No description provided for @withdrawWhereToSend.
  ///
  /// In en, this message translates to:
  /// **'Where should we send the money?'**
  String get withdrawWhereToSend;

  /// No description provided for @withdrawMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get withdrawMethod;

  /// No description provided for @withdrawBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get withdrawBank;

  /// No description provided for @withdrawAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account title (name)'**
  String get withdrawAccountTitle;

  /// No description provided for @withdrawAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account / mobile number'**
  String get withdrawAccountNumber;

  /// No description provided for @withdrawBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get withdrawBankName;

  /// No description provided for @withdrawDetailsNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the method, name and account number.'**
  String get withdrawDetailsNeeded;

  /// No description provided for @withdrawSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get withdrawSend;

  /// No description provided for @withdrawSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent.'**
  String get withdrawSent;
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
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
