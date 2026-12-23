class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://app.oribrix.com';
  // static const String baseUrl = "http://192.168.88.14:5000";

  //Refresh Tokend
  static const String refreshToken = "/api/auth/refresh-token";
  //Signup
  static const String signup = '/api/auth/register';
  static const String verifyOtp = "/api/auth/verify-otp";
  static const String resendOTP = "/api/auth/resend-otp";
  //Login
  static const String login = '/api/auth/customer-login';
  static const String sendOTP = '/api/auth/send-otp';
  //Forgot password
  static const String forgotPasswordSendOtp =
      "/api/auth/forgot-password/send-otp";
  static const String forgotPasswordVerifyOtp =
      "/api/auth/forgot-password/verify-otp";
  static const String updatePassword = "/api/auth/forgot-password/reset";
  //Profile
  static const String profile = '/api/customer/v1/profile';
  //Projects & Sites
  static const String projectsAndSites = "/api/customer/v1/display-sites";
  static const String addSite = "/api/customer/v1/add-sites";
  static const String editSite = "/api/customer/v1/edit-sites";
  static const String deleteSite = "/api/customer/v1/delete-sites";
  //Addresses
  static const String sitesNames = "/api/customer/v1/display-sites-name";
  static const String allAddresses = "/api/customer/v1/display-address";
  static const String addAddress = "/api/customer/v1/add-address";
  static const String updateAddress = "/api/customer/v1/edit-address";
  static const String deleteAddress = "/api/customer/v1/delete-address";
  //Claim Vouchers
  static const String requestclaim = "/api/coupon/v1/upload";
  static const String allVouchers = "/api/coupon/v1/approved";
  //Refer & Earn
  static const String referAndEarn = "/api/customer/v1/referral";
  //Home
  static const String home = '/api/v1/mobile/home';
  static const String homeFeed = '/api/v1/mobile/home/feed';
  static const String bestSellers = "/api/v1/vendor-product/bestsellers";
  static const String notifications = "/api/notification/v1/customer";
  static const String updateHomeAddress = "/api/customer/v1/select-address";
  static const String homebroadCast = "/api/v1/banners";
  static const String categoryWiseProducts =
      "/api/v1/vendor-product/category-wise";
  //Categories
  static const String discover = '/api/product/v1/categories';
  static const String publicCategories = '/api/product/v1/public/categories';
  static const String getSubCategories = '/api/v1/sub-category';
  static const String getProducts = '/api/v1/vendor-product/search';
  static const String getProductDetails = '/api/v1/vendor-product/details';
  static const String getProductReviews = '/api/v1/vendor-product/reviews';
  static const String getProductsByBrand = "/api/v1/brands";
  //Cart
  static const String updateCart = '/api/v1/cart/item';
  static const String getCart = '/api/v1/cart';
  static const String removeItemFromCart = "/api/v1/cart/remove";
  static const String updateCartCheckOut = "/api/v1/cart/checkout-options";
  static const String cartSummary = "/api/v1/cart/summary";
  static const String cartDeliveryCharges = "/api/v1/cart/delivery-charges";
  static const String expressQuote = "/api/v1/cart/express-quote";
  //orders
  static const String orders = "/api/v1/order";
  static const String verifyPayment = "/api/v1/order/verify-payment";
  static const String paymentVerify = "/api/v1/payment/verify";
  static const String paymentFailed = "/api/v1/payment/failed";
  //Splash
  static const String splashVideo = "/api/admin/v1/video";
  //RFQ
  static const String RFQProducts = "/api/rfq/v1/get-products";
  static const String RFQ = "/api/rfq/v1";
  //GST
  static const String gst = "/api/customer/v1/billing-details";
  //Return History
  static const String returnHistory = "/api/v1/order/returns";
  //Logout
  static const String logout = "/api/auth/logout";
  //Policies
  static const String privacyPolicy = "/api/v1/policies/privacy";
  static const String returnRefundPolicy = "/api/v1/policies/return-refund";
  static const String termsAndConditions = "/api/v1/policies/terms";
  static const String shippingPolicy = "/api/v1/policies/shipping-delivery";
  static const String cancellationPolicy = "/api/v1/policies/cancellation";
  //Search
  static const String searchProducts = "/api/v1/vendor-product/search-products";
  static const String clearSearchHistory =
      "/api/v1/vendor-product/clear-search-history";
  //Live location
  static const String userLiveLocation = "/api/customer/v1/add-liv-address";
  static const String filterProducts = '/api/product/v1/filter';
  static const String guestApplyFilters = '/api/v1/filter';
  static const String filterOptions = '/api/v1/filter';

  static const String rmcListings = '/api/v1/rmc/listings';
  static const String rmcLeads = '/api/v1/rmc/leads';
  static const String rmcMyLeads = '/api/v1/rmc/leads/mine';
}
