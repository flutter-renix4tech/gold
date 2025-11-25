class EndPoints {
  // static const String baseUrl = "https://api.aspire-tic.com/api/";
  static const String baseUrl = "https://istanha.marbu7a.com/api/";

  //general
  static const String cities = "states";
  static const String sendContactUsMessage = "contact";
  static const String staticPages = "statistics";

  // auth
  static const String login = "users/login";
  static const String register = "users/register";
  static const String logout = "users/logout";
  static const String changePassword = "users/changePassword";
  static const String deleteAccount = "users/delete_acount";
  static const String forgotPassword = "users/send-otp";
  static const String verifyOtp = "users/verify-otp";
  static const String resetPassword = "users/reset-password";

  //home
  static const String userHome = "home/sliders";
  static const String homeServices = "home/services";
  static const String requestService = "orders";
  static const String serviceCategories = "departments/";
  static const String getDoctors = "doctors/";
  static const String bookDoctorAppointment = "booking";
  static const String consulte = "consultation";
  static const String getPharmacies = "pharmacies/2";
  static const String requestPrescription = "bookingpharm";
  static const String getNurses = "nursing/";
  static const String getLabs = "laboratories/";
  static const String bookLabService = "bookinglabor";
  static const String getLabDetails = "laboratory_services/";

  //profile
  static const String getCompanyProfileData = "my-contracts";
  static const String updateProfile = "users/profile_update";
  static const String getConsultations = "user_consultation";
  // static const String sendContractRequest = "contract";

  // alerts
  static const String getAlerts = "notifications";

  // orders
  static const String getMyOrders = "orders-with-offers";
  static const String deleteOrder = "orders/";
  static const String rateService = "ratings";

  // technical
  static const String aboutTech = "technical/tech_data/";

  // offers
  static const String getOffers = "order/offers";
  static const String acceptOffer = "offers/accept";
  static const String rejectOffer = "offers/reject";
}
