# myportofolio_mobile

# MyPortfolio Mobile

[![CI](https://github.com/callystaarviana-coder/myportofolio_mobile/actions/workflows/main.yaml/badge.svg?branch=main&event=push)](https://github.com/callystaarviana-coder/myportofolio_mobile/actions/workflows/main.yaml)

MyPortfolio Mobile adalah aplikasi Flutter untuk portofolio pribadi PBP. Halaman utama menampilkan identitas pemilik dan empat kartu aksi. Kartu Tambah Proyek dan Tambah Edukasi membuka formulir masing-masing. Kedua formulir dapat diakses dari drawer.

## Setup

### Dependensi Flutter

Siapkan Flutter SDK dengan Dart yang memenuhi versi di `pubspec.yaml` (`^3.13.7`). Dari direktori yang berisi `pubspec.yaml`, pasang dependensi dan buat serializer JSON.

```bash
flutter pub get
dart run build_runner build
```

### Backend Django

Untuk pengujian lokal, gunakan cabang `master` yang memuat perubahan autentikasi token di commit `529fa06`. [Repositori backend Django](https://github.com/callystaarviana-coder/myportofolio/tree/master)

Dari direktori Django yang berisi `manage.py`, jalankan perintah berikut. Akun superuser lokal digunakan untuk menguji penambahan entri Edukasi.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

### Jalankan Flutter

Biarkan Django berjalan, lalu buka terminal di repo Flutter. `API_BASE_URL` diisi dengan alamat dasar server. `ApiClient` sudah menambahkan path seperti `/api/v1/education/`.

**Chrome dengan backend lokal**

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

**Emulator Android dengan backend lokal**

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

**Android dengan backend PWS**

Jalankan perintah ini setelah endpoint Education dan autentikasi token tersedia di PWS. Gunakan backend lokal selama endpoint PWS masih mengembalikan `404`. [API Education di PWS](https://callysta-arviana-myportofolio.pws.cs.ui.ac.id/api/v1/education/)

```bash
flutter run --dart-define=API_BASE_URL=https://callysta-arviana-myportofolio.pws.cs.ui.ac.id
```

APK dari GitHub Actions memakai variabel repositori `API_BASE_URL` jika tersedia. Nilai bawaannya adalah `http://10.0.2.2:8000` untuk emulator dengan Django lokal.

### Verifikasi integrasi

1. Buka **Lihat Edukasi** sebelum login, lalu ketuk salah satu entri untuk melihat detailnya.
2. Buka **Tambah Edukasi**, login dengan akun superuser untuk server yang digunakan, lalu isi formulir dan tekan **Simpan**.
3. Periksa bahwa entri baru tampil di **Daftar Edukasi** dan di respons endpoint `/api/v1/education/` pada server yang sama.

Jalankan pemeriksaan kode dan tes dari repo Flutter.

```bash
flutter analyze
flutter test
flutter test --platform chrome
```

## Progres

- **Tutorial 08** — Menyiapkan proyek Flutter dan memisahkan halaman utama ke `lib/menu.dart`.
- **Tugas 7** — Menyesuaikan kartu profil, memberi warna berbeda pada tombol, dan memperbaiki layout saat ukuran teks diperbesar.
- **Tutorial 09** — Menambahkan drawer bersama, navigasi, serta formulir Tambah Proyek dan dialog ringkasannya.
- **Tugas 8** — Menambahkan formulir Edukasi, akses dari kartu dan drawer, validasi, dialog ringkasan, dan widget test.

### TUGAS INDIVIDU 7

1. Widget tree adalah susunan widget yang membentuk tampilan di Flutter. Saya lebih gampang memahaminya waktu mencari bagian yang perlu diubah untuk label profil. Di menu.dart, Row punya tiga Expanded di dalam children, lalu setiap Expanded punya satu InfoCard di dalam child. Row mengatur posisi kartu, Expanded membagi lebarnya, dan InfoCard mengatur isinya. Jadi saat mau mengganti Nama menjadi Name, saya cukup cari bagian InfoCard yang menerima label itu.

2. Widget yang saya pakai di proyek ini antara lain:
- MyApp memulai aplikasi dan mengembalikan MaterialApp, yang mengatur tema dan halaman awal.
- MyHomePage menyusun halaman utama. Scaffold menjadi kerangka halaman dan AppBar menampilkan judulnya.
- SafeArea memberi jarak dari area sistem. SingleChildScrollView membuat halaman bisa digulir.
- Center menaruh konten di tengah. ConstrainedBox membatasi lebar halaman dan memberi tinggi minimum pada kartu tombol.
- Row menyusun kartu profil ke samping, Expanded membagi lebarnya, dan Column menyusun isi kartu ke bawah. InfoCard memakai Card untuk tampilan kartu dan Text untuk label serta isinya.
- Padding memberi ruang di sekitar isi. SizedBox dipakai untuk memberi jarak dan menentukan lebar kartu tombol.
- LayoutBuilder membaca lebar yang tersedia. Saya memakai MediaQuery untuk membaca skala teks dan Wrap untuk memindahkan kartu ke baris berikutnya saat ruangnya kurang.
- ItemCard menyusun tombol aksi. Material memberi warna latar, Icon menampilkan simbol, dan InkWell menangani ketukan.
- SnackBar menampilkan pesan sementara lewat ScaffoldMessenger. Saya juga memakai Theme untuk mengambil warna AppBar dan gaya teks sambutan.

3. MaterialApp menyediakan pengaturan bersama seperti tema dan navigasi. Di proyek saya, home diisi dengan MyHomePage dan temanya dipakai, misalnya, untuk warna AppBar. Waktu saya perlu memberi warna berbeda pada ketiga tombol, saya menyimpan warnanya di masing-masing item. Dari situ saya jadi lebih paham bahwa tema bisa dipakai bersama, sementara tiap kartu juga bisa punya pengaturannya sendiri. MaterialApp biasanya ditaruh dekat bagian atas supaya widget halaman di bawahnya bisa memakai pengaturan yang sama. Dokumentasi MaterialApp

4. Saya pakai StatelessWidget ketika tampilan bisa dibentuk dari data yang diterima, seperti nama, ikon, dan warna pada ItemCard. Kartu ini bisa ditekan karena onTap meminta ScaffoldMessenger menampilkan pesan. Kartunya sendiri tidak perlu menyimpan perubahan data. StatelessWidget juga tetap bisa dibangun ulang, misalnya saat tema berubah.
Saya akan pakai StatefulWidget kalau ada nilai yang perlu disimpan dan berubah selama widget dipakai. Misalnya, kalau nanti ada form Tambah Proyek, saya bisa menyimpan status isSaving di objek State dan memakai setState() supaya tombol menampilkan “Menyimpan…” saat proses simpan berjalan.

5. BuildContext menunjukkan posisi widget di dalam widget tree. Di build(), posisi ini membantu Flutter mencari informasi dari widget yang ada di atasnya. Contohnya, saya pakai Theme.of(context) untuk mengambil tema halaman. Waktu memperbaiki kartu yang meluber, saya juga pakai MediaQuery.textScalerOf(context) untuk membaca skala teks. Nilai itu saya gunakan bersama lebar dari LayoutBuilder untuk menentukan berapa kartu yang muat per baris. Dokumentasi BuildContext

6. Hot reload berguna untuk perubahan tampilan seperti padding atau warna kartu. Flutter membangun ulang tampilan sambil mempertahankan state, tanpa menjalankan ulang main() dan initState(). Kalau saya mengubah logika awal di salah satu metode itu, saya perlu hot restart supaya bagian Flutter mulai lagi dengan state baru.
Kalau yang berubah adalah kode native Android, misalnya Kotlin, saya perlu full restart dengan menghentikan aplikasi dan menjalankannya lagi agar bagian Android ikut dibangun ulang. Waktu ada masalah SDK saat setup kemarin, yang perlu dicek juga hasil build Android setelah komponennya terpasang.

#### AI disclosure Tugas 7

Saya menggunakan OpenAI Codex untuk membantu memahami rubrik dan beberapa konsep Flutter yang masih baru buat saya. Saya minta penjelasan satu per satu, misalnya bagaimana setiap tombol bisa punya warna berbeda dan kenapa isi kartu meluber saat ukuran teks diperbesar. Saya lebih mudah mengerti kalau penjelasannya langsung memakai contoh dari menu.dart.

### Tugas 8

1. Navigator.push() menambahkan halaman baru ke atas halaman yang sedang dibuka, Navigator.pushReplacement() mengganti halaman aktif, dan Navigator.pop() menutup entri teratas. Di proyek saya, kartu Tambah Edukasi memakai push(), sehingga halaman utama masih ada di bawah formulir dan bisa dibuka kembali dengan tombol kembali. Saat memilih Home dari drawer, aplikasi menutup drawer terlebih dahulu. Kalau halaman utama masih ada, aplikasi kembali ke sana dengan popUntil(). Kalau formulir sudah menggantikan halaman utama saat dibuka lewat drawer, aplikasi menampilkan MyHomePage dengan pushReplacement(). Dari kedua alur ini, saya jadi lebih mudah memahami bahwa cara membuka halaman juga menentukan cara kembali.

2. Di Tugas 7, saya memakai Scaffold sebagai kerangka halaman utama. Pola yang sama saya pakai untuk formulir Edukasi. AppBar menampilkan judul dan tombol menu, sedangkan LeftDrawer menyediakan pilihan navigasi yang sama di kedua halaman. Contohnya, latar kedua AppBar memakai warna primary, sementara judul dan ikon memakai onPrimary dari tema aplikasi. Bagian ini membantu saya memahami bagaimana satu tema dan komponen yang dipakai bersama bisa menjaga tampilan tetap konsisten di beberapa halaman.

3. Saya memilih Column karena isian Edukasi lebih mudah diikuti dari atas ke bawah, mulai dari nama institusi hingga tahun pendidikan. Padding memberi jarak dari tepi layar dan SizedBox memberi jarak antarinput. Bagian yang paling terasa manfaatnya adalah SingleChildScrollView. Saat keyboard terbuka, ruang yang tersedia jadi lebih sedikit, tetapi pengguna masih bisa menggulir sampai tombol Simpan. Dari sini saya belajar bahwa menata formulir juga berarti memastikan setiap input dan tombolnya bisa dijangkau saat ukuran layar berubah.

4. GlobalKey<FormState> dipakai untuk mengakses state formulir ketika pengguna menekan Simpan. Setelah itu, validate() menjalankan validator pada setiap kolom yang tampil. Kalau ada nilai yang salah, pesannya muncul di kolom terkait dan ringkasan baru bisa tampil setelah semua isian valid. Contohnya, tahun selesai 2024 ditolak jika tahun masuknya 2025. Aturan ini pernah saya pakai pada Edukasi di Django, jadi saya lebih mudah memahami penerapannya di Flutter. Keyboard angka memang membantu saat mengisi tahun, tetapi urutan kedua tahun tetap harus diperiksa oleh validator.

#### Pengujian Tugas 8

- Buka **Tambah Edukasi** dari kartu dan **Add Education** dari drawer. Coba tombol kembali perangkat dari jalur kartu dan opsi **Home** dari halaman formulir saat memakai Chrome.
- Masukkan spasi untuk nama institusi atau tahun selesai sebelum tahun masuk, lalu tekan **Simpan**. Pesan kesalahan muncul pada kolom terkait.
- Setelah isian diperbaiki, **Simpan** membuka ringkasan semua isian. Tekan **Tutup** untuk kembali ke formulir dengan isian masih tersedia. Saat **Masih menempuh pendidikan** aktif, kolom tahun selesai tersembunyi dan ringkasan menampilkan **Belum selesai**.
- Ulangi pada layar sempit. Widget test mensimulasikan layar 320 piksel dan ruang papan ketik untuk memeriksa jangkauan tombol **Simpan**.

#### AI disclosure Tugas 8

Saya mengerjakan kode formulir, navigasi, dan widget test sendiri. Saya menggunakan OpenAI Codex hanya untuk menjelaskan dan memeriksa. Saya memintanya membantu memahami rubrik dan struktur proyek serta model Edukasi Django, menjelaskan bagian yang belum saya mengerti, dan memeriksa hasil kerja saya per poin checklisat sebelum saya commit. Commit dan push saya lakukan sendiri.

Keterbatasan dan perbaikan

Saat menempelkan draf awal, saya sempat menyimpan formulir langsung di lib/, lalu melihat error import di editor. Setelah saya laporkan, Codex membantu mengidentifikasi penyebabnya. Saya sendiri yang memindahkan formulir ke lib/screens/ dan memulihkan konfigurasi paket Flutter. Saat audit, Codex membantu menemukan salinan duplikat yang tersisa, dan saya menghapusnya sebelum commit navigasi. Kode saya periksa dengan flutter analyze dan widget test di Flutter serta Chrome, dan Codex membantu meninjau hasilnya. Pengujian papan ketik memakai simulasi ukuran layar dan ruang papan ketik.

### Assignment 9

1. Saya pakai model Education supaya widget cukup mengurus isian form. Model yang menyiapkan JSON untuk dikirim. Dengan @JsonSerializable(fieldRename: FieldRename.snake), yearStarted di Dart berubah jadi year_started di JSON. Kalau saya bikin map sendiri dan kirim yearStarted, Django bisa menolak data dengan status 400 karena menganggap tahun masuk belum dikirim. @JsonKey(includeToJson: false) bikin id hanya dibaca dari respons. Saat menambah data, Django yang menentukan id baru.

2. Di Daftar Edukasi, saya buat Future di initState() dan pakai Future yang sama di FutureBuilder. Kalau GET ditaruh di build(), request bisa terkirim lagi setiap kali tampilan dibangun ulang. Daftar baru dimuat ulang saat saya menekan Retry atau menarik layar untuk refresh. [Dokumentasi FutureBuilder](https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html)

   ApiException menyimpan status HTTP saat request gagal. Di daftar, FutureBuilder bisa membedakan data kosong dan error yang perlu tombol Retry. Di form, status 401 dipakai untuk menghapus sesi dan meminta login ulang. Kalau ApiClient cuma mengembalikan null, status itu hilang.

3. Di web, browser mengirim cookie sessionid setelah login. SessionAuthentication memakai sesi itu untuk mengenali pengguna. Saat form web mengirim POST, Django juga memeriksa token CSRF. Flutter pakai TokenAuthentication karena aplikasi bisa membawa token langsung di request. Token dari login disimpan di AuthState, lalu ApiClient mengirimnya lewat header Authorization saat menyimpan Edukasi. SessionAuthentication tetap aktif karena halaman web Django masih memakai sesi dari browser. [Tutorial 10 PBP](https://pbp.cs.ui.ac.id/tutorial/tutorial-10.html)

4. Job build memakai very_good_workflows untuk memasang dependensi dan menjalankan build_runner. Setelah itu, CI mengecek format Dart, menjalankan flutter analyze, dan menjalankan tes beserta coverage. Ambang coverage diatur ke 0% dan file hasil generator dikecualikan dari hitungannya. [Workflow Very Good](https://github.com/VeryGoodOpenSource/very_good_workflows/blob/v2/.github/workflows/flutter_package.yml)

   Job build_apk baru jalan setelah build lulus. Tugasnya membuat APK release dan mengunggahnya sebagai app-release-apk. Saya bisa lihat bedanya di Actions waktu tes Dart sudah lulus dan Gradle masih gagal membuat APK. [Run GitHub Actions](https://github.com/callystaarviana-coder/myportofolio_mobile/actions/runs/46452222638)

   File \*.g.dart masuk .gitignore karena bisa dibuat ulang dari model. Kalau file itu ikut di-commit, isinya bisa ketinggalan saat model berubah. Kedua job menjalankan build_runner supaya file serializer tersedia waktu dipakai untuk analisis, tes, dan build APK.

#### AI disclosure Tugas 9

Saya pakai OpenAI Codex untuk bantu menjelaskan materi mengerjakan Tugas 9.  Codex membantu menjelaskan materi dan cara membuat model JSON, menghubungkan API Edukasi di Django ke Flutter, membuat layar daftar dan detail, menghubungkan form ke API dengan token, dan menulis tesnya. 

Saya menentukan urutan pengerjaan dan melakukan commit serta push sendiri.  Setelah perbaikannya saya push, run GitHub dicek lagi sampai kedua job lulus dan artefak APK muncul. Saat dicek, endpoint PWS mengembalikan 404, jadi README juga menjelaskan cara menguji aplikasi dengan Django lokal.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## 
