/// Mengubah error menjadi pesan yang ramah untuk ditampilkan ke pengguna.
String readableError(Object error) {
  final String message = error.toString();
  if (message.startsWith('Exception: ')) {
    return message.replaceFirst('Exception: ', '');
  }
  return 'Terjadi kesalahan. Silakan coba lagi.';
}
