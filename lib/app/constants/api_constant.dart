class ApiConstant {
  // Base URLs
  static const String baseUrl = 'https://api.quickli.com'; // Replace with actual base URL
  
  // Google Maps API Key
  // TODO: Move this to environment variables or secure config
  static const String googleMapsApiKey = 'AIzaSyBwHJHmUC8dGDANc0gUECKXqRyL75hEqio';
  
  // API Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';
  
  // Business endpoints
  static const String createBusiness = '/business/create';
  static const String updateBusiness = '/business/update';
  static const String uploadFile = '/files/upload';
}
