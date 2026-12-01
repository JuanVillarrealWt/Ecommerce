import '../domain/customer.dart';
import 'auth_repository.dart';

class RegisterCustomerUseCase {
  const RegisterCustomerUseCase(this._repository);
  final AuthRepository _repository;
  Future<Customer> call(
    String name,
    String email,
    String password,
    String province,
    String phone,
  ) => _repository.register(name, email, password, province, phone);
}

class LoginCustomerUseCase {
  const LoginCustomerUseCase(this._repository);
  final AuthRepository _repository;
  Future<Customer> call(String email, String password) =>
      _repository.login(email, password);
}

class UpdateCustomerProfileUseCase {
  const UpdateCustomerProfileUseCase(this._repository);
  final AuthRepository _repository;
  Future<Customer> call(String name, String province, String phone) =>
      _repository.updateProfile(name, province, phone);
}

class UpdateProfileImageUseCase {
  const UpdateProfileImageUseCase(this._repository);
  final AuthRepository _repository;
  Future<Customer> call(String image) => _repository.updateProfileImage(image);
}

class ChangePasswordUseCase {
  const ChangePasswordUseCase(this._repository);
  final AuthRepository _repository;
  Future<void> call(String currentPassword, String newPassword) => _repository.changePassword(currentPassword, newPassword);
}

class AdminDashboardUseCase {
  const AdminDashboardUseCase(this._repository);
  final AuthRepository _repository;
  Future<List<Map<String, dynamic>>> users() => _repository.adminUsers();
  Future<Map<String, dynamic>> sales() => _repository.adminSales();
  Future<void> setBlocked(int id, bool blocked) => _repository.setUserBlocked(id, blocked);
}

class LogoutCustomerUseCase {
  const LogoutCustomerUseCase(this._repository);
  final AuthRepository _repository;
  Future<void> call() => _repository.logout();
}

class GetCurrentCustomerUseCase {
  const GetCurrentCustomerUseCase(this._repository);
  final AuthRepository _repository;
  Customer? call() => _repository.getCurrentCustomer();
  bool get isAuthenticated => _repository.isAuthenticated;
}
