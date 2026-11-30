# MyPortfolio Mobile

[![CI](https://github.com/felishangeline/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/felishangeline/myportofolio_mobile/actions/workflows/main.yaml)

Aplikasi mobile portofolio pribadi yang dibuat dengan Flutter sebagai bagian dari mata kuliah Pemrograman Berbasis Platform (CSGE602022). Halaman utama menampilkan identitas pemilik dan menu untuk melihat serta menambah proyek dan edukasi.

## Menjalankan aplikasi

Pastikan Flutter SDK sudah terpasang, lalu jalankan perintah berikut dari root proyek:

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

`API_BASE_URL` adalah origin backend Django, tanpa akhiran `/api/v1`. Untuk emulator Android, `10.0.2.2` mengarah ke localhost komputer host; untuk perangkat fisik, ganti dengan alamat IP komputer pada jaringan yang sama. Pastikan backend Django berjalan dan endpoint `/api/v1/projects/`, `/api/v1/educations/`, serta endpoint token tersedia. URL produksi dapat diberikan dengan `--dart-define=API_BASE_URL=https://your-backend.example.com`.

Daftar proyek dan edukasi dapat dibaca tanpa login. Penambahan proyek dan edukasi memerlukan login; aplikasi meminta token DRF lalu mengirimkannya sebagai `Authorization: Token <key>`. Ketika server mengembalikan HTTP 401, sesi lokal dibersihkan dan pengguna diminta login kembali. Untuk logout, aplikasi juga menghapus token lokal.

Untuk memeriksa kualitas kode:

```sh
flutter analyze
```

Untuk membuat APK release:

```sh
flutter build apk --release --dart-define=API_BASE_URL=https://your-backend.example.com
```

Workflow GitHub Actions pada `.github/workflows/main.yaml` menjalankan workflow Flutter Very Good, membangun APK release, dan mengunggah `app-release-apk` sebagai artifact. Atur repository variable `API_BASE_URL` di GitHub Actions agar APK CI memakai URL backend yang sudah di-deploy. Tanpa variable itu, workflow tetap membangun APK dengan nilai default aplikasi.

### Tugas 7

1. **Apa yang dimaksud dengan widget tree dan bagaimana hubungan parent-child bekerja?**

   Widget tree adalah susunan widget bertingkat yang mendeskripsikan antarmuka Flutter. Widget parent membungkus dan mengatur satu atau beberapa child. Parent dapat memberi batas ukuran, posisi, gaya, atau perilaku kepada child. Contohnya, `Scaffold` menjadi parent untuk `AppBar` dan `body`, sedangkan `Padding` membungkus konten agar memiliki jarak dari tepi layar. Susunan ini dibangun kembali oleh Flutter saat perlu memperbarui tampilan.

2. **Widget apa saja yang digunakan dan apa fungsinya?**

   `MaterialApp` menyediakan kerangka aplikasi Material, tema, dan halaman awal. `Scaffold` menyediakan struktur halaman, termasuk app bar dan body. `AppBar` menampilkan judul halaman. `ListView` membuat konten halaman dapat digulir. `Row` menyusun kartu profil secara horizontal dan `Expanded` membagi ruang yang tersedia. `InfoCard` adalah widget khusus untuk menampilkan satu informasi profil dengan `Card`, `Padding`, `Column`, `Text`, dan `FittedBox`. `SizedBox` memberi jarak antarkomponen. `GridView.count` menyusun menu dalam kisi dan `NeverScrollableScrollPhysics` menyerahkan gulir kepada `ListView`. `ItemCard` adalah widget khusus yang membungkus aksi dengan `Material` dan `InkWell`; `Icon` dan `Text` menampilkan isi tombol. Saat tombol dipilih, `ScaffoldMessenger` menampilkan `SnackBar`.

3. **Apa fungsi `MaterialApp` dan mengapa biasanya menjadi root widget?**

   `MaterialApp` menyiapkan fitur tingkat aplikasi yang mengikuti Material Design, seperti tema, navigasi, lokalisasi, dan konfigurasi halaman. Widget ini biasanya menjadi root agar seluruh halaman di bawahnya dapat memakai konfigurasi dan layanan tersebut secara konsisten. Dalam proyek ini, `MyApp` mengembalikan `MaterialApp` dan menetapkan `MyHomePage` sebagai halaman awal.

4. **Apa perbedaan `StatelessWidget` dan `StatefulWidget`, dan kapan memilihnya?**

   `StatelessWidget` tidak menyimpan state yang berubah selama umur widget; tampilannya ditentukan oleh konfigurasi yang diterimanya. `StatefulWidget` memiliki objek `State` untuk menyimpan data yang dapat berubah dan membangun ulang tampilan, biasanya melalui `setState`. Pilih `StatelessWidget` untuk tampilan yang isinya tetap seperti halaman dan kartu pada tugas ini. Pilih `StatefulWidget` ketika interaksi mengubah data yang perlu ditampilkan, seperti formulir yang menyimpan input atau penghitung.

5. **Apa itu `BuildContext` dan mengapa penting di Flutter? Bagaimana digunakan dalam `build`?**

   `BuildContext` adalah referensi ke lokasi sebuah widget di dalam widget tree. Melalui context, widget dapat mencari informasi atau layanan dari ancestor-nya, misalnya tema dengan `Theme.of(context)`, ukuran layar dengan `MediaQuery.of(context)`, dan `ScaffoldMessenger` untuk menampilkan `SnackBar`. Method `build(BuildContext context)` menerima context agar widget dapat menyusun tampilan berdasarkan posisi dan lingkungan tersebut.

6. **Apa itu hot reload dan apa bedanya dengan hot restart? Kapan hot restart atau full restart diperlukan?**

   Hot reload memasukkan perubahan kode ke aplikasi yang sedang berjalan dan umumnya mempertahankan state saat ini. Hot restart memulai ulang aplikasi Flutter dari awal sehingga state aplikasi direset. Hot reload cocok untuk perubahan UI dan logika yang tidak membutuhkan inisialisasi ulang. Gunakan hot restart jika perubahan menyentuh state awal atau proses inisialisasi yang tidak diterapkan ulang oleh hot reload. Full restart diperlukan bila perubahan native, plugin, atau konfigurasi platform perlu dibangun dan dimuat ulang.

## Pengungkapan penggunaan AI

OpenAI Codex digunakan untuk membantu membaca checklist tugas, menyusun model JSON dan integrasi API edukasi, menghubungkan halaman daftar/detail dengan navigasi, dan menyusun draf jawaban reflektif serta instruksi setup. Prompt berfokus pada memenuhi checklist PDF dengan mengikuti struktur dan pola `ApiClient`, `AuthState`, serta form yang sudah ada. Saya meninjau dan merapikan hasilnya, menjalankan code generation, format, serta analyzer. Karena backend Django tidak tersedia di folder ini, kecocokan endpoint dan serializer edukasi tetap perlu diverifikasi terhadap backend yang dideploy.

### Assignment 9

1. **Mengapa menggunakan `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)`?**

   Model Dart memakai nama yang mudah dibaca seperti `startYear`, sedangkan serializer DRF umumnya mengirim dan menerima `start_year`. `FieldRename.snake` menerjemahkan nama tersebut secara konsisten ketika encode dan decode sehingga tidak perlu membangun `Map<String, dynamic>` manual di setiap request. `id` berasal dari server, jadi `includeToJson: false` mencegah ID dikirim kembali saat membuat entri. Nilai default untuk field opsional mencegah parsing gagal saat backend tidak menyertakan nilai kosong. Pendekatan ini juga membantu menangkap ketidaksesuaian tipe atau nama field lebih awal daripada map dinamis.

2. **Mengapa `Future` untuk `FutureBuilder` diinisialisasi di `initState()` dan `ApiClient` melempar `ApiException`?**

   `build()` dapat dipanggil berulang kali. Jika request dibuat langsung di sana, setiap rebuild bisa memulai request baru dan UI berulang kali kembali ke status loading. Menyimpan `Future` di `initState()` membuat satu request dipakai sampai pengguna menarik untuk menyegarkan atau menekan tombol coba lagi. `ApiClient` melempar `ApiException` untuk respons HTTP non-2xx agar status seperti 401 dapat ditangani secara spesifik; mengembalikan `null` akan menyamarkan kegagalan sebagai data kosong dan berisiko menyebabkan null error di pemanggil.

3. **Apa perbedaan SessionAuthentication Django dan TokenAuthentication, dan mengapa aplikasi memakai token?**

   `SessionAuthentication` mengidentifikasi pengguna lewat cookie sesi browser dan lazimnya juga menerapkan perlindungan CSRF untuk operasi tulis. `TokenAuthentication` memakai token eksplisit pada header `Authorization`, sehingga cocok untuk klien Flutter yang tidak berbagi cookie sesi browser. Backend Django tetap dapat mengaktifkan session untuk admin atau browser; pilihan autentikasi API tidak mengharuskan session backend dimatikan.

4. **Apa peran job `build` dan `build_apk` dalam pipeline CI?**

   Job `build` memakai `very_good_workflows` untuk menyiapkan Flutter, mengambil dependency, menjalankan pemeriksaan kualitas dan test, serta membuat file generated sebelum validasi. Job `build_apk` berjalan setelah job itu berhasil; ia mengambil source, menyiapkan Flutter dan dependency, menjalankan code generation, lalu mengompilasi APK release. Langkah upload menyimpan APK sebagai artifact yang dapat diunduh dari GitHub Actions. File `*.g.dart` diabaikan Git agar hasil code generation tidak memenuhi riwayat source, tetapi tetap dibuat ulang di CI agar analyzer dan build memakai kode generated yang segar.

**Catatan konfigurasi backend:** model edukasi di aplikasi mengasumsikan serializer endpoint `/api/v1/educations/` memakai field `institution`, `program`, `start_year`, dan `end_year`, sesuai field pada formulir Assignment 8. Cocokkan nama dan tipe ini dengan serializer backend sebelum demo end-to-end.
