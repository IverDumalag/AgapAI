class ValidationUtils {
  // Email validation - RFC 5322 compliant
  static String? validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';

    // More comprehensive email regex
    final emailRegex = RegExp(
        r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$');

    if (!emailRegex.hasMatch(v)) return 'Enter a valid email address';
    if (v.length > 254) return 'Email address is too long';

    return null;
  }

  // First name validation
  static String? validateFirstName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'First name is required';
    if (v.length < 2) return 'First name must be at least 2 characters';
    if (v.length > 30) return 'First name must not exceed 30 characters';

    // Allow only letters, apostrophes, and dashes
    final nameRegex = RegExp(r"^[a-zA-Z'-]+$");
    if (!nameRegex.hasMatch(v)) {
      return 'First name can only contain letters, apostrophes, and dashes';
    }

    return null;
  }

  // Last name validation
  static String? validateLastName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Last name is required';
    if (v.length < 2) return 'Last name must be at least 2 characters';
    if (v.length > 30) return 'Last name must not exceed 30 characters';

    // Allow only letters, apostrophes, and dashes
    final nameRegex = RegExp(r"^[a-zA-Z'-]+$");
    if (!nameRegex.hasMatch(v)) {
      return 'Last name can only contain letters, apostrophes, and dashes';
    }

    return null;
  }

  // Username validation
  static String? validateUsername(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Username is required';
    if (v.length < 3) return 'Username must be at least 3 characters';
    if (v.length > 30) return 'Username must not exceed 30 characters';

    // Allow only letters and numbers, no special characters
    final usernameRegex = RegExp(r'^[a-zA-Z0-9]+$');
    if (!usernameRegex.hasMatch(v)) {
      return 'Username can only contain letters and numbers';
    }

    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  // Confirm password validation
  static String? validateConfirmPassword(String? value, String password) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please confirm your password';
    if (v != password) return 'Passwords do not match';
    return null;
  }
}
