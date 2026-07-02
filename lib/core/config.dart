class Config {
  static String? firebaseKey;

  static String? projectID = "redbus-3ec46";

  static String razorpayKey = "rzp_test_SzpZ5tQ2WrwUCi";

  static String googleMapsKey = "AIzaSyC6O1gteaSILptO0Di8Ka7tN1yJGagXoqU";

  static const String baseUrl = "https://admin.nexspace.com/public/";

  static const String baseUrlApi = "https://admin.nexspace.com/public/api";

  static const Map<String, dynamic> header = {
    "Content-Type": "application/json",
  };

  static const String relationGoalList = "/goal";
  static const String getInterestList = "/interest";
  static const String languagelist = "/languagelist";
  static const String religionlist = "/religionlist";
  static const String regiseruser = "/reg_user";
  static const String socialLogin = "/social_login";
  static const String mobileCheck = "/mobile_check";
  static const String homeData = "/home_data";
  static const String searchUsers = "/search_users";
  static const String wishlistToggle = "/wishlist_toggle";
  static const String wishlistList = "/wishlist_list";
  static const String wishlistRemove = "/wishlist_remove";
  static const String profileInfo = "/profile_info";
  static const String userLogin = "/user_login";
  static const String loginWithOtp = "/login_with_otp";
  static const String mapInfo = "/map_info";
  static const String likeDislike = "/like_dislike";
  static const String editProfile = "/edit_profile";
  static const String likeMe = "/like_me";
  static const String getConnectedUsers = "/get_connected_users";
  static const String browseUsers = "/get_connected_users";
  static const String browseEvents = "/browse_events";
  static const String nearbyUsers = "/nearby_users";
  static const String toggleVisibility = "/toggle_visibility";
  static const String eventDetails = "/event_details";
  static const String favourite = "/favourite";
  static const String passed = "/passed";
  static const String newMatch = "/new_match";
  static const String delUnlike = "/del_unlike";
  static const String profileView = "/profile_view";
  static const String filter = "/filter";
  static const String plan = "/plan";
  static const String paymentGateway = "/paymentgateway";
  static const String planPurchase = "/plan_purchase";
  static const String faq = "/faq";
  static const String accDelete = "/acc_delete";
  static const String pageList = "/pagelist";
  static const String notificationList = "/u_notification_list";
  static const String userInfo = "/user_info";
  static const String connectionStatus = "/connection/status";
  static const String forgetPassword = "/forget_password";
  static const String pro_pic = "/pro_image";

  // Space APIs
  static const String browseSpaces = "/browse_spaces";
  static const String spaceDetails = "/space_details";
  static const String checkSpaceAccess = "/check_space_access";
  static const String enterSpace = "/enter_space";
  static const String exitSpace = "/exit_space";
  static const String spaceUsers = "/space_users";
  static const String spaceCheckin = "/space_checkin";
  static const String profileblock = "/profile_block";
  static const String reportapi = "/report";
  static const String blocklist = "/blocklist";
  static const String unblockapikey = "/unblock";
  static const String getblockapi = "/getblocklist";
  static const String identifyapi = "/identity_doc";
  static const String smstypeapi = "/sms_type";
  static const String msgotpapi = "/msg_otp";
  static const String generateOtp = "/generate_otp";
  static const String verifyOtp = "/verify_otp";
  static const String twilyootpapi = "/twilio_otp";
  static const String walletupapi = "/wallet_up";
  static const String walletreportapi = "/wallet_report";
  static const String giftlistapi = "/gift_list";
  static const String packagelistapi = "/list_package";
  static const String packagepurcheaseapi = "/package_purchase";
  static const String coinreportapi = "/coin_report";
  static const String requestwithdrewapi = "/request_withdraw";
  static const String payoutlistapi = "/payout_list";
  static const String giftbuyapi = "/giftbuy";
  static const String mygiftapi = "/my_gift";
  static const String referansearnapi = "/getdata";
  static const String paystackapi = "paystack/index";

  // Premium Features
  static const String whoViewedProfile = "/who_viewed_profile";
  static const String boostProfile = "/boost_profile";
  static const String swipeStatus = "/swipe_status";
  static const String consumeSwipe = "/consume_swipe";
  static const String advancedSearch = "/advanced_search";

  // Subscription
  static const String subscriptionPlans = "/subscription_plans";
  static const String subscriptionPurchase = "/subscription_purchase";
  static const String subscriptionStatus = "/subscription_status";

  // QR Referral Attribution
  static const String referralScan = "/referral_scan";
  static const String referralConvert = "/referral_convert";
  static const String referralStats = "/referral_stats";

  // chat
  static const String chatList = "/chat_list";
  static const String streamToken = "/stream_token";
  static const String sendMessageMeta = "/send_message_meta";
  static const String chatMarkRead = "/mark_read";
  static const String chatMute = "/chat_mute";
  static const String chatUnmute = "/chat_unmute";
  static const String chatClear = "/chat_clear";

  // WorkBuddy Mode
  static const String workbuddyToggle = "/workbuddy_toggle";
  static const String workbuddyNearby = "/workbuddy_nearby";
  static const String workbuddyRequest = "/workbuddy_request";

  // Onboarding Progress APIs
  static const String onboardingSaveProgress = "/onboarding/save_progress";
  static const String onboardingGetProgress = "/onboarding/get_progress";
  static const String onboardingClearProgress = "/onboarding/clear_progress";
  static const String onboardingCheckStatus = "/onboarding/check_status";
  static const String onboardingMarkComplete = "/onboarding/mark_complete";
  static const String updateDeviceToken = "/updateDeviceToken";

  static String oneSignel = "94b2b6c5-fabb-4454-a2b7-75cf75b84789";
}
