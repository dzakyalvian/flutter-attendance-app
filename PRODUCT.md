# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Saat ini tidak ada pengguna akhir nyata; produk ini adalah proyek sekolah dan artefak portofolio.

Audience sesungguhnya adalah guru penguji dan penilai rapot, yang menilai lewat tampilan dan cara kerja aplikasi.

Peran yang didesain di dalam aplikasi (dari PRD):

- **Admin** — mengelola sesi presensi dan memantau kehadiran peserta.
- **Participant** — melakukan check-in/check-out dan melihat riwayat kehadirannya sendiri.

Belum dikonfirmasi: lembaga nyata yang akan memakai aplikasi ini (kelas, ekstrakurikuler, atau kampus). Keputusan ini terbuka dan tidak boleh diasumsikan oleh pekerjaan desain berikutnya.

## Product Purpose

Aplikasi mobile untuk mencatat dan memantau kehadiran secara terstruktur: check-in dan check-out peserta disertai foto bukti, sehingga pengelola bisa melihat siapa yang hadir, siapa yang terlambat, dan siapa yang belum check-out.

Latar masalahnya adalah pencatatan kehadiran manual yang sulit dipantau dan tidak terstruktur.

Sukses di tahap ini diukur sebagai: **tampilan yang rapi dan meyakinkan untuk dijadikan screenshot rapot.** Kelengkapan fitur diukur terhadap acceptance criteria PRD.

## Positioning

Diposisikan sebagai proyek sekolah dan portofolio yang membuktikan kemampuan pengembangan mobile full-stack (Flutter + Firebase) dengan pendekatan AI-assisted development — bukan produk komersial.

Tidak ada klaim pasar, harga, pelanggan, atau testimoni yang boleh dibuat.

## Operating Context

- **Dokumen sumber:** `docs/PRD.md` (1047 baris), `docs/AUDIT.md`, `docs/ROADMAP.md`. Folder `docs/` masuk `.gitignore` dan tidak ikut commit.
- **Alur kerja:** setiap fase mengikuti urutan Analisis → Perencanaan → Persetujuan → Implementasi → Pengujian → Review. Fase tidak dilanjutkan tanpa review.
- **Bahasa:** seluruh teks antarmuka Bahasa Indonesia.
- **Tujuan pengambilan gambar:** aplikasi dibuka di Firefox pada mode responsive 390×844 karena Android SDK tidak terpasang di mesin dev. Web hanya alat bantu pratinjau, bukan bagian produk.
- **Kondisi saat ini:** Email/Password Firebase sudah aktif. Firebase Storage belum tersedia. Belum ada perangkat Android atau emulator untuk pengujian nyata.

## Capabilities and Constraints

**Kemampuan:**

- Dua role dengan navigasi bottom-bar terpisah dan pengguna tidak dapat mengakses halaman role lain.
- Sesi presensi punya enam jendela waktu (check-in: buka, batas On Time, tutup; check-out: buka, target, tutup).
- Status kehadiran: `On Time`, `Late`, `Missing Checkout`, `Completed`.
- Admin membuat dan mengedit sesi lewat 8 date-time picker dengan validasi urutan waktu.
- UI harus selalu menampilkan state: Loading, Success, Empty, Error, Disabled.

**Kendala teknis yang mengikat:**

- Jangan mengubah konfigurasi Firebase tanpa persetujuan.
- Jangan menghapus file yang sudah ada tanpa persetujuan.
- Jangan menambahkan package yang tidak perlu.
- `flutter analyze` harus bersih tanpa issue.
- Kode harus tetap terbaca oleh developer pemula: naming jelas, pisahkan UI/model/service, pakai widget reusable, hindari abstraksi yang tidak perlu.
- Foto check-in/check-out: keputusan penyimpanan **terbuka** (Firebase Storage butuh plan Blaze). Kandidat yang sudah dibahas: Cloudinary, base64 di Firestore, penyimpanan lokal. Ini keputusan produk yang belum dibuat.

## Brand Commitments

**Arah desain (PRD §8.1, mengikat):**

| Aspek | Komitmen |
| --- | --- |
| Style | Modern, minimalis, profesional |
| Warna | Biru dan putih |
| Layout | Bersih dan terstruktur |
| Navigation | Sederhana dan mudah dipahami |
| Components | Reusable widgets |
| Feedback | Loading, Success, Error, Empty State |
| Responsiveness | Menyesuaikan ukuran layar Android |

**Aset dan nama:**

- Nama produk: **Attendance App** (konstanta `Constants.appName`).
- Logo berupa ikon `Icons.fact_check_rounded` di kotak membulat — belum ada aset grafis khusus.

**Istilah yang tidak boleh diubah:**

- Label status kehadiran tetap berbahasa Inggris: `On Time`, `Late`, `Missing Checkout`, `Completed`.
- Istilah yang diperbarui di PRD FR terkait (misalnya: Presensi, Session, Check-in) konsisten sepanjang aplikasi.

## Evidence on Hand

**Ada:**

- `docs/PRD.md` — dokumen syarat lengkap 1047 baris dengan acceptance criteria.
- 48 file Dart di `lib/` (~7.189 baris) yang sudah diimplementasi dan ter-commit.
- `flutter analyze` bersih; 12 test lulus (validator, logika status kehadiran, badge, splash→login, dashboard admin & participant).
- Data dummy 10 sesi presensi yang mencakup seluruh status (`s1`–`s10`).
- Akun demo: `admin@demo.com / admin123` dan `participant@demo.com / participant123`.
- Git baseline bersih: `main` dengan commit `b1f207a`, `d72b909`, `7513819`.

**Tidak ada — dan pekerjaan desain berikutnya dilarang mengarangnya:**

- Belum ada pengguna nyata, hasil pengujian pengguna, testimoni, testimoni kelas, atau studi kasus.
- Belum ada foto presensi sungguhan (foto masih placeholder).
- Belum ada data Firebase Firestore (masih dummy).
- Belum ada pengukuran performa, error rate, atau metrik apa pun.

## Product Principles

1. **Konsistensi mengalahkan ekspresi.** NFR-06 mengikat UI, navigasi, komponen, dan format data harus konsisten; komponen reusable dipakai ulang daripada tampilan sekali pakai.
2. **Satu layar, satu tujuan.** Aplikasi ini untuk tugas cepat dan berulang (check-in/check-out), jadi keterbacaan dan kecepatan scan lebih penting daripada kekayaan visual.
3. **Setiap status harus bisa dipertanggungjawabkan.** Status akhir selalu dapat ditelusuri kembali ke jendela waktu dan data presensi yang jelas.
4. **Rambu pengembangan mengikat desain.** Kode harus tetap terbaca oleh pemula; keputusan desain yang membuat kode sulit dipahami harus dibatalkan.
5. **Jangan mengarang bukti.** Tanpa data nyata, antarmuka tidak boleh menampilkan klaim yang belum terbukti.
