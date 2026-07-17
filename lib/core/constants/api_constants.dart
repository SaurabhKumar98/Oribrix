class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://verceloribrixbackend.onrender.com';
  //Signup
  static const String signup = '/api/auth/register';
  static const String verifyOtp = "/api/auth/verify-otp";
  //Login
  static const String login = '/api/auth/customer-login';
  static const String sendOTP = '/api/auth/send-otp';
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

  static const String home = '/home';
  static const String discover = '/api/product/v1/categories';
  static const String getSubCategories = '/api/v1/sub-category';
  static const String getProducts = '/api/v1/vendor-product/search';
  static const String getProductDetails = '/api/v1/vendor-product/details';
  static const String updateCart = '/api/v1/cart/item';
  static const String getCart = '/api/v1/cart';
}
