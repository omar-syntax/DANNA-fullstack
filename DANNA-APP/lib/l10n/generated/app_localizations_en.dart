// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'DANNA';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading...';

  @override
  String get noData => 'No data';

  @override
  String get search => 'Search';

  @override
  String get filter => 'Filter';

  @override
  String get all => 'All';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get submit => 'Submit';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get settings => 'Settings';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfService => 'Terms of service';

  @override
  String get about => 'About';

  @override
  String get close => 'Close';

  @override
  String get undo => 'Undo';

  @override
  String get confirm => 'Confirm';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get optional => 'Optional';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get fullName => 'Full name';

  @override
  String get phone => 'Phone number';

  @override
  String get address => 'Address';

  @override
  String get city => 'City';

  @override
  String get governorate => 'Governorate';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get notes => 'Notes';

  @override
  String get send => 'Send';

  @override
  String get today => 'Today';

  @override
  String get justNow => 'Just now';

  @override
  String get tryAgain => 'Try again';

  @override
  String get success => 'Success';

  @override
  String get unknownError => 'Something went wrong';

  @override
  String get offlineMessage =>
      'You appear to be offline. Check your connection and try again.';

  @override
  String get sessionExpired => 'Your session expired. Please sign in again.';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get onboardingTitle1 => 'Find the Right Nursery';

  @override
  String get onboardingBody1 =>
      'See nearby hospitals and nurseries on the map, with equipment, prices, and the latest availability update.';

  @override
  String get onboardingTitle2 => 'Trusted Doctors and Services';

  @override
  String get onboardingBody2 =>
      'Learn about doctors and specialties, and easily send a booking or contact request.';

  @override
  String get onboardingTitle3 => 'Community and Education';

  @override
  String get onboardingBody3 =>
      'Share your experience with other parents and read medical content reviewed by specialists.';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get getStarted => 'Get started';

  @override
  String get skip => 'Skip';

  @override
  String get onboardingDisclaimer =>
      'Availability is reported by hospitals and is not a confirmed reservation.';

  @override
  String get authWelcome => 'Welcome back';

  @override
  String get authSubtitle => 'Sign in to continue with Danna';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get noAccount => 'New to Danna?';

  @override
  String get passwordMin => 'Use at least 12 characters';

  @override
  String get agreePrivacy => 'I agree to the privacy policy and terms';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get resetSent => 'If an account exists, a reset link has been sent.';

  @override
  String get invalidCredentials => 'Invalid email or password';

  @override
  String get accountInactive => 'This account is not active.';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get passwordChanged => 'Password changed successfully';

  @override
  String get logoutConfirm => 'Sign out?';

  @override
  String get logoutConfirmBody =>
      'You will need to sign in again to manage bookings.';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navExplore => 'Explore';

  @override
  String get navNearby => 'Nearby';

  @override
  String get navSaved => 'Saved';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profile';

  @override
  String get navCommunity => 'Community';

  @override
  String get navStore => 'Store';

  @override
  String get navMap => 'Map';

  @override
  String get brandTagline => 'Connecting Care. Protecting Beginnings.';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeSubtitle => 'Find the right neonatal care for your baby';

  @override
  String get homeSearchHint => 'Search a hospital or nursery';

  @override
  String get homeAvailableOnly => 'Available now';

  @override
  String get homeViewAll => 'View all';

  @override
  String get homeFeatured => 'Hospitals';

  @override
  String get homeNoHospitals => 'No hospitals to show yet';

  @override
  String homeHospitalsCount(int count) {
    return '$count hospitals';
  }

  @override
  String homeBedsCount(int count) {
    return '$count beds available';
  }

  @override
  String get homeQuickSearch => 'Explore hospitals';

  @override
  String get homeBrowseMap => 'Map preview';

  @override
  String get homeWelcomeTo => 'Welcome to';

  @override
  String get homeHeroSubtitle =>
      'Compassionate neonatal care, closer than you think.';

  @override
  String homePhotoCredit(String author) {
    return 'Photo: $author · Unsplash';
  }

  @override
  String get homePhotoAlt => 'A real neonatal care photo';

  @override
  String get homeAllHospitals => 'Nearby hospitals';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeFindNearMe => 'Set my location';

  @override
  String get homeNoHospitalsBody => 'Pull to refresh or check your connection.';

  @override
  String get homeQuickAccess => 'Quick access';

  @override
  String get homeHospitalsNurseries => 'Hospitals';

  @override
  String get homeDoctors => 'Doctors';

  @override
  String get homeFeaturedDoctors => 'Featured doctors';

  @override
  String get homeStore => 'Store';

  @override
  String get homeCommunity => 'Community';

  @override
  String get articlesTitle => 'Articles';

  @override
  String get articlesSubtitle =>
      'Read practical neonatal guidance from DANNA doctors and hospitals.';

  @override
  String get articlesReadOnWebsite => 'Read on website';

  @override
  String get articlesPublished => 'Published';

  @override
  String get articlesLoading => 'Loading articles...';

  @override
  String get articlesError =>
      'Articles could not be loaded. Check your connection and try again.';

  @override
  String get articlesEmptyTitle => 'No published articles yet';

  @override
  String get articlesEmptyBody =>
      'New guidance from DANNA doctors and hospitals will appear here.';

  @override
  String get articlesOpenError => 'The article website could not be opened.';

  @override
  String get homeArticles => 'Articles';

  @override
  String get homeArticlesBadge => 'Guidance';

  @override
  String get homeCardArticlesBody =>
      'Read practical guidance from DANNA doctors and hospitals.';

  @override
  String get homeGoodMorning => 'Good morning';

  @override
  String get homeLocationHelp => 'To show hospitals closest to you';

  @override
  String get homeLocationPrompt => 'Set your location';

  @override
  String get homeLocationSelected => 'Location selected';

  @override
  String get homeLocationSelectedBody =>
      'Your location is used only to calculate distance.';

  @override
  String get homeLocationMap => 'Map';

  @override
  String get homeHeroTitle => 'Find the Right Nursery for Your Baby';

  @override
  String get homeReportedData =>
      'Reported information and latest visible update';

  @override
  String get homeBrandKicker => 'Newborn care';

  @override
  String get homeHeroSearchHint => 'Search hospitals';

  @override
  String get homeExploreCare => 'Explore care';

  @override
  String get homeReportedShort => 'Reported by hospitals';

  @override
  String get homeHospitalBadge => 'NICU directory';

  @override
  String get homeStoreBadge => 'Newborn essentials';

  @override
  String get homeTrustNote =>
      'Availability is reported by hospitals and can change. A booking request is not a confirmed booking.';

  @override
  String get homeDailyTip => 'Daily tip';

  @override
  String get homeDailyTipBody =>
      'Early breastfeeding supports a newborn\'s immune system. Always consult your doctor.';

  @override
  String get homePhotoDisclaimer => 'Illustrative design data only';

  @override
  String get homeNearbyLockedTitle =>
      'Nearby hospitals appear after you set your location';

  @override
  String get homeNearbyLockedBody =>
      'Set your location so we can sort hospitals by distance.';

  @override
  String get homeCommunityPreviewBody =>
      'Share your experience and read stories from other parents.';

  @override
  String get homeCommunityPreviewAction => 'Open community';

  @override
  String get homeDoctorPreviewNote =>
      'Design preview. Hospital-managed profiles will replace these names.';

  @override
  String get homeDisclaimer =>
      'Availability is reported by hospitals. A booking request is not a confirmed booking and does not guarantee medical acceptance.';

  @override
  String get searchTitle => 'Search hospitals';

  @override
  String get searchHint => 'Hospital name or city';

  @override
  String get searchFilters => 'Filters';

  @override
  String get searchResults => 'Results';

  @override
  String get searchNoResults => 'No hospitals found';

  @override
  String get searchNoResultsBody =>
      'Try a different search or clear your filters.';

  @override
  String get searchClearFilters => 'Clear filters';

  @override
  String get searchSort => 'Sort by';

  @override
  String get searchSortName => 'Name';

  @override
  String get searchSortAvailability => 'Availability';

  @override
  String get searchAvailableOnly => 'Only with available beds';

  @override
  String get searchCity => 'City';

  @override
  String get searchGovernorate => 'Governorate';

  @override
  String searchResultCount(int count) {
    return '$count results';
  }

  @override
  String get searchLoadingMore => 'Loading more...';

  @override
  String get searchAllLoaded => 'You have seen all results';

  @override
  String get searchLoadMore => 'Load more';

  @override
  String get searchSelectCity => 'All cities';

  @override
  String get searchSelectGovernorate => 'All governorates';

  @override
  String get exploreTitle => 'Explore hospitals';

  @override
  String get exploreSubtitle => 'Search by name, city or availability';

  @override
  String get exploreNearest => 'Nearest';

  @override
  String get exploreDistanceNeedsLocation =>
      'Turn on location to sort hospitals by distance.';

  @override
  String get exploreMapMode => 'Map';

  @override
  String get exploreListMode => 'List';

  @override
  String get exploreOpenMap => 'Open full map';

  @override
  String get exploreMapHint => 'Tap a pin to open the hospital details';

  @override
  String get hospitalDetails => 'Hospital details';

  @override
  String get hospitalOverview => 'Overview';

  @override
  String get hospitalContact => 'Contact';

  @override
  String get hospitalWorkingHours => 'Working hours';

  @override
  String get hospitalServices => 'Services';

  @override
  String get hospitalUnits => 'Incubator units';

  @override
  String hospitalAvailableBeds(int count) {
    return '$count available';
  }

  @override
  String hospitalTotalBeds(int count) {
    return '$count total';
  }

  @override
  String get hospitalPrice => 'Price per day';

  @override
  String get hospitalPriceUnavailable => 'Price on request';

  @override
  String get hospitalNoUnits => 'Capacity details are not available';

  @override
  String get hospitalOpenMap => 'Open in maps';

  @override
  String get hospitalCall => 'Call';

  @override
  String get hospitalWebsite => 'Website';

  @override
  String get hospitalAvailabilityNote =>
      'Reported by the hospital; confirm after your request is reviewed.';

  @override
  String get hospitalBookingRequest => 'Booking request';

  @override
  String get hospitalReportedWarning =>
      'Availability is reported information and is not a guarantee of a place or medical acceptance. Sending a request does not confirm a booking.';

  @override
  String hospitalUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get hospitalGallery => 'Photos';

  @override
  String get hospitalNoDescription => 'No description provided.';

  @override
  String hospitalCityGovernorate(String city, String governorate) {
    return '$city, $governorate';
  }

  @override
  String get hospitalEquipment => 'Equipment';

  @override
  String get hospitalDoctors => 'Doctors';

  @override
  String get hospitalReviews => 'Reviews';

  @override
  String get hospitalNoEquipment => 'No equipment listed';

  @override
  String get hospitalNoEquipmentBody =>
      'This hospital has not published its equipment list yet.';

  @override
  String get hospitalNoDoctors => 'No doctors listed';

  @override
  String get hospitalNoDoctorsBody =>
      'Doctor profiles for this hospital are not available yet.';

  @override
  String get hospitalNoReviews => 'No reviews yet';

  @override
  String get hospitalNoReviewsBody =>
      'Reviews will appear here once families share their experience.';

  @override
  String get hospitalNoRating => 'Not rated yet';

  @override
  String hospitalReviewsCount(int count) {
    return '$count reviews';
  }

  @override
  String hospitalDistanceAway(String distance) {
    return '$distance away';
  }

  @override
  String get hospitalNursery => 'Nursery availability';

  @override
  String get hospitalNurseryAvailable => 'Beds available';

  @override
  String get hospitalTotalBedsLabel => 'Total beds';

  @override
  String get hospitalNurseryUnavailable => 'No beds reported available';

  @override
  String get hospitalSave => 'Save hospital';

  @override
  String get hospitalSaved => 'Saved';

  @override
  String get hospitalRemoved => 'Removed from saved hospitals';

  @override
  String get hospitalDirections => 'Directions';

  @override
  String get hospitalViewOnMap => 'View on map';

  @override
  String get hospitalLocation => 'Location';

  @override
  String get hospitalLocationUnavailable =>
      'Location details are not available for this hospital.';

  @override
  String get nearbyTitle => 'Nearby hospitals';

  @override
  String nearbyResultsCount(int count) {
    return '$count hospitals';
  }

  @override
  String get nearbyEmpty => 'No hospitals to show';

  @override
  String get nearbyEmptyBody =>
      'Hospitals will appear here once their locations are available.';

  @override
  String get nearbyNoCoordinates =>
      'Hospital coordinates have not been published yet, so they cannot be placed on the map.';

  @override
  String get nearbyLocationNeededTitle => 'We need your location';

  @override
  String get nearbyLocationNeededBody =>
      'Allow location access to see the nearest hospitals and place you on the map.';

  @override
  String get yourLocation => 'Your location';

  @override
  String get selectedLocation => 'Selected location';

  @override
  String get locationNotShared => 'Location not shared';

  @override
  String get locating => 'Finding your location...';

  @override
  String get change => 'Change';

  @override
  String get changeLocation => 'Change location';

  @override
  String get changeLocationBody =>
      'Search for a city or area to explore hospitals near it.';

  @override
  String get locationSearchLabel => 'Location';

  @override
  String get locationSearchHint => 'City, area or address';

  @override
  String get locationSearchAction => 'Search location';

  @override
  String get useCurrentLocation => 'Use current location';

  @override
  String get refreshLocation => 'Refresh location';

  @override
  String get refresh => 'Refresh';

  @override
  String get openSettings => 'Open settings';

  @override
  String get getDirections => 'Directions';

  @override
  String get viewDetails => 'View details';

  @override
  String get directionsUnavailable =>
      'Directions are unavailable for this hospital.';

  @override
  String get locationServicesDisabled =>
      'Location services are turned off. Enable them to find nearby hospitals.';

  @override
  String get locationPermissionDenied => 'Location permission was denied.';

  @override
  String get locationPermissionPermanentlyDenied =>
      'Location permission is blocked. Enable it in settings.';

  @override
  String get locationTimeout =>
      'We could not get your location in time. Try again.';

  @override
  String get locationUnavailable => 'We could not determine your location.';

  @override
  String get availabilityAvailable => 'Available';

  @override
  String get availabilityLimited => 'Limited';

  @override
  String get availabilityUnknown => 'Not reported';

  @override
  String get availabilityReportedSuffix => '(reported)';

  @override
  String get savedTitle => 'Saved hospitals';

  @override
  String get savedSubtitle => 'Your shortlist for when you need it';

  @override
  String get savedEmptyTitle => 'No saved hospitals yet';

  @override
  String get savedEmptyBody =>
      'Open a hospital and tap the heart to keep it here for later.';

  @override
  String get savedExplore => 'Explore hospitals';

  @override
  String savedCount(int count) {
    return '$count saved';
  }

  @override
  String get savedRemove => 'Remove from saved';

  @override
  String get bookingNew => 'New request';

  @override
  String get bookingMyBookings => 'My bookings';

  @override
  String get bookingNoBookings => 'No bookings yet';

  @override
  String get bookingNoBookingsBody =>
      'When you request a bed, it will appear here.';

  @override
  String get bookingReference => 'Reference';

  @override
  String get bookingStatus => 'Status';

  @override
  String get bookingHospital => 'Hospital';

  @override
  String get bookingUnit => 'Unit';

  @override
  String get bookingQuantity => 'Number of incubators';

  @override
  String get bookingStartDate => 'Requested start date';

  @override
  String get bookingEndDate => 'Requested end date';

  @override
  String get bookingGuardianName => 'Guardian full name';

  @override
  String get bookingGuardianPhone => 'Guardian phone';

  @override
  String get bookingRelationship => 'Relationship to baby';

  @override
  String get bookingMedicalInfo => 'Medical information';

  @override
  String get bookingSectionRequest => 'Request details';

  @override
  String get bookingSectionGuardian => 'Guardian details';

  @override
  String get bookingCareDetails => 'Required care details';

  @override
  String get bookingCurrentLocation => 'Current location';

  @override
  String get bookingEstimatedPrice => 'Estimated price';

  @override
  String get bookingSubmit => 'Submit request';

  @override
  String get bookingConfirmTitle => 'Review your request';

  @override
  String get bookingCancel => 'Cancel booking';

  @override
  String get bookingCancelConfirm => 'Cancel this booking?';

  @override
  String get bookingCancelConfirmBody => 'This action cannot be undone.';

  @override
  String get bookingTimeline => 'Status history';

  @override
  String get bookingReason => 'Reason';

  @override
  String get bookingNewborn => 'Baby';

  @override
  String get bookingSelectNewborn => 'Select a baby';

  @override
  String get bookingAddNewborn => 'Add a baby';

  @override
  String get bookingNoNewborns => 'Add a baby profile first';

  @override
  String get bookingNoCapacity => 'No capacity available';

  @override
  String get bookingCapacityError =>
      'The requested capacity is no longer available.';

  @override
  String get bookingCreated => 'Request submitted';

  @override
  String get bookingDetail => 'Booking details';

  @override
  String get bookingDocuments => 'Documents';

  @override
  String get bookingUploadDocument => 'Upload document';

  @override
  String get bookingDocumentType => 'Document type';

  @override
  String get bookingDownload => 'Download';

  @override
  String get bookingNoDocuments => 'No documents uploaded';

  @override
  String get bookingUploadHint => 'PDF, JPG or PNG up to 10 MB';

  @override
  String get bookingSelectHospital => 'Select hospital';

  @override
  String get bookingSelectUnit => 'Select unit';

  @override
  String get bookingCancelled => 'Booking cancelled';

  @override
  String get bookingValidUntil =>
      'Availability is confirmed by the hospital after review.';

  @override
  String get statusPendingReview => 'Pending review';

  @override
  String get statusAdditionalInfo => 'More information needed';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get newbornTitle => 'Babies';

  @override
  String get newbornAdd => 'Add baby';

  @override
  String get newbornEdit => 'Edit baby';

  @override
  String get newbornDelete => 'Delete';

  @override
  String get newbornDeleteConfirm => 'Delete this profile?';

  @override
  String get newbornDeleteConfirmBody =>
      'Profiles with bookings cannot be deleted.';

  @override
  String get newbornNoNewborns => 'No baby profiles yet';

  @override
  String get newbornNoNewbornsBody =>
      'Add a profile before requesting a booking.';

  @override
  String get newbornFullName => 'Baby\'s name';

  @override
  String get newbornGender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get medicalNotes => 'Medical notes';

  @override
  String get requiredCareDetails => 'Required care';

  @override
  String get currentLocation => 'Current location';

  @override
  String get newbornCreated => 'Profile added';

  @override
  String get newbornUpdated => 'Profile updated';

  @override
  String get newbornDeleted => 'Profile deleted';

  @override
  String get newbornCannotDelete =>
      'This profile has bookings and cannot be deleted.';

  @override
  String get newbornAge => 'Age';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileAccount => 'Account';

  @override
  String get profilePersonal => 'Personal details';

  @override
  String get profilePatient => 'Patient details';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get profileLanguage => 'App language';

  @override
  String get profileEmergencyName => 'Emergency contact';

  @override
  String get profileEmergencyPhone => 'Emergency phone';

  @override
  String get profileAbout => 'About Danna';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String profileVersion(String version) {
    return 'Version $version';
  }

  @override
  String get profileGuestTitle => 'Your care, in one place';

  @override
  String get profileGuestBody =>
      'Sign in to manage bookings, messages and your baby\'s profiles.';

  @override
  String get profileQuickActions => 'Your care';

  @override
  String get profilePreferences => 'Preferences';

  @override
  String get profileLegal => 'Legal';

  @override
  String get profileAboutBody =>
      'DANNA helps families find neonatal care and connect with hospitals.';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileBabies => 'Baby profiles';

  @override
  String get profileBookings => 'Bookings';

  @override
  String get profileMessages => 'Messages';

  @override
  String get profileEditDetails => 'Personal details';

  @override
  String get profileEditPatient => 'Patient details';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesNoThreads => 'No conversations yet';

  @override
  String get messagesNoThreadsBody =>
      'Start a conversation from one of your bookings.';

  @override
  String get messagesNewThread => 'New conversation';

  @override
  String get messagesSelectBooking => 'Select a booking';

  @override
  String get messagesSubject => 'Subject';

  @override
  String get messagesBody => 'Write a message';

  @override
  String messagesUnread(int count) {
    return '$count unread';
  }

  @override
  String get messagesMarkRead => 'Mark as read';

  @override
  String get messagesEmptyThread => 'No messages in this conversation yet.';

  @override
  String get messagesReplyFromHospital =>
      'Replies from the hospital appear here.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'You\'re all caught up';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String notificationBookingStatus(String reference, String status) {
    return 'Booking $reference is now $status';
  }

  @override
  String notificationNewMessage(String name) {
    return 'New message from $name';
  }

  @override
  String notificationUnread(int count) {
    return '$count new';
  }

  @override
  String get privacyTitle => 'Privacy policy';

  @override
  String get termsTitle => 'Terms of service';

  @override
  String get privacyBody =>
      'We use your data only to manage your care requests. Availability information is provided by hospitals.';

  @override
  String get termsBody =>
      'Requests are not confirmed reservations. Final availability and pricing are confirmed by the hospital.';

  @override
  String get legalAccept =>
      'I have read and agree to the privacy policy and terms of service.';

  @override
  String get legalPrivacySubtitle => 'How DANNA handles your information';

  @override
  String get legalTermsSubtitle => 'The rules that apply when you use DANNA';

  @override
  String get legalUpdated => 'Draft for review · December 2026';

  @override
  String get legalPrivacyLead =>
      'DANNA helps families find newborn care, send booking requests, connect with other parents, and browse a demo store. This policy explains what the app actually handles and the choices available to you.';

  @override
  String get legalTermsLead =>
      'These terms explain how DANNA works, what to expect from hospital information and booking requests, and the rules for the community and store previews.';

  @override
  String get legalPendingTitle => 'Before publication';

  @override
  String get legalPendingBody =>
      'These items are not configured in this build and must be confirmed before publishing:\n• Official support contact and legal entity name.\n• Server-side password hashing, data-retention periods, and backup policy.\n• Account deletion and data-export process.\n• Any security certifications or audit reports.';

  @override
  String get privacyIntroTitle => 'Introduction';

  @override
  String get privacyIntroBody =>
      'DANNA is a discovery and request app for newborn care. You can browse hospitals and doctors, send a booking request to a hospital, use an in-app message thread, read and write community posts in a preview space, and explore a demo store.\n\nThis policy describes the information the mobile app handles to provide those features. It applies to the DANNA mobile app and not to hospitals, clinics, or other websites that have their own policies.';

  @override
  String get privacyCollectTitle => 'Information we collect';

  @override
  String get privacyCollectBody =>
      'DANNA handles the following categories of information:\n\n• Account details: name, email address, phone number, preferred language, and the fact that you accepted the privacy policy and terms when you registered.\n• Patient profile: address, city, governorate, and an emergency contact name and phone number that you choose to add.\n• Newborn details: name, date of birth, gender, medical notes, required care details, and current location that you enter for a newborn.\n• Booking details: the selected hospital, requested dates, number of places, guardian name and phone, relationship, medical information, required care, and current location. Documents you choose to upload are also handled.\n• Messages: the subject and content of threads you create with a hospital.\n• Device preferences: language, onboarding completion, and the last time you viewed booking or message updates. These are stored on your device.\n• Location: approximate or precise coordinates, only when you choose to use location features.';

  @override
  String get privacyUseTitle => 'How we use information';

  @override
  String get privacyUseBody =>
      'We use information to:\n\n• create and secure your account and keep you signed in;\n• show hospitals, doctors, and availability information;\n• sort hospitals by distance when you allow location access;\n• send your booking request and documents to the hospital you selected;\n• support in-app messaging about a booking;\n• remember your language and onboarding choices;\n• show booking and message updates in the app; and\n• protect the service, prevent abuse, and troubleshoot errors.\n\nDANNA does not use your information for advertising, and this build does not include third-party advertising or analytics SDKs.';

  @override
  String get privacyLocationTitle => 'Location information';

  @override
  String get privacyLocationBody =>
      'Location access is optional. If you allow it, the app reads your device\'s current position and may ask the platform geocoder for a readable place name. Coordinates are used to calculate distance to hospitals and to centre the nearby map. You can also search for a place by name or pick a point on the map instead.\n\nDANNA does not track your location in the background and does not keep a location history. The selected location is held in memory while the app is running. Map tiles are loaded from OpenStreetMap, which receives the technical request needed to display the map.';

  @override
  String get privacyAccountTitle => 'Account information';

  @override
  String get privacyAccountBody =>
      'Registration requires your name, email address, phone number, password, and preferred language. Your password is sent to the DANNA backend and is not stored by the mobile app; the app stores only an authentication token in the device\'s secure storage. The token is used to keep you signed in and is removed when you sign out or when the server rejects the session.\n\nYou can review your account details in Profile and update your patient profile and newborn records where the app offers editing.';

  @override
  String get privacyBookingTitle => 'Hospital and booking information';

  @override
  String get privacyBookingBody =>
      'Availability shown in DANNA is reported by hospitals and may change. A booking request is not a confirmed reservation. When you submit a request, the selected hospital receives the details you entered and any documents you upload so it can review the request. The hospital decides whether to accept, decline, or otherwise respond. You should not rely on a request until the app shows a confirmed status.\n\nUploaded documents are sent to the backend and are available to the hospital handling the request. The app can request a time-limited download link for a document.';

  @override
  String get privacySecurityTitle => 'Data protection and security';

  @override
  String get privacySecurityBody =>
      'DANNA sends API traffic over HTTPS and keeps the session token in the platform\'s secure storage. Access to account data requires an authenticated session, and the app signs you out if the server rejects the token.\n\nThis build does not claim independent security certifications. Server-side encryption at rest, audit logging, retention periods, and backup handling are determined by the backend operator and must be confirmed before publication.';

  @override
  String get privacySharingTitle => 'Information sharing';

  @override
  String get privacySharingBody =>
      'DANNA shares information only as needed for the features above:\n\n• with the hospital you select, including your booking details, guardian contact information, and uploaded documents;\n• with the hosting and infrastructure provider that runs the DANNA backend and API;\n• with OpenStreetMap when map tiles are loaded; and\n• with the platform geocoder when you request a place name.\n\nDANNA does not sell your information, and this build contains no advertising networks or third-party analytics SDKs. Information may be disclosed if required by law or to protect the safety and rights of users.';

  @override
  String get privacyRightsTitle => 'Your rights';

  @override
  String get privacyRightsBody =>
      'Depending on the law that applies to you, you may have the right to access, correct, or delete your information, object to certain processing, or request a copy of your data.\n\nIn the app, you can review your account details and update your patient profile and newborn records where editing is offered. Account deletion and data export are not available in this build. Until those flows are implemented, requests must be handled by the DANNA support team once an official contact is configured.';

  @override
  String get privacyContactTitle => 'Contact us';

  @override
  String get privacyContactBody =>
      'For privacy questions, account requests, or data concerns, contact the DANNA support team using the official address that will be published with this policy.\n\nThe official privacy contact is not configured in this build. Add the support email and legal entity name before publishing.';

  @override
  String get termsIntroTitle => 'Introduction and acceptance';

  @override
  String get termsIntroBody =>
      'These terms govern your use of the DANNA mobile app. By creating an account or using the app, you agree to these terms and to the privacy policy. If you do not agree, do not use the app.\n\nDANNA is a discovery and request tool for newborn-care services. It is not a hospital, clinic, medical provider, or emergency service.';

  @override
  String get termsAccountTitle => 'Account responsibilities';

  @override
  String get termsAccountBody =>
      'You are responsible for the accuracy of the information you provide and for keeping your login credentials secure. Do not share your account or use another person\'s account. You must be legally able to accept these terms; if you are using DANNA for a child, you confirm that you are their parent or legal guardian.\n\nTell the DANNA team promptly if you believe your account has been accessed without permission. A support contact is not configured in this build; see the contact section.';

  @override
  String get termsDiscoveryTitle => 'Using hospital discovery';

  @override
  String get termsDiscoveryBody =>
      'DANNA lets you browse hospitals and doctors, view reported availability, search by name or area, and use a map. Listings and distance results depend on the information returned by the backend and on the location you choose. You are responsible for confirming that a hospital or doctor is suitable for your needs.';

  @override
  String get termsAvailabilityTitle => 'Availability information';

  @override
  String get termsAvailabilityBody =>
      'Availability, incubator counts, and nursery information are reported by hospitals and can change at any time. DANNA does not guarantee that a place is available, that a hospital will accept a request, or that the information is complete or current. Always confirm directly with the hospital before travelling or making decisions about care.\n\nDANNA is not an emergency service. If you or your baby need urgent help, contact your local emergency number or the nearest hospital immediately.';

  @override
  String get termsBookingTitle => 'Booking requests and confirmation';

  @override
  String get termsBookingBody =>
      'Submitting a booking request does not reserve a place and does not create a confirmed booking. The hospital must review the request and respond. A request may be declined, may be limited by reported capacity, or may require additional information or documents.\n\nA booking is confirmed only when the app or the hospital tells you it is confirmed. You are responsible for the accuracy of the dates, contact details, medical information, and documents you submit.';

  @override
  String get termsCommunityTitle => 'Community guidelines';

  @override
  String get termsCommunityBody =>
      'The community area in this build is a preview. Posts and comments are held in memory, are not sent to the backend, and reset when the session ends. Do not rely on the community for medical advice.\n\nWhen you use community features, be respectful, do not post another person\'s private information, do not impersonate anyone, and do not post harmful, misleading, or unlawful content. Content that violates these rules may be removed once moderation tools are available.';

  @override
  String get termsStoreTitle => 'Store and demo transactions';

  @override
  String get termsStoreBody =>
      'The Store in this build is a demonstration. Products, prices, carts, checkout, and orders are sample data handled in memory. No payment is taken, no order is sent to a seller, and no delivery is arranged.\n\nDo not enter real payment card details or rely on the Store for a real purchase. Any future real store will be covered by separate terms and payment information.';

  @override
  String get termsMedicalTitle => 'Medical disclaimer';

  @override
  String get termsMedicalBody =>
      'DANNA does not provide medical advice, diagnosis, or treatment. Information in the app, including hospital listings, doctor profiles, availability notes, and community posts, is for general information only and is not a substitute for advice from a qualified healthcare professional.\n\nAlways seek the guidance of a doctor or other qualified provider for questions about your or your baby\'s health. Never delay care because of something you read in the app.';

  @override
  String get termsLiabilityTitle => 'Limitation of responsibility';

  @override
  String get termsLiabilityBody =>
      'DANNA is provided on an \'as is\' basis to the extent permitted by law. We do not promise that the app will always be available or error-free, or that reported availability will be accurate. Hospitals, doctors, and other providers are independent; DANNA is not responsible for their services or decisions.\n\nTo the extent permitted by law, DANNA is not liable for indirect or consequential loss arising from reliance on reported availability, a booking request, community content, or demo store information. Nothing in these terms excludes liability that cannot be excluded by law.';

  @override
  String get termsChangesTitle => 'Changes to these terms';

  @override
  String get termsChangesBody =>
      'We may update these terms as the app changes. The current version will be shown on this page, and the effective date will be updated. If you continue to use DANNA after a change, you accept the updated terms. If you do not agree, you should stop using the app.';

  @override
  String get termsContactTitle => 'Contact us';

  @override
  String get termsContactBody =>
      'Questions about these terms can be sent to the DANNA team once an official support contact is published.\n\nThe contact address and legal entity name are not configured in this build and must be added before release.';

  @override
  String get mapTitle => 'Map';

  @override
  String get mapUiOnly =>
      'This map is a preview. Use Home or Search to find and book care.';

  @override
  String get mapUnavailable => 'Map is unavailable right now.';

  @override
  String get mapRefresh => 'Refresh map';

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String get doctorsTitle => 'Doctors';

  @override
  String doctorsCount(int count) {
    return '$count doctors';
  }

  @override
  String get doctorSearchHint => 'Search by doctor or hospital';

  @override
  String get doctorSpecialtyAll => 'All';

  @override
  String get doctorSpecialtyNeonatology => 'Neonatology';

  @override
  String get doctorSpecialtyPediatrics => 'Pediatrics';

  @override
  String get doctorSpecialtyPreterm => 'Preterm care';

  @override
  String get doctorVerified => 'Verified';

  @override
  String doctorExperienceYears(int count) {
    return '$count years experience';
  }

  @override
  String get doctorAvailableToday => 'Available today';

  @override
  String get doctorAvailableTomorrow => 'Available tomorrow';

  @override
  String get doctorUnavailable => 'Unavailable';

  @override
  String get doctorNoResults => 'No doctors found';

  @override
  String get doctorNoResultsBody =>
      'Try a different name, hospital or specialty.';

  @override
  String get doctorClearFilters => 'Clear filters';

  @override
  String get doctorDemoNote =>
      'Sample data. Verified hospitals provide doctors’ details and photos.';

  @override
  String get doctorDetails => 'Doctor details';

  @override
  String get doctorAbout => 'About';

  @override
  String get doctorQualifications => 'Qualifications';

  @override
  String get doctorWorkplace => 'Workplace';

  @override
  String get doctorContact => 'Contact';

  @override
  String get doctorFindHospital => 'Find a hospital';

  @override
  String get doctorBookingNote =>
      'Doctor appointments are arranged through the hospital. Search hospitals to send a request.';

  @override
  String get doctorCall => 'Call';

  @override
  String get doctorEmail => 'Email';

  @override
  String get doctorContactSheetTitle => 'Contact doctor';

  @override
  String get doctorNotFound => 'Doctor not found';

  @override
  String get doctorNotFoundBody =>
      'This doctor profile is no longer available.';

  @override
  String get doctorDemoContactNote =>
      'Demo contact details for this design preview.';

  @override
  String get storeTitle => 'Baby Store';

  @override
  String get storeDemoSubtitle => 'Demo catalog — not a live shop yet.';

  @override
  String get storeSearchHint => 'Search products';

  @override
  String get storeCategoryAll => 'All';

  @override
  String get storeCategoryClothing => 'Baby Clothing';

  @override
  String get storeCategoryFeeding => 'Feeding';

  @override
  String get storeCategoryCare => 'Baby Care';

  @override
  String get storeCategoryHygiene => 'Hygiene';

  @override
  String get storeCategorySleeping => 'Sleeping';

  @override
  String get storeCategoryToys => 'Toys';

  @override
  String get storeCategoryEssentials => 'Newborn Essentials';

  @override
  String get storeProductDetails => 'Product details';

  @override
  String get storeAddToCart => 'Add to cart';

  @override
  String get storeAddedToCart => 'Added to cart';

  @override
  String get storeCart => 'Cart';

  @override
  String get storeCartEmpty => 'Your cart is empty';

  @override
  String get storeCartEmptyBody => 'Add a few essentials to get started.';

  @override
  String get storeBrowseStore => 'Browse store';

  @override
  String get storeSubtotal => 'Subtotal';

  @override
  String get storeCheckout => 'Checkout';

  @override
  String get storeClearCart => 'Clear cart';

  @override
  String get storeQuantity => 'Quantity';

  @override
  String get storeIncreaseQuantity => 'Increase quantity';

  @override
  String get storeDecreaseQuantity => 'Decrease quantity';

  @override
  String get storeRemove => 'Remove';

  @override
  String get storeCurrency => 'EGP';

  @override
  String get storeDemoNote =>
      'Demo catalog. Products, prices and orders are for design preview only.';

  @override
  String get storeCheckoutTitle => 'Checkout';

  @override
  String get storeCustomerName => 'Full name';

  @override
  String get storePhone => 'Phone';

  @override
  String get storeAddress => 'Delivery address';

  @override
  String get storeNotes => 'Order notes';

  @override
  String get storeOrderSummary => 'Order summary';

  @override
  String storeItemsCount(int count) {
    return '$count items';
  }

  @override
  String get storePaymentNote => 'Demo checkout. No payment is collected.';

  @override
  String get storePlaceOrder => 'Place demo order';

  @override
  String get storeOrderPlaced => 'Demo order placed';

  @override
  String get storeOrdersTitle => 'Orders';

  @override
  String get storeOrdersEmpty => 'No orders yet';

  @override
  String get storeOrdersEmptyBody => 'Your demo orders will appear here.';

  @override
  String storeOrderReference(String reference) {
    return 'Reference $reference';
  }

  @override
  String get storeOrderStatusDemo => 'Demo order';

  @override
  String get storeOrderTotal => 'Total';

  @override
  String get storeViewOrders => 'View orders';

  @override
  String get storeContinueShopping => 'Continue shopping';

  @override
  String get storeSearchNoResults => 'No products found';

  @override
  String get storeSearchNoResultsBody => 'Try another search or category.';

  @override
  String get storeClearFilters => 'Clear filters';

  @override
  String get storeProductNotFound => 'Product not found';

  @override
  String get storeProductNotFoundBody =>
      'This product is no longer in the demo catalog.';

  @override
  String get storeOrderPlacedBody =>
      'This is a demo order and was not sent to a real store.';

  @override
  String get communityTitle => 'Community';

  @override
  String get communityDemoSubtitle => 'Community';

  @override
  String get communityDemoNote =>
      'Community posts are shared with other registered patients.';

  @override
  String get communityWritePost => 'Share a question or experience';

  @override
  String get communityComposerTitle => 'New post';

  @override
  String get communityComposerHint =>
      'Share a question or experience with other parents…';

  @override
  String get communityComposerTopic => 'Topic';

  @override
  String get communityComposerNote =>
      'Posts are published to the DANNA community.';

  @override
  String get communityPublish => 'Publish post';

  @override
  String get communityCancel => 'Cancel';

  @override
  String get communityComposerEmptyError =>
      'Write something before publishing.';

  @override
  String get communityAllTopics => 'All';

  @override
  String get communityTopicNewbornCare => 'Newborn care';

  @override
  String get communityTopicFeeding => 'Feeding';

  @override
  String get communityTopicSleep => 'Sleep';

  @override
  String get communityTopicHospitals => 'Hospitals';

  @override
  String get communityTopicTips => 'Tips';

  @override
  String get communityLike => 'Like';

  @override
  String get communityUnlike => 'Unlike';

  @override
  String get communityComment => 'Comment';

  @override
  String get communityShare => 'Share';

  @override
  String get communityCommentsTitle => 'Comments';

  @override
  String communityCommentsCount(int count) {
    return '$count comments';
  }

  @override
  String get communityNoComments => 'No comments yet';

  @override
  String get communityNoCommentsBody => 'Be the first to reply.';

  @override
  String get communityAddCommentHint => 'Write a comment…';

  @override
  String get communitySend => 'Send';

  @override
  String get communityPostTitle => 'Post';

  @override
  String get communityPostNotFound => 'Post not found';

  @override
  String get communityPostNotFoundBody => 'This post is no longer available.';

  @override
  String get communityBackToFeed => 'Back to community';

  @override
  String get communitySampleLabel => 'Sample post';

  @override
  String get communityJustNow => 'Just now';

  @override
  String get communityYou => 'You';

  @override
  String get communityNoPosts => 'No posts yet';

  @override
  String get communityNoPostsBody =>
      'Start the first conversation in this topic.';

  @override
  String get communityStartPost => 'Start a post';

  @override
  String get communityDisclaimer =>
      'The community does not replace medical advice.';

  @override
  String get communityShareDemo => 'Sharing is a demo action in this preview.';

  @override
  String get communityPostPublished => 'Post published';

  @override
  String get homeCardHospitalsBody =>
      'Find NICUs and reported nursery availability near you';

  @override
  String get homeCardDoctorsBody => 'Browse newborn and pediatric specialists';

  @override
  String get homeCardCommunityBody => 'Ask questions and share experiences';

  @override
  String get homeCardStoreBody => 'Everyday essentials for your newborn';

  @override
  String get hospitalsTitle => 'Hospitals';

  @override
  String get hospitalsSubtitle =>
      'Reported nursery availability from the hospital directory';

  @override
  String get hospitalsSearchHint => 'Search hospitals by name or area';

  @override
  String get hospitalsSearchNoResults => 'No hospitals match your search';

  @override
  String get hospitalsSearchNoResultsBody =>
      'Try a different hospital name, city or area.';

  @override
  String get hospitalsClearSearch => 'Clear search';

  @override
  String get hospitalsListTitle => 'All hospitals';

  @override
  String get hospitalsResultsTitle => 'Search results';

  @override
  String get hospitalsEmpty => 'No hospitals to show';

  @override
  String get hospitalsEmptyBody => 'Pull to refresh or check your connection.';

  @override
  String get hospitalsLocationBody =>
      'Choose a location to see nearby hospitals and real distances.';

  @override
  String get hospitalsSetLocation => 'Set your location';

  @override
  String get hospitalsSortedByDistance =>
      'Nearest first, based on your selected location';

  @override
  String get chooseLocationOnMap => 'Choose location on the map';

  @override
  String get pickLocationTitle => 'Pick a location';

  @override
  String get pickLocationBody =>
      'Move the map so the pin sits on the area you want.';

  @override
  String get useThisLocation => 'Use this location';

  @override
  String get errorValidation => 'Please check the highlighted fields.';

  @override
  String get errorUnauthorized => 'Please sign in to continue.';

  @override
  String get errorForbidden => 'You don\'t have access to this.';

  @override
  String get errorNotFound => 'We couldn\'t find what you were looking for.';

  @override
  String get errorConflict =>
      'This request conflicts with current availability.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Please try again later.';

  @override
  String get errorServer => 'The server is temporarily unavailable.';

  @override
  String get errorTimeout => 'The request timed out. Try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';
}
