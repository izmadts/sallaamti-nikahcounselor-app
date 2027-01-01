// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Sallaamti Nikah Counselor';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get english => 'English';

  @override
  String get urdu => 'اردو';

  @override
  String get continueLabel => 'Continue';

  @override
  String get loginTitle => 'Nikah Counselor Login';

  @override
  String get loginSubtitle =>
      'Sign in with the credentials you were given when you were certified.';

  @override
  String get emailOrPhone => 'Email or Phone';

  @override
  String get password => 'Password';

  @override
  String get loginButton => 'Log In';

  @override
  String get notCounselorAccount =>
      'This account isn\'t a Nikah Counselor account. Contact Sallaamti if you believe this is a mistake.';

  @override
  String get logout => 'Log Out';

  @override
  String get noAccountYet => 'Not a counselor yet?';

  @override
  String get applyHere => 'Apply Here';

  @override
  String get pendingApprovalTitle => 'Application Under Review';

  @override
  String get pendingApprovalMessage =>
      'Your application is still being reviewed by our team. You\'ll get full access to the app as soon as you\'re certified.';

  @override
  String get pendingApprovalContactWhatsapp => 'Contact Support on WhatsApp';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get forgotPasswordTitle => 'Reset Password';

  @override
  String get forgotPasswordIntro =>
      'Enter the email address on your counselor account and we\'ll send you a 6-digit reset code.';

  @override
  String get sendResetCode => 'Send Reset Code';

  @override
  String resetCodeSentTo(String email) {
    return 'We\'ve sent a 6-digit code to $email, if that address is registered. It expires in 10 minutes.';
  }

  @override
  String get resetCode => 'Reset Code';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get resetPasswordButton => 'Reset Password';

  @override
  String get resendCode => 'Resend Code';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get passwordsDoNotMatch => 'Those passwords don\'t match.';

  @override
  String get passwordTooShort => 'Use at least 8 characters.';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get backToLogin => 'Back to log in';

  @override
  String get useADifferentEmail => 'Use a different email';

  @override
  String get applyTitle => 'Become a Nikah Counselor';

  @override
  String get applySubtitle =>
      'Fill this out and our team will review your application. Once approved and certified, you\'ll be able to log in and start working.';

  @override
  String get applyWhatsappLabel => 'WhatsApp Number (if different)';

  @override
  String get applyAgeLabel => 'Age';

  @override
  String get applyMaritalStatusLabel => 'Marital Status';

  @override
  String get applyQualificationLabel => 'Qualification';

  @override
  String get applySelfieLabel => 'Selfie Photo';

  @override
  String get applyAreaLabel => 'City';

  @override
  String get applyAddressLabel => 'Address';

  @override
  String get applyPayoutTitle => 'Commission Payout Details';

  @override
  String get applyPayoutSubtitle =>
      'This is where we\'ll send your commission once you\'re certified.';

  @override
  String get applyPayoutTitleLabel => 'Account Title';

  @override
  String get applyPayoutNumberLabel => 'Account / Mobile Number';

  @override
  String get applyPayoutBankLabel => 'Bank Name';

  @override
  String get applyConsentText =>
      'I consent to Sallaamti verifying my identity and processing my application.';

  @override
  String get applyTermsText =>
      'I agree to the Nikah Counselor terms and code of conduct.';

  @override
  String get applyReadCodeOfConduct => 'Read the Code of Conduct';

  @override
  String get applyPasswordSectionTitle => 'Choose a Login Password';

  @override
  String get applyPasswordSectionSubtitle =>
      'For logging into the website and this app once you\'re certified.';

  @override
  String get applyConfirmPasswordLabel => 'Confirm Password';

  @override
  String get applyPasswordTooShort => 'Password must be at least 8 characters.';

  @override
  String get applyPasswordMismatch => 'Passwords do not match.';

  @override
  String get applyConsentRequired =>
      'Please accept both checkboxes to continue.';

  @override
  String get applyPhotosRequired => 'Please add your selfie photo.';

  @override
  String get applySelfieStillUploading =>
      'Your selfie is still uploading. Please wait a moment.';

  @override
  String get applyInvalidNumber => 'Enter a valid number.';

  @override
  String get applySubmit => 'Submit Application';

  @override
  String get applySubmitted =>
      'Thank you! Your application has been received. Our team will review it and be in touch soon.';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get statNewLeads => 'New Leads';

  @override
  String get statFollowUpsDue => 'Calls Due Today';

  @override
  String get statRegistered => 'Registered';

  @override
  String get statActiveBatches => 'Active Batches';

  @override
  String get statAwaitingResponse => 'Awaiting Response';

  @override
  String get statInterestedThisWeek => 'Interested This Week';

  @override
  String get followUpsDueTitle => 'Calls Due Today';

  @override
  String get recentActivityTitle => 'Recent Activity';

  @override
  String get noFollowUpsDue => 'No calls due today.';

  @override
  String get noRecentActivity => 'No activity yet.';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navClients => 'Clients';

  @override
  String get navBrowse => 'Browse';

  @override
  String get navInterests => 'Interests';

  @override
  String get navMore => 'More';

  @override
  String get clientsTitle => 'My Clients';

  @override
  String get clientsSearchHint => 'Number in any form, name, city or #';

  @override
  String get clientsFilterStatus => 'Status';

  @override
  String get clientsAll => 'All';

  @override
  String get clientsAddNew => 'Add Client';

  @override
  String get clientsEmpty => 'No clients yet. Add your first one.';

  @override
  String get clientNameLabel => 'Full Name';

  @override
  String get clientGenderLabel => 'Gender';

  @override
  String get clientPhoneLabel => 'Phone';

  @override
  String get clientEmailLabel => 'Email';

  @override
  String get clientLookingForLabel => 'Registering For';

  @override
  String get clientSourceLabel => 'Source';

  @override
  String get clientStatusLabel => 'Status';

  @override
  String get clientNotesLabel => 'Notes';

  @override
  String get clientFollowUpLabel => 'Next Follow-up';

  @override
  String get clientSave => 'Save';

  @override
  String get clientSaved => 'Client saved.';

  @override
  String get clientTabOverview => 'Overview';

  @override
  String get clientTabRequirements => 'Requirements';

  @override
  String get clientTabShortlist => 'Shortlist';

  @override
  String get clientTabConsent => 'Consent';

  @override
  String get clientTabBatches => 'Proposals';

  @override
  String get convertToProfile => 'Register Nikah Profile';

  @override
  String get profileAlreadyLinked => 'Nikah profile linked';

  @override
  String get viewProfile => 'View Profile';

  @override
  String get requirementsSaved => 'Requirements saved.';

  @override
  String get shortlistTitle => 'Shortlist';

  @override
  String get shortlistEmpty => 'No candidates shortlisted yet.';

  @override
  String get shortlistAdd => 'Add to Shortlist';

  @override
  String get shortlistRemove => 'Remove';

  @override
  String get shortlistShare => 'Share on WhatsApp';

  @override
  String get shortlistMarkFinal => 'Mark Final';

  @override
  String get shortlistMarkFinalExplain =>
      'Records the client\'s consent and moves this candidate straight into Proposals.';

  @override
  String get shortlistFinalized => 'Candidate finalized. Moved to Proposals.';

  @override
  String get shortlistNoteLabel => 'Note (optional)';

  @override
  String get consentTitle => 'Consent';

  @override
  String get consentRecord => 'Record Consent';

  @override
  String get consentRequest => 'Request via Link';

  @override
  String get consentRevoke => 'Revoke';

  @override
  String get consentTypeLabel => 'Consent Type';

  @override
  String get consentMethodLabel => 'How Obtained';

  @override
  String get consentActive => 'Active';

  @override
  String get consentRevoked => 'Revoked';

  @override
  String get consentPending => 'Waiting on client';

  @override
  String get loginPasswordTitle => 'Client Login Password';

  @override
  String get loginPasswordExplain =>
      'Set a temporary password so this client can log into the Sallaamti app themselves. They\'ll be prompted to choose their own on first login.';

  @override
  String get loginPasswordSet => 'Set Login Password';

  @override
  String get loginPasswordFieldLabel => 'Temporary Password';

  @override
  String get loginPasswordGenerateButton => 'Generate Strong Password';

  @override
  String get loginPasswordCopyButton => 'Copy';

  @override
  String get loginPasswordCopied => 'Copied to clipboard';

  @override
  String get loginPasswordConfirmButton => 'Set Password';

  @override
  String get loginPasswordSuccess =>
      'Password set. Share it with the client now.';

  @override
  String get newCredentialsTitle => 'New Client Credentials: Send This Now';

  @override
  String get newCredentialsExplain =>
      'Shown once. Copy and send it now. If you miss it, use \"Set Login Password\" below to set a new one.';

  @override
  String get newCredentialsCopy => 'Copy Credentials';

  @override
  String get newCredentialsCopied => 'Copied. Paste it into WhatsApp now';

  @override
  String get newCredentialsOpenStore => 'Open Play Store Link';

  @override
  String get batchesTitle => 'Proposal Batches';

  @override
  String get batchesNew => 'New Batch';

  @override
  String get batchAddCandidate => 'Add Candidate';

  @override
  String get batchSend => 'Send Batch';

  @override
  String get batchStatusDraft => 'Draft';

  @override
  String get batchStatusSent => 'Sent';

  @override
  String get batchStatusPendingApproval => '⏳ Waiting for approval';

  @override
  String get batchFinalMatchTitle => 'Final Match: Client Interested';

  @override
  String get shareLink => 'Share Link';

  @override
  String get regenerateLink => 'Regenerate Link';

  @override
  String get walkInWizardTitle => 'Register Nikah Profile';

  @override
  String get walkInStepAccount => 'Account';

  @override
  String get walkInStepBasic => 'Basic Details';

  @override
  String get walkInStepFamily => 'Family';

  @override
  String get walkInStepDeen => 'Religious Practice';

  @override
  String get walkInStepAbout => 'About';

  @override
  String get walkInStepPayment => 'Payment';

  @override
  String get walkInIdentifierLabel =>
      'Client\'s Email or Phone (for their login)';

  @override
  String get walkInDateOfBirthLabel => 'Date of Birth';

  @override
  String get walkInCityLabel => 'City';

  @override
  String get walkInGuardianNameLabel => 'Guardian Name';

  @override
  String get walkInGuardianContactLabel => 'Guardian Contact';

  @override
  String get walkInCnicNumberLabel => 'CNIC Number';

  @override
  String get walkInSaveStep => 'Save & Continue';

  @override
  String get walkInFinish => 'Finish';

  @override
  String get walkInPaymentMethodLabel => 'Payment Method';

  @override
  String get walkInPaymentReferenceLabel => 'Reference (optional)';

  @override
  String get walkInPaymentScreenshotLabel => 'Payment Screenshot';

  @override
  String get walkInSubmitPayment => 'Submit Payment';

  @override
  String get browseTitle => 'Browse Profiles';

  @override
  String get browseFilterGender => 'Gender';

  @override
  String get browseFilterCity => 'City';

  @override
  String get browseFilterSect => 'Sect';

  @override
  String get browseFilterMaritalStatus => 'Marital Status';

  @override
  String get browseRequestContact => 'Request Contact Details';

  @override
  String get browseRequestSent => 'Contact request sent to admin for review.';

  @override
  String get browseEmpty => 'No profiles match these filters.';

  @override
  String get interestsTitle => 'Mutual Interest Inbox';

  @override
  String get interestsEmpty => 'No pending interests right now.';

  @override
  String get interestAccept => 'Accept';

  @override
  String get interestDecline => 'Decline';

  @override
  String get commissionTitle => 'My Commission';

  @override
  String get commissionPending => 'Pending';

  @override
  String get commissionApproved => 'Approved';

  @override
  String get commissionPaid => 'Paid';

  @override
  String get commissionEmpty => 'No commission entries yet.';

  @override
  String get commissionFlagged => 'Flagged';

  @override
  String get performanceTitle => 'My Performance';

  @override
  String get performanceQualityScore => 'Quality Score';

  @override
  String get performanceVerificationRate => 'Verification Rate';

  @override
  String get performancePaidConversion => 'Paid Conversion';

  @override
  String get performanceCompliance => 'Compliance';

  @override
  String get performanceCommissionEarned => 'Total Commission Earned';

  @override
  String performanceNextLevel(String level) {
    return 'Next Level: $level';
  }

  @override
  String get performanceMaxLevel => 'You\'ve reached the top level 🎉';

  @override
  String get performanceVerifiedProfiles => 'Verified profiles';

  @override
  String get performanceDaysAsCounselor => 'Days as counselor';

  @override
  String get performanceCommissionByLevel => 'Commission by Level';

  @override
  String get performanceCommissionByLevelSubtitle =>
      'Package commission rate, set by admin, updates automatically as you level up.';

  @override
  String get performanceCurrentLevelTag => 'Your level';

  @override
  String get performanceNotCertifiedYet =>
      'Your Nikah Counselor certification isn\'t on file yet. Contact your admin if this looks wrong.';

  @override
  String get referralTitle => 'My Referral';

  @override
  String get referralCode => 'Counselor Code';

  @override
  String get referralLink => 'Referral Link';

  @override
  String get referralCopy => 'Copy Link';

  @override
  String get referralShare => 'Share';

  @override
  String get referralCount => 'Referred Registrations';

  @override
  String get applicationTitle => 'My Certification';

  @override
  String get applicationLevel => 'Level';

  @override
  String get applicationCounselorCode => 'Counselor ID';

  @override
  String get applicationAgreementAccepted => 'Agreement & NDA Accepted';

  @override
  String get applicationNotAccepted => 'Not yet accepted';

  @override
  String get certificateTitle => 'Nikah Counselor ID Card';

  @override
  String get certificateDownload => 'Download Certificate PDF';

  @override
  String get certificateCardSectionTitle => 'Physical Card';

  @override
  String certificateCardRequested(String date) {
    return 'Requested $date, admin will print and mail it';
  }

  @override
  String certificateCardDispatched(String date) {
    return 'Dispatched $date';
  }

  @override
  String get certificateRequestCard => 'Request Card Dispatch';

  @override
  String get paymentAccountsTitle => 'Sallaamti Bank Accounts';

  @override
  String get paymentAccountsSubtitle =>
      'Share these with a client paying by JazzCash, EasyPaisa, or bank transfer.';

  @override
  String get paymentAccountsCopied => 'Copied to clipboard';

  @override
  String get paymentAccountsEmpty => 'No payment accounts are configured yet.';

  @override
  String get packagesTitle => 'Nikah Packages';

  @override
  String get packagesSubtitle =>
      'The current packages and what each one includes, same details a client sees when choosing one.';

  @override
  String get packagesEmpty => 'No packages are configured yet.';

  @override
  String get packagesOneTime => 'One-time';

  @override
  String packagesDays(int count) {
    return '$count days';
  }

  @override
  String get packagesUnlimitedProposals => 'Unlimited proposals';

  @override
  String packagesProposalLimit(int count) {
    return '$count proposals';
  }

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork =>
      'Couldn\'t connect. Check your internet connection.';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get loading => 'Loading…';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty =>
      'You\'re all caught up. Nothing needs your attention right now.';

  @override
  String get notificationsFollowUpsSection => 'Calls Due Today';

  @override
  String get notificationsActivitySection => 'Recent Activity';

  @override
  String get guideTitle => 'Nikah Counselor Guide';

  @override
  String get featureLockedTitle => 'Not unlocked yet';

  @override
  String get featureLockedMessage => 'This feature unlocks at your next stage.';

  @override
  String get moreTrainingGuide => 'Training Guide & Quiz';

  @override
  String get dashboardTrainingBanner =>
      '📘 Complete your Training Guide & take the Assessment to unlock more features';

  @override
  String get trainingGuideTitle => 'Training Guide';

  @override
  String get trainingGuideTakeAssessment => 'Take the Assessment';

  @override
  String get trainingQuizTitle => 'Assessment';

  @override
  String get trainingQuizSubmit => 'Submit';

  @override
  String trainingQuizScoreResult(int score, int total) {
    return 'You scored $score/$total';
  }

  @override
  String get trainingQuizPassed => 'Passed!';

  @override
  String get trainingQuizFailed =>
      'Not passed yet, read the guide again and retake the assessment any time.';

  @override
  String get trainingQuizPromoted =>
      '🎉 You\'re now Assessed, more features just unlocked!';

  @override
  String get trainingQuizViewAttempts => 'My past attempts';

  @override
  String get trainingQuizNoAttempts => 'No attempts yet.';

  @override
  String get trainingQuizRetake => 'Retake';

  @override
  String repMessageGeneral(String counselor) {
    return 'Assalam o Alaikum, I am Nikah Counselor $counselor. I need some help, please.';
  }

  @override
  String repMessageVerify(String counselor, String client, String profileId) {
    return 'Assalam o Alaikum, I am Nikah Counselor $counselor. Please get my client $client (Profile # $profileId) verified and complete their payment.';
  }

  @override
  String get whatsappOpenFailed => 'Could not open WhatsApp.';

  @override
  String get phoneCopied => 'Number copied';

  @override
  String get phoneTapToCopy => 'Tap to copy the number';

  @override
  String get vsNotRegistered => 'Not registered';

  @override
  String get vsPending => 'Verification pending';

  @override
  String get vsRejected => 'Verification rejected';

  @override
  String get vsVerified => 'Verified, start work';

  @override
  String get vsNotRegisteredExplain =>
      'This client is not registered yet. Make their profile first, then collect the verification fee.';

  @override
  String get vsRegisterButton => 'Register';

  @override
  String get vsPendingExplain =>
      'This client isn\'t verified yet. Don\'t send matches yet. Collect the fee and upload the receipt (CR checks, the admin verifies), or tell customer service.';

  @override
  String get vsTellRepresentative => 'Tell representative';

  @override
  String get vsRejectedExplain =>
      'This verification was rejected. Talk to customer service to find out why and fix it.';

  @override
  String get vsVerifiedExplain =>
      'Verified and paid. Ask their preferences, offer a package and find matches.';

  @override
  String get vsLockedTitle => 'Locked until verified';

  @override
  String get vsLockedExplain =>
      'Matches can only be chosen and sent once this client is verified.';

  @override
  String get helpWhatToDo => 'What to do here';

  @override
  String get helpBeCareful => 'Be careful';

  @override
  String get helpGotIt => 'Got it';

  @override
  String get helpStripLabel => 'What do I do here? Tap to see';

  @override
  String get clientTabProposals => 'Proposals';

  @override
  String get clientTabMessages => 'Messages';

  @override
  String get requirementsScreenTitle => 'Match preferences';

  @override
  String get reqMinAge => 'Minimum age';

  @override
  String get reqMaxAge => 'Maximum age';

  @override
  String get reqCity => 'Preferred city';

  @override
  String get reqSect => 'Preferred sect';

  @override
  String get reqEducation => 'Preferred education';

  @override
  String get reqMaritalStatus => 'Preferred marital status';

  @override
  String get reqIncome => 'Preferred income / business worth';

  @override
  String get reqOther => 'Other preferences';

  @override
  String reqFilledCount(int count) {
    return '$count preferences saved';
  }

  @override
  String get reqNotFilled => 'Not filled yet. Tap to ask the client';

  @override
  String get maritalNeverMarried => 'Never married';

  @override
  String get maritalDivorced => 'Divorced';

  @override
  String get maritalWidowed => 'Widowed';

  @override
  String get maritalSeparated => 'Separated';

  @override
  String get maritalMarried => 'Married';

  @override
  String get clientDetailsSection => 'Client\'s details (name, phone, status)';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get pkgActive => 'Package active';

  @override
  String get pkgUnderReview => 'Package payment under review';

  @override
  String get pkgUnderReviewSub => 'Admin will confirm shortly';

  @override
  String get pkgRejected => 'Package payment rejected';

  @override
  String get pkgRejectedSub => 'Submit a new payment';

  @override
  String get pkgNone => 'No package yet';

  @override
  String get shareProfileTitle => 'Send this profile to a match family';

  @override
  String get shareProfileSub =>
      'Profile number and details only, no name, phone or photo. Your number is added for contact.';

  @override
  String get shareProfileWhatsapp => 'WhatsApp / Share';

  @override
  String get shareProfileCopy => 'Copy';

  @override
  String get shareProfileCopied => 'Profile copied. Paste it in WhatsApp.';

  @override
  String get pkgNoneSub => 'Tell the client about the packages and select one';

  @override
  String get pkgRetry => 'Try again';

  @override
  String get pkgSelect => 'Select package';

  @override
  String get appInactiveTitle => 'Not using the member app';

  @override
  String get appInactiveSub => 'Talk on WhatsApp or by phone for now';

  @override
  String get appActiveTitle => 'Active in the member app';

  @override
  String appActiveSub(String time) {
    return 'Last seen $time';
  }

  @override
  String agoMinutes(int count) {
    return '$count min ago';
  }

  @override
  String agoHours(int count) {
    return '$count hr ago';
  }

  @override
  String agoDays(int count) {
    return '$count days ago';
  }

  @override
  String get shareCandidateTitle => 'Match profile';

  @override
  String get shareAge => 'Age';

  @override
  String get shareCity => 'City';

  @override
  String get shareMaritalStatus => 'Marital status';

  @override
  String get shareHeight => 'Height';

  @override
  String get shareSect => 'Sect';

  @override
  String get shareEducation => 'Education';

  @override
  String get shareProfession => 'Profession';

  @override
  String get shareFooter => 'Shared via Sallaamti Nikah Counselor';

  @override
  String candidateAgeCity(String age, String city) {
    return '$age yrs, $city';
  }

  @override
  String batchNumber(String number) {
    return 'Batch #$number';
  }

  @override
  String get proposalsEmpty =>
      'No proposals yet. In Shortlist, press \"Mark final\" on a match the client likes. It will appear here.';

  @override
  String get proposalInterested => 'Client is interested';

  @override
  String get proposalNotInterested => 'Client not interested';

  @override
  String get proposalAwaiting => 'Waiting for reply';

  @override
  String get proposalNotSent => 'Not sent yet';

  @override
  String get walkInNeedChildren =>
      'Please say whether the client has children.';

  @override
  String get walkInNeedLivingSituation =>
      'Please say who the client currently lives with.';

  @override
  String get walkInRegisteredTitle => 'Registration complete';

  @override
  String get walkInPendingExplain =>
      'Now the verification fee: if you collected it, upload the receipt on the client\'s page (CR checks it, the admin verifies). If not, press the button below to tell customer service. Don\'t send matches until the client is verified.';

  @override
  String get walkInFillPreferences => 'Fill match preferences now';

  @override
  String get walkInBackToClient => 'Back to client\'s page';

  @override
  String get walkInCnicNote =>
      'CNIC and photo aren\'t collected here, customer service collects them when they call the client to verify.';

  @override
  String profileNumber(String id) {
    return 'Profile #$id';
  }

  @override
  String get leadStatusNew => 'New';

  @override
  String get leadStatusLate => 'Late: no contact';

  @override
  String get leadStatusContacted => 'Follow-up';

  @override
  String get leadStatusReached => 'Contacted';

  @override
  String get leadStatusNoWhatsapp => 'No WhatsApp';

  @override
  String get leadStatusNotInterested => 'Not Interested';

  @override
  String get leadStatusWrongNumber => 'Wrong Number';

  @override
  String get leadStatusAccountCreated => 'Account Created';

  @override
  String get leadStatusPaymentPending => 'Profile · Payment Pending';

  @override
  String get leadStatusVerified => 'Verified';

  @override
  String get leadStatusClosed => 'Closed';

  @override
  String get perfPackagesSold => 'Packages sold';

  @override
  String get perfVerifiedClients => 'Verified clients';

  @override
  String get perfIntroduced => 'Clients introduced';

  @override
  String get perfProposals => 'Proposals sent';

  @override
  String get perfMutualInterests => 'Mutual interests';

  @override
  String get perfReferrals => 'Referrals';

  @override
  String get perfPackageConversion => 'Package conversion';

  @override
  String get perfScoreExplain =>
      'Your Quality Score is the share of your verified clients who bought a package.';

  @override
  String get navToday => 'Today\'s work';

  @override
  String get navMatches => 'Matches';

  @override
  String get navHelpMore => 'Help & more';

  @override
  String todayGreeting(String name) {
    return 'Assalam o Alaikum, $name';
  }

  @override
  String todayTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count tasks today',
      one: 'You have 1 task today',
    );
    return '$_temp0';
  }

  @override
  String get todayNoTasks => 'No tasks right now';

  @override
  String get todayAllDone => 'All done! Add a new client when you get one.';

  @override
  String get todayMyReport => 'My report';

  @override
  String get taskCall => 'Call now';

  @override
  String get taskCallSub => 'Call today and update their status';

  @override
  String get taskRegisterSub => 'Not registered yet';

  @override
  String get taskVerifySub => 'Waiting for the fee and verification';

  @override
  String get taskRequirements => 'Ask preferences';

  @override
  String get taskRequirementsSub =>
      'Call the client and ask what kind of match they want';

  @override
  String get taskPackageSub => 'Verified, offer a package and take the payment';

  @override
  String get taskShortlist => 'Find matches';

  @override
  String get taskShortlistSub => 'Choose matches for this client';

  @override
  String get taskSend => 'Send matches';

  @override
  String get taskSendSub => 'Matches chosen. Send them to the client';

  @override
  String get taskOpen => 'Open';

  @override
  String get taskOpenSub => 'Open the client\'s page';

  @override
  String get browseOpenInterests => 'People interested in your clients';

  @override
  String get moreContactRepresentative => 'Customer service (WhatsApp)';

  @override
  String get moreContactRepresentativeSub =>
      'For verification, payments or any help';

  @override
  String get coachHelpStrip =>
      'Stuck on any screen? Tap this strip. It tells you what to do there.';

  @override
  String get coachTaskButton =>
      'This is your work for today. Just press the big button on each card.';

  @override
  String get coachClientsColours =>
      'The colour on each client tells you what to do: green = start work, orange = wait for verification.';

  @override
  String get coachAddClient => 'Got a new client? Press here to add them.';

  @override
  String get coachRoad =>
      'This is the client\'s journey. Green ticks are done; the glowing circle is the step to do now.';

  @override
  String get coachBanner =>
      'This coloured box tells you what to do next. Press its button.';

  @override
  String get coachNext => 'Next';

  @override
  String get coachDone => 'Got it';

  @override
  String get moreReplayTours => 'Show the hand guide again';

  @override
  String get moreReplayToursDone =>
      'Done, the guide will show again on each screen.';

  @override
  String get roadTitle => 'Client\'s journey';

  @override
  String get roadAdded => 'Added';

  @override
  String get roadRegistered => 'Registered';

  @override
  String get roadVerified => 'Verified';

  @override
  String get roadPreferences => 'Preferences';

  @override
  String get roadPackage => 'Package';

  @override
  String get roadSent => 'Matches sent';

  @override
  String get createNameRequired => 'Please write the client\'s name';

  @override
  String get createWhereFrom => 'Where did this client come from?';

  @override
  String get createMoreDetails => 'More details (optional)';

  @override
  String get srcWhatsapp => 'WhatsApp';

  @override
  String get srcFacebook => 'Facebook';

  @override
  String get srcInstagram => 'Instagram';

  @override
  String get srcReferral => 'Referral';

  @override
  String get srcWebsite => 'Website';

  @override
  String get srcPhone => 'Phone call';

  @override
  String get srcWalkIn => 'Walk-in';

  @override
  String get srcManual => 'Other';

  @override
  String reqAgePreset(int min, int max) {
    return '$min–$max yrs';
  }

  @override
  String get reqAny => 'Any';

  @override
  String get browseProfileNumber => 'Search by Profile #';

  @override
  String get walkInStepDeenEducation => 'Deen & Education';

  @override
  String get walkInStepFamilyGuardian => 'Family & Guardian';

  @override
  String get walkInStepAboutPrefs => 'About & Partner Preferences';

  @override
  String get walkInGuardianRelationLabel =>
      'Guardian\'s relation to the client';

  @override
  String get walkInMaritalKhula => 'Khula';

  @override
  String get walkInEducationNA => 'N/A';

  @override
  String get walkInEducationOtherHint => 'Write the education';

  @override
  String walkInHeightFeetInches(String feet, String inches) {
    return '$feet ft $inches in';
  }

  @override
  String get walkInPrefMinAge => 'Preferred Min Age';

  @override
  String get walkInPrefMaxAge => 'Preferred Max Age';

  @override
  String get walkInPrefSect => 'Preferred Sect';

  @override
  String get walkInPrefMarital => 'Preferred Marital Status';

  @override
  String get walkInPickOneOrMoreOrAny => 'Pick one or more, or Any.';

  @override
  String get walkInNeedBasics =>
      'Gender, date of birth, marital status and city are required';

  @override
  String get walkInNeedEducationOther => 'Please write the education';

  @override
  String get walkInNeedGuardian =>
      'Please enter the guardian\'s name and choose their relation to the client';

  @override
  String get walkInNeedAgeRange =>
      'Please enter the preferred minimum and maximum age (18 to 100, max not below min)';

  @override
  String get walkInNeedPrefSect => 'Please choose a preferred sect, or Any';

  @override
  String get walkInNeedPrefMarital =>
      'Please choose a preferred marital status, or Any';

  @override
  String get walkInGenderFromAccount => 'Taken from the client\'s account.';

  @override
  String get inAppUpdateReady => 'A new version of the app is downloaded.';

  @override
  String get inAppUpdateInstall => 'Install';

  @override
  String get feeUploadButton => 'Upload fee receipt';

  @override
  String get feeScreenTitle => 'Verification fee receipt';

  @override
  String feeToCollect(String amount) {
    return 'Fee to collect: Rs $amount';
  }

  @override
  String get feeScreenExplain =>
      'Ask the client to pay, then upload the receipt they send you on WhatsApp. Admin checks it against the account and confirms it. Once confirmed, the profile is verified and the commission is yours.';

  @override
  String get feeMethodLabel => 'Paid by';

  @override
  String get feeMethodJazzcash => 'JazzCash';

  @override
  String get feeMethodBank => 'Bank transfer';

  @override
  String get feeMethodCash => 'Cash';

  @override
  String get feeMethodOther => 'Other';

  @override
  String get feeReferenceLabel => 'Transaction ID (TID), optional';

  @override
  String get feeReferenceHint =>
      'The receipt photo is enough. If you add the TID, copy it exactly.';

  @override
  String get feeReferenceRequired =>
      'Enter the transaction ID from the receipt.';

  @override
  String get feePickReceipt => 'Choose receipt picture';

  @override
  String get feeReceiptChosen => 'Receipt picture chosen';

  @override
  String get feeReceiptRequired => 'Please choose the receipt picture.';

  @override
  String get feeGalleryError =>
      'Could not open the photo gallery. Allow photo access for this app in your phone\'s Settings, then try again.';

  @override
  String get feeSubmit => 'Send to admin';

  @override
  String get feeSubmitted => 'Receipt sent to admin';

  @override
  String get feeSubmittedExplain =>
      'Admin will check it and confirm. You will see the client turn Verified.';

  @override
  String get feeDone => 'Done';

  @override
  String get feeWaitingAdmin => 'Receipt is with admin for confirmation.';

  @override
  String feeRejectedReason(String reason) {
    return 'Admin rejected the last receipt: $reason';
  }

  @override
  String get feeHonestyNote =>
      'Only upload a real receipt for money that was actually paid. Every receipt is checked against the account statement.';

  @override
  String get quickUpdateButton => 'Call done? Update';

  @override
  String get quickUpdateTitle => 'Update status & next call';

  @override
  String get quickUpdateStatus => 'New status';

  @override
  String get quickUpdateNextCall => 'Next call date';

  @override
  String get quickUpdateNoCallNeeded =>
      'No next call is needed for this status.';

  @override
  String get quickUpdateNote => 'What happened on the call? (optional)';

  @override
  String get quickUpdateSave => 'Save';

  @override
  String get quickUpdateSaved => 'Saved. Status and next call updated.';

  @override
  String followUpLate(int count) {
    return '$count days late';
  }

  @override
  String get followUpToday => 'Call today';

  @override
  String followUpOn(String date) {
    return 'Next call: $date';
  }

  @override
  String get followUpNone => 'No call date';

  @override
  String get leadStatusCardTitle => 'Lead status';

  @override
  String get clientsCallsDue => 'Calls due';

  @override
  String get dashMyLeads => 'My leads';

  @override
  String get dashTapToSee => 'Tap a card to see its clients below';

  @override
  String get dashSeeAll => 'See all';

  @override
  String get dashPanelEmpty => 'No clients here right now.';

  @override
  String get pickerDone => 'Done';

  @override
  String get applyAgeTapHint =>
      'Tap to choose your date of birth; the age is filled in for you';

  @override
  String get applyDobTitle => 'Date of birth';

  @override
  String get phoneFormatHint => 'e.g. 0300 1234567 or +44 7700 900123';

  @override
  String get phoneInvalidMessage =>
      'Please enter a correct mobile number (Pakistan: 03XX XXXXXXX; abroad: with the country code, e.g. +44)';

  @override
  String get cnicFormatHint => '13 digits, dashes are added for you';

  @override
  String get cnicInvalidMessage => 'CNIC must have 13 digits';

  @override
  String get callButton => 'Call';

  @override
  String get callOpenFailed => 'Could not open the phone dialer.';

  @override
  String get closeRequestPending => 'Close request waiting for the admin';

  @override
  String get closeRequestRejected =>
      'Admin did not approve the close: keep working on this lead.';

  @override
  String get closeRequestApproved => 'Admin approved the close.';

  @override
  String get closeRequestSent =>
      'Close request sent to the admin. The lead stays open until it is approved.';

  @override
  String get closeNeedsApproval =>
      'Closing needs the admin\'s approval. Write why (at least 10 letters); the admin may call the client to check.';

  @override
  String get closeReasonLabel => 'Why should this lead be closed?';

  @override
  String get closeReasonTooShort =>
      'Write the reason for closing (at least 10 letters).';

  @override
  String get followUpRules =>
      'Up to 3 follow-ups per lead, each at most 30 days ahead. After that the admin decides.';

  @override
  String get clientDetailsLocked =>
      'The client\'s name, phone, email, gender and source come from the office and cannot be changed. If something is wrong, ask the admin. An empty one you can fill.';

  @override
  String followUpCount(int count, int limit) {
    return 'Follow-ups: $count of $limit';
  }

  @override
  String get notesAppendOnly =>
      'Add your note after the existing text; what is already written stays.';

  @override
  String get interestsTabReceived => 'Received';

  @override
  String get interestsTabSent => 'Sent by my clients';

  @override
  String interestFor(String name) {
    return 'Proposal for $name';
  }

  @override
  String get interestFrom => 'Interest from';

  @override
  String interestSentBy(String name) {
    return '$name sent interest to';
  }

  @override
  String interestAgeCity(String age, String city) {
    return '$age yrs · $city';
  }

  @override
  String get interestViewProfile => 'View profile';

  @override
  String get interestOpenClient => 'Open client';

  @override
  String get interestVerifiedBadge => '✓ Verified';

  @override
  String get interestAskFamilyHint =>
      'Ask the client or family first, then accept or decline.';

  @override
  String interestAcceptConfirmTitle(String name) {
    return 'Accept for $name?';
  }

  @override
  String get interestAcceptConfirmBody =>
      'Did the client or family agree? Guardian contact details will open for both sides.';

  @override
  String interestDeclineConfirmTitle(String name) {
    return 'Decline for $name?';
  }

  @override
  String get interestDeclineConfirmBody =>
      'Did the client or family say no? The other side will be told.';

  @override
  String get interestStatusPending => 'Waiting for answer';

  @override
  String get interestStatusAccepted => 'Accepted';

  @override
  String get interestStatusDeclined => 'Declined';

  @override
  String get interestsSentEmpty =>
      'Your clients sent no interests in the last 60 days.';

  @override
  String get moreSetPhoto => 'Add your photo';

  @override
  String get moreChangePhoto => 'Change photo';

  @override
  String get morePhotoHint => 'Clients and the office see this picture.';

  @override
  String get morePhotoCamera => 'Take a photo';

  @override
  String get morePhotoGallery => 'Choose from gallery';

  @override
  String get morePhotoFailed =>
      'Could not upload the picture. Please try again.';

  @override
  String get reopenRequestsTitle => 'My reopen requests';

  @override
  String get reopenRequestsHint =>
      'Closed clients you asked to reopen, and the admin\'s answer (last 60 days).';

  @override
  String get reopenRequestsChip => 'Reopen requests';

  @override
  String get reopenStatePending => 'Waiting for the admin';

  @override
  String get reopenStateApproved => 'Approved';

  @override
  String get reopenStateRejected => 'Not approved';

  @override
  String get reopenStateCancelled => 'Closed';

  @override
  String reopenAdminNote(String note) {
    return 'Admin: $note';
  }

  @override
  String reopenAskedOn(String date) {
    return 'Asked $date';
  }

  @override
  String get reopenOpenClient => 'Open client';

  @override
  String get reopenRequestsEmpty => 'You have no reopen requests.';

  @override
  String get attendanceConsentTitle => 'How your work is recorded';

  @override
  String get attendanceConsentText =>
      'While you work, the app records your activity: Online / Break / Offline, calls and status changes. Office counselors share their location only when they press Online. Nothing is tracked in secret.';

  @override
  String get attendanceIUnderstand => 'I understand';

  @override
  String get attendanceNotNow => 'Not now';

  @override
  String get attendanceLocationNeeded =>
      'Turn on location so we can check you are at the office, then press Online again.';

  @override
  String get attendanceBreakWhy => 'Why are you taking a break?';

  @override
  String get attendanceYouAreOnline => 'You are Online';

  @override
  String get attendanceOnlineSub => 'Your work time is counting.';

  @override
  String get attendanceOnBreak => 'On a break';

  @override
  String get attendanceYouAreOffline => 'You are Offline';

  @override
  String get attendanceOfflineSub => 'Press Online when you start work.';

  @override
  String get attendanceOnline => 'Online';

  @override
  String get attendanceBreak => 'Break';

  @override
  String get attendanceOffline => 'Offline';

  @override
  String get todayLeadsGiven => 'Given today';

  @override
  String get todayLeadsTouched => 'Touched today';

  @override
  String get todayVerified => 'Verified today';

  @override
  String get todayFollowUpsLeft => 'Follow-ups left';

  @override
  String get clientsGivenToday => 'Given today';

  @override
  String get clientsChangedToday => 'Changed today';

  @override
  String get myWorkTitle => 'My work';

  @override
  String get myWorkToday => 'Today';

  @override
  String myWorkComparedWith(String dates) {
    return 'Compared with $dates';
  }

  @override
  String get myWorkVerifiedTarget => 'Verified against your target';

  @override
  String myWorkTargetPerDay(int n) {
    return 'Target: $n verified a day.';
  }

  @override
  String get myWorkWhatHappened => 'What happened in this period';

  @override
  String get myWorkRightNow => 'Your leads right now';

  @override
  String myWorkOverdue(int n) {
    return '$n calls are late (date passed)';
  }

  @override
  String myWorkBefore(int n) {
    return 'before: $n';
  }

  @override
  String clientsTotal(int n) {
    return '$n clients';
  }

  @override
  String get clientsMetricNote =>
      'Only clients still with you are listed; closed or moved ones are counted on the dashboard but not shown.';

  @override
  String get clientsClearFilter => 'Clear filter';

  @override
  String get verifyQueueTitle => 'Verify queue';

  @override
  String get verifyQueueSub =>
      'Check receipts and profiles; the admin verifies.';

  @override
  String get verifyQueueEmpty =>
      'Nothing waiting. Every client with a receipt is verified.';

  @override
  String get verifyHowItWorks => 'How it works';

  @override
  String get verifyStep1 =>
      'Open the receipt: is the amount right, is the transaction ID real, is it not used on another profile?';

  @override
  String get verifyStep2 =>
      'Check the profile: name, age, city and photo look real?';

  @override
  String get verifyStep3 =>
      'All good: press \"Checked\". Something wrong: press \"Problem\" and write what.';

  @override
  String get verifyStep4 =>
      'The admin then confirms the payment and verifies the profile.';

  @override
  String get verifyCheckedAllGood => 'Checked, all good';

  @override
  String get verifyChecked => 'Checked';

  @override
  String get verifyProblem => 'Problem';

  @override
  String get verifyNoteOptional => 'Note (optional)';

  @override
  String get verifyProblemHint =>
      'What is wrong? e.g. amount is less, receipt is old, photo is not real';

  @override
  String get verifyProblemTooShort =>
      'Please write what is wrong (at least 5 letters).';

  @override
  String get verifyYears => 'yrs';

  @override
  String get verifyEditProfile => 'Edit profile';

  @override
  String get verifyCounselor => 'Counselor';

  @override
  String get verifyRef => 'Ref';

  @override
  String get verifyPaymentConfirmed => 'Payment confirmed by admin';

  @override
  String get verifyPaymentNotConfirmed => 'Payment not confirmed yet';

  @override
  String get verifyDuplicateReceipt =>
      'This receipt or transaction ID is also on another profile.';

  @override
  String get verifySave => 'Save';

  @override
  String get verifySaved => 'Saved';

  @override
  String get closeReasonWrongNumber => 'Wrong number';

  @override
  String get closeReasonNotInterested => 'Not interested';

  @override
  String get closeReasonNoAnswer => 'Phone always off / no answer';

  @override
  String get closeReasonMarried => 'Already married / rishta done';

  @override
  String get factsNoProfile => 'No profile yet';

  @override
  String get factsProfileDeleted => 'Profile deleted';

  @override
  String get factsFeeDue => 'Fee due';

  @override
  String get factsFeeSent => 'Fee sent, admin checking';

  @override
  String get factsPackagePaymentSent => 'Package payment sent';

  @override
  String get factsMatched => 'Matched';

  @override
  String get factsProposalSent => 'Proposal sent';

  @override
  String factsShortlisted(int n) {
    return 'Shortlisted ($n)';
  }

  @override
  String get factsRequirementsSet => 'Requirements set';

  @override
  String factsGivenOn(String date) {
    return 'given $date';
  }

  @override
  String get factsMakeProfile => 'Make profile';

  @override
  String get factsCompleteProfile => 'Complete profile';

  @override
  String get newNikahProfile => 'New Nikah Profile';

  @override
  String get newNikahProfileSteps =>
      'Step 1: who the client is. Step 2: the profile wizard opens with these details filled in, and the profile is linked to this client.';

  @override
  String get newNikahProfileNext => 'Next: profile wizard →';

  @override
  String get paymentAccountsCopyAll => 'Copy all account details';

  @override
  String get paymentAccountsAllCopied =>
      'All account details copied. Paste them on WhatsApp.';

  @override
  String get okLabel => 'OK';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountWarningTitle => 'Your account will be deleted';

  @override
  String get deleteAccountWarningBody =>
      'You are logged out on every device and can no longer work as a Nikah Counselor with this account. Your data is kept safe for 30 days: log in again in that time to bring your account back. After 30 days it is deleted for good. Ask for any approved commission before you delete.';

  @override
  String get deleteAccountPasswordLabel => 'Your password';

  @override
  String get deleteAccountTypeDeleteLabel => 'Type DELETE to confirm';

  @override
  String get deleteAccountPasswordNeeded => 'Enter your password to confirm.';

  @override
  String get deleteAccountTypeDelete => 'Type DELETE to confirm.';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmMessage =>
      'You can still bring it back by logging in within 30 days.';

  @override
  String get deleteAccountButton => 'Delete my account';

  @override
  String get deleteAccountDoneTitle => 'Account deleted';

  @override
  String get dailyReportTitle => 'Today\'s report';

  @override
  String get dailyReportSub =>
      'Today\'s work is filled in by itself. Write one line about your day, then you go Offline.';

  @override
  String get dailyReportNoteLabel => 'One line about your day';

  @override
  String get dailyReportNoteHint =>
      'e.g. Called 12 clients, 2 will send the fee tomorrow';

  @override
  String get dailyReportNoteNeeded => 'Write one line about your day.';

  @override
  String get dailyReportSendAndGoOffline => 'Send report & go Offline';

  @override
  String get withdrawTitle => 'Withdraw commission';

  @override
  String withdrawAvailable(String amount) {
    return 'Ready to withdraw: $amount';
  }

  @override
  String withdrawMinimum(String amount) {
    return 'You can withdraw once it reaches $amount.';
  }

  @override
  String withdrawRemaining(String amount) {
    return '$amount more to reach the minimum.';
  }

  @override
  String withdrawButton(String amount) {
    return 'Withdraw $amount';
  }

  @override
  String withdrawWaiting(String amount) {
    return 'Your request for $amount is with the office. The money will be sent soon.';
  }

  @override
  String get withdrawHistory => 'Past withdrawals';

  @override
  String withdrawPaidRef(String ref) {
    return 'Paid · Ref: $ref';
  }

  @override
  String withdrawRejected(String reason) {
    return 'Not approved: $reason';
  }

  @override
  String get withdrawWhereToSend => 'Where should we send the money?';

  @override
  String get withdrawMethod => 'Method';

  @override
  String get withdrawBank => 'Bank transfer';

  @override
  String get withdrawAccountTitle => 'Account title (name)';

  @override
  String get withdrawAccountNumber => 'Account / mobile number';

  @override
  String get withdrawBankName => 'Bank name';

  @override
  String get withdrawDetailsNeeded =>
      'Please fill in the method, name and account number.';

  @override
  String get withdrawSend => 'Send request';

  @override
  String get withdrawSent => 'Request sent.';
}
