class AppConstat {
  static const baseUrl = 'https://test.nativefriendly.com';
  // static const baseUrl = 'http://192.168.1.22:8000';

  static const login = '$baseUrl/api/v1/vendors/login';
  static const profile = '$baseUrl/api/v1/auth/profile';
  static const signup = '$baseUrl/api/v1/vendors/register';
  static const vendorUpdate = '$baseUrl/api/v1/vendors/update';
  static const myVendor = '$baseUrl/api/v1/vendors/me';
  static const hallCreate = '$baseUrl/api/v1/halls';
  static const library = '$baseUrl/api/v1/libraries';
  static const status = '$baseUrl/api/v1/completion-status';
  static const plan = '$baseUrl/api/v1/plans';
  static const studentCreate = '$baseUrl/api/v1/students/create';
  static const student = '$baseUrl/api/v1/students';
  static const dashboard = '$baseUrl/api/v1/dashboard';
  static const getCreatedLocker = '$baseUrl/api/v1/hall-lockers';
  static const notification = '$baseUrl/api/v1/notifications';
  static const subscription = '$baseUrl/api/v1/subscription-types';
  static const adminProfile = '$baseUrl/api/admin/profile';
  static const states = '$baseUrl/api/v1/states';
  static const city = '$baseUrl/api/v1/cities';
  static const seates = '$baseUrl/api/v1/seats';
  static const lockers = '$baseUrl/api/v1/hall-lockers';
  static const employee = '$baseUrl/api/v1/employees';
}
