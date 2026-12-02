/// Validasi form yang dipakai di beberapa layar.
///
/// Setiap fungsi mengembalikan `null` jika valid, atau pesan error
/// (String) jika tidak valid. Ini adalah format yang diminta `TextFormField`.
class Validators {
  Validators._();

  static String? required(String? value, {String label = 'Kolom'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }
    return null;
  }

  static String? name(String? value) {
    final String? empty = required(value, label: 'Nama');
    if (empty != null) return empty;
    if (value!.trim().length < 3) {
      return 'Nama minimal 3 karakter.';
    }
    return null;
  }

  static String? email(String? value) {
    final String? empty = required(value, label: 'Email');
    if (empty != null) return empty;

    final RegExp pattern = RegExp(r'^[\w\.\-+]+@[\w\-]+\.[\w\.\-]+$');
    if (!pattern.hasMatch(value!.trim())) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  static String? password(String? value) {
    final String? empty = required(value, label: 'Password');
    if (empty != null) return empty;
    if (value!.length < 6) {
      return 'Password minimal 6 karakter.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final String? empty = required(value, label: 'Konfirmasi password');
    if (empty != null) return empty;
    if (value != password) {
      return 'Konfirmasi password tidak sama.';
    }
    return null;
  }

  /// Nomor telepon opsional, tetapi jika diisi harus 9-15 digit.
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final String digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 9 || digits.length > 15) {
      return 'Nomor telepon harus 9-15 digit.';
    }
    return null;
  }
}
