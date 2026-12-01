import '../domain/customer.dart';

abstract interface class AuthRepository {
  Future<Customer> register(
    String name,
    String email,
    String password,
    String province,
    String phone,
  );
  Future<Customer> login(String email, String password);
  Future<void> restoreSession();
  Future<Customer> updateProfile(String name, String province, String phone);
  Future<Customer> updateProfileImage(String image);
  Future<void> changePassword(String currentPassword, String newPassword);
  Future<List<Map<String, dynamic>>> adminUsers();
  Future<Map<String, dynamic>> adminSales();
  Future<void> setUserBlocked(int id, bool blocked);
  Future<void> logout();
  Customer? getCurrentCustomer();
  String? getAuthToken();
  bool get isAuthenticated;
}
