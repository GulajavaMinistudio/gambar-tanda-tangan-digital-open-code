# PRD: Migrasi Aplikasi Tanda Tangan Digital ke Flutter Android

## 1. Product overview

### 1.1 Document title and version

- PRD: Migrasi Aplikasi Tanda Tangan Digital ke Flutter Android
- Version: 0.3-draft-review

### 1.2 Product summary

Produk ini adalah aplikasi utilitas offline untuk membuat gambar tanda tangan
secara langsung di perangkat Android melalui sentuhan jari di layar, lalu
menyimpannya ke koleksi gambar publik perangkat dalam format JPG atau PNG.
Aplikasi tidak mengelola akun, tidak terhubung ke backend, dan tidak ditujukan
untuk use case legal e-signature.

Tujuan migrasi adalah memindahkan aplikasi dari Android native berbasis Kotlin
ke Flutter Android dengan menjaga seluruh fitur inti existing yang bernilai bagi
pengguna. Versi Flutter diharapkan tidak hanya mencapai parity fitur, tetapi
juga memberi perbaikan pada pengalaman pengguna, maintainability, dan
kompatibilitas Android modern, terutama pada area canvas, flow permission, dan
penyimpanan hasil.

Parity perilaku pengguna bersifat wajib, sedangkan exact visual parity tidak
menjadi target wajib pada v1 selama pengalaman inti tetap setara atau lebih
baik.

## 2. Goals

### 2.1 Business goals

- Menjadikan Flutter Android sebagai fondasi baru yang lebih mudah dirawat
  dibanding aplikasi Android native berbasis Kotlin yang existing.
- Mempertahankan nilai produk existing sehingga pengguna lama tidak kehilangan
  flow utama yang sudah dikenal.
- Mengurangi risiko teknis dari ketergantungan pada pola Android lama,
  khususnya di area UI binding, permission, dan media storage.
- Menyiapkan dokumen requirements yang cukup jelas untuk diturunkan ke fase
  specification dan planning tanpa menambah ambiguitas bisnis.

### 2.2 User goals

- Pengguna dapat membuat tanda tangan digital dengan cepat langsung dari ponsel.
- Pengguna dapat mengganti warna tanda tangan sesuai kebutuhan.
- Pengguna dapat menghapus goresan dan mengulang proses dengan mudah.
- Pengguna dapat menyimpan hasil tanda tangan sebagai gambar yang bisa dipakai
  ulang pada kebutuhan administratif atau dokumen.
- Pengguna dapat menggunakan aplikasi tanpa akun dan tanpa koneksi internet
  untuk fungsi utama.

### 2.3 Non-goals (Out of Scope)

- Akun pengguna, login, atau sinkronisasi cloud.
- Workflow dokumen, template dokumen, atau proses persetujuan formal.
- Tanda tangan elektronik tersertifikasi atau fitur legal signing.
- Fitur kolaborasi atau multi-user.
- Target iOS pada fase awal migrasi.
- Fitur koleksi lintas perangkat atau penyimpanan riwayat berbasis server.

## 3. User personas

### 3.1 Key user types

- Pengguna administrasi mobile.
- Pemilik usaha kecil atau profesional mandiri.
- Pengguna umum yang memerlukan hasil tanda tangan cepat dan sederhana.

### 3.2 Basic persona details

- **Operator Administratif Mobile**: Membutuhkan cara praktis untuk membuat
  tanda tangan gambar dari perangkat Android tanpa membuka editor gambar lain.
- **Pemilik Usaha atau Profesional Mandiri**: Membutuhkan hasil tanda tangan
  yang bisa segera dipakai ulang untuk dokumen, form, atau kebutuhan kirim
  file.
- **Pengguna Kasual**: Menginginkan aplikasi ringan, sederhana, dan bisa dipakai
  sepenuhnya secara offline tanpa konfigurasi rumit.

### 3.3 Role-based access

- **Pengguna aplikasi**: Seluruh fitur inti tersedia untuk satu peran pengguna.
  Tidak ada pemisahan role admin, editor, atau reviewer pada v1.

## 4. Functional requirements

- **Startup and navigation** (Priority: P0): Aplikasi harus menampilkan splash
  singkat saat dibuka dan mengarahkan pengguna ke menu utama secara konsisten.
- **Main menu access** (Priority: P0): Menu utama harus menyediakan akses jelas
  ke workspace tanda tangan, bantuan, dan informasi versi aplikasi.
- **Signature workspace** (Priority: P0): Aplikasi harus menyediakan area canvas
  sentuh untuk menggambar tanda tangan, lengkap dengan state kosong dan state
  setelah ada goresan.
- **Empty-state handling** (Priority: P0): Saat belum ada goresan, placeholder
  harus terlihat dan aksi simpan tidak boleh aktif.
- **Color selection** (Priority: P1): Pengguna harus dapat memilih warna tinta
  dari daftar warna preset yang disediakan aplikasi.
- **Canvas reset** (Priority: P0): Pengguna harus dapat menghapus seluruh isi
  canvas dan kembali ke kondisi kosong tanpa harus keluar dari halaman.
- **Save flow and validation** (Priority: P0): Pengguna harus dapat membuka form
  simpan, mengisi nama file, melihat format default JPG, memilih format output,
  dan menerima validasi bila input tidak lengkap.
- **JPG export** (Priority: P0): Aplikasi harus dapat menyimpan hasil dalam
  format JPG dengan latar putih.
- **PNG export** (Priority: P0): Aplikasi harus dapat menyimpan hasil dalam
  format PNG dengan latar transparan.
- **Device storage integration** (Priority: P0): Hasil simpan harus tersedia di
  koleksi gambar publik perangkat yang dapat diakses pengguna dan dapat muncul
  pada aplikasi galeri yang kompatibel sesuai perilaku Android modern.
- **Permission handling** (Priority: P0): Aplikasi harus menangani izin akses
  media atau penyimpanan secara jelas sebelum proses simpan dilakukan.
- **Save confirmation and error feedback** (Priority: P0): Setelah proses
  simpan, aplikasi harus memberi umpan balik yang jelas baik saat berhasil
  maupun saat gagal, tanpa menghilangkan hasil gambar pengguna secara tiba-tiba.
- **Help and about surfaces** (Priority: P2): Aplikasi harus tetap menyediakan
  bantuan penggunaan dan informasi tentang atau versi aplikasi.
- **Minimal telemetry** (Priority: P2): Telemetry bersifat opsional untuk v1.
  Jika diaktifkan, aplikasi harus mendukung event minimal untuk pembukaan
  aplikasi dan simpan hasil.

## 5. User experience

### 5.1 Entry points & first-time user flow

- Pengguna membuka aplikasi dari launcher Android.
- Splash tampil singkat untuk transisi awal.
- Pengguna tiba di menu utama tanpa perlu onboarding wajib.
- Pengguna memilih menu buat tanda tangan sebagai entry point utama.
- Jika pengguna mencoba menyimpan hasil dan Android memerlukan izin, aplikasi
  menampilkan flow permission yang relevan.

### 5.2 Core experience

- **Masuk ke workspace**: Pengguna membuka halaman tanda tangan dari menu utama.
  Ini menjaga alur utama tetap singkat dan mudah dipahami.
- **Menggambar tanda tangan**: Pengguna menggambar dengan sentuhan jari di area
  canvas. Ini adalah inti value proposition produk.
- **Mengatur hasil gambar**: Pengguna dapat mengganti warna atau menghapus
  canvas sebelum menyimpan. Ini membantu pengguna mengoreksi hasil tanpa
  memulai ulang dari awal.
- **Menyimpan hasil**: Pengguna memasukkan nama file, melihat default format
  JPG, dan dapat memilih format JPG atau PNG. Ini memastikan output sesuai
  kebutuhan penggunaan lanjutan.
- **Mengakses hasil**: Pengguna mengandalkan hasil simpan yang muncul di lokasi
  koleksi gambar publik perangkat sehingga file mudah digunakan kembali.

### 5.3 Advanced features & edge cases

- Jika canvas masih kosong, aksi simpan harus tetap nonaktif.
- Jika nama file kosong, aplikasi harus menolak simpan dan menampilkan pesan
  yang jelas.
- Jika pengguna memilih JPG, hasil harus memiliki latar putih.
- Jika pengguna memilih PNG, hasil harus mempertahankan transparansi.
- Jika izin media ditolak, aplikasi harus memberikan feedback yang mudah
  dipahami dan tidak diam tanpa penjelasan.
- Jika proses simpan gagal karena masalah non-permission, aplikasi harus
  menampilkan pesan gagal yang jelas dan tetap mempertahankan isi canvas agar
  pengguna dapat mencoba lagi.
- Jika pengguna ingin mengetahui cara pakai aplikasi, bantuan harus tersedia
  dari menu utama tanpa mengganggu flow utama.

### 5.4 UI/UX highlights

- Flow utama tetap ringkas: buka aplikasi, masuk workspace, gambar, simpan.
- State kosong dan state terisi harus terlihat berbeda dengan jelas.
- Tombol aksi inti harus mudah ditemukan dan konsisten.
- Form simpan harus sederhana dan tidak memerlukan lebih dari input nama file
  dan pilihan format.
- Pesan sukses dan pesan gagal harus langsung memberi konteks tindakan yang baru
  saja dilakukan pengguna.
- Pengalaman menggambar harus terasa lancar dan natural pada perangkat Android.

## 6. Narrative

Pengguna membuka aplikasi saat membutuhkan tanda tangan digital secara cepat.
Tanpa login atau konfigurasi rumit, ia langsung masuk ke menu utama, membuka
halaman tanda tangan, menggambar di canvas, lalu menyimpan hasil ke perangkat
sebagai JPG atau PNG. Seluruh pengalaman dirancang agar tetap ringan, offline,
dan mudah dipahami, sehingga aplikasi bisa dipakai sebagai alat utilitas harian
untuk membuat aset tanda tangan gambar kapan pun diperlukan.

## 7. Success metrics

### 7.1 User-centric metrics

- Minimal 90 persen partisipan UAT internal dapat menyelesaikan flow dari menu
  utama sampai hasil tersimpan tanpa bantuan tambahan.
- Median waktu dari membuka workspace sampai hasil tersimpan tidak lebih dari
  2 menit pada usability test internal.
- Minimal 95 persen skenario penggunaan utama pada UAT dinilai setara atau
  lebih baik dibanding aplikasi Kotlin existing.
- Minimal 95 persen partisipan UAT dapat menemukan file hasil simpan di koleksi
  gambar publik perangkat referensi tanpa bantuan tambahan.

### 7.2 Business metrics

- 100 persen requirement P0 pada PRD ini tersedia sebelum sign-off rilis
  Android Flutter.
- 100 persen requirement P1 yang disepakati untuk v1 selesai sebelum transisi
  ke fase hardening QA.
- Versi Kotlin existing dapat masuk mode maintenance-only setelah rilis Flutter
  Android mencapai sign-off parity dari tim internal.

### 7.3 Technical metrics

- Waktu startup sampai menu utama tidak lebih dari 3 detik pada perangkat
  referensi kelas menengah.
- Tingkat keberhasilan simpan hasil pada pengujian internal minimal 95 persen
  di seluruh skenario P0.
- Waktu ekspor hasil normal tidak lebih dari 5 detik untuk ukuran canvas
  standar pada perangkat referensi.
- Hasil gambar yang berhasil disimpan dapat terdeteksi pada koleksi gambar
  publik perangkat referensi paling lambat 10 detik setelah simpan berhasil.

## 8. Technical considerations

### 8.1 Integration points

- Integrasi dengan permission model Android untuk akses media atau penyimpanan.
- Integrasi penyimpanan hasil gambar ke koleksi gambar publik perangkat yang
  dapat tampil pada aplikasi galeri kompatibel.
- Integrasi rasterization atau image export untuk output JPG dan PNG.
- Integrasi telemetry minimal untuk event `app_open` dan `save_signature` bila
  telemetry diaktifkan pada v1.

### 8.2 Data storage & privacy

- Hasil tanda tangan disimpan secara lokal di perangkat pengguna.
- Aplikasi tidak menyimpan akun pengguna, profil pengguna, atau data cloud.
- Telemetry, bila diaktifkan, harus seminimal mungkin, bersifat opsional, dan
  tidak boleh mengirim isi gambar tanda tangan pengguna.
- Dokumen atau gambar yang dibuat pengguna diperlakukan sebagai data lokal yang
  berada di kontrol perangkat pengguna.

### 8.3 Scalability & performance targets

- Fokus fase awal hanya pada Android dan satu peran pengguna.
- Aplikasi harus tetap responsif saat menggambar pada perangkat Android modern
  kelas menengah.
- Flow simpan dirancang untuk file tunggal per aksi, bukan batch export.
- Arsitektur target harus cukup modular agar fase berikutnya dapat menambah
  fitur tanpa membawa kompleksitas implementasi Kotlin lama.

### 8.4 Potential technical challenges

- Menjaga parity perilaku simpan pada Android modern dibanding aplikasi Android
  native berbasis Kotlin yang masih membawa pendekatan storage lama.
- Menjaga hasil PNG tetap transparan dan hasil JPG tetap berlatar putih.
- Menjaga kualitas dan kelancaran canvas saat dirender di Flutter.
- Memastikan hasil simpan benar-benar terlihat dan dapat diakses pengguna dari
  koleksi gambar publik perangkat yang tepat.
- Menangani kegagalan simpan secara aman tanpa menghapus hasil tanda tangan yang
  masih ada di canvas.

## 9. Milestones & sequencing

### 9.1 Project estimate

- Medium: 4 sampai 6 minggu dari PRD sign-off hingga Android build siap UAT.

### 9.2 Team size & composition

- Team size: 3 sampai 4 orang, terdiri dari Product/PM, Specification Architect
  atau Tech Lead, Flutter Developer, dan QA.

### 9.3 Suggested phases

- **Phase 1**: Finalisasi PRD dan scope sign-off (3 sampai 5 hari). Deliverable:
  PRD final, daftar requirement P0 dan P1, serta keputusan scope improvement.
- **Phase 2**: Technical specification dan parity mapping (4 sampai 5 hari).
  Deliverable: spec teknis, parity checklist, dan rancangan flow Android modern.
- **Phase 3**: Flutter implementation untuk fitur P0 dan P1 (2 sampai 3
  minggu). Deliverable: build Flutter Android dengan flow utama berfungsi
  end-to-end.
- **Phase 4**: QA, UAT, dan release hardening (1 sampai 2 minggu). Deliverable:
  test report, bug fixes, dan sign-off readiness.

## 10. User stories

### 10.1 Membuka aplikasi dan mencapai menu utama

- **ID**: TTD-001
- **Description**: Sebagai pengguna, saya ingin aplikasi terbuka dan membawa
  saya ke menu utama agar saya dapat segera memulai pembuatan tanda tangan.
- **Acceptance criteria**:
  - Splash tampil singkat saat aplikasi dibuka.
  - Pengguna diarahkan ke menu utama tanpa interaksi tambahan.
  - Alur startup konsisten pada pembukaan aplikasi normal.

### 10.2 Masuk ke workspace tanda tangan

- **ID**: TTD-002
- **Description**: Sebagai pengguna, saya ingin masuk ke halaman pembuatan
  tanda tangan dari menu utama agar saya bisa segera mulai menggambar.
- **Acceptance criteria**:
  - Menu utama menampilkan entry point buat tanda tangan.
  - Pengguna dapat membuka workspace dari menu utama.
  - Navigasi ke workspace tidak memerlukan langkah tambahan yang tidak relevan.

### 10.3 Menggambar tanda tangan pada canvas

- **ID**: TTD-003
- **Description**: Sebagai pengguna, saya ingin menggambar tanda tangan dengan
  sentuhan jari agar saya dapat membuat representasi tanda tangan saya sendiri.
- **Acceptance criteria**:
  - Workspace menyediakan canvas sentuh untuk menggambar.
  - Saat belum ada goresan, placeholder terlihat jelas.
  - Setelah goresan pertama dibuat, placeholder hilang.
  - Setelah ada goresan, aksi simpan dan hapus menjadi tersedia.

### 10.4 Mengganti warna tinta

- **ID**: TTD-004
- **Description**: Sebagai pengguna, saya ingin memilih warna tinta agar hasil
  tanda tangan sesuai kebutuhan visual saya.
- **Acceptance criteria**:
  - Pengguna dapat membuka daftar warna preset.
  - Pengguna dapat memilih satu warna dari daftar tersebut.
  - Goresan berikutnya menggunakan warna yang dipilih.

### 10.5 Menghapus isi canvas

- **ID**: TTD-005
- **Description**: Sebagai pengguna, saya ingin menghapus isi canvas agar saya
  dapat mengulang tanda tangan tanpa keluar dari halaman.
- **Acceptance criteria**:
  - Aksi hapus tersedia setelah ada goresan.
  - Saat aksi hapus dijalankan, seluruh goresan pada canvas dibersihkan.
  - Setelah dibersihkan, halaman kembali ke state kosong.

### 10.6 Menyimpan hasil dengan nama file valid

- **ID**: TTD-006
- **Description**: Sebagai pengguna, saya ingin memberi nama file saat
  menyimpan agar hasil tanda tangan mudah dikenali di perangkat saya.
- **Acceptance criteria**:
  - Pengguna dapat membuka form simpan dari workspace.
  - Form simpan menyediakan input nama file.
  - Form simpan menampilkan JPG sebagai pilihan default.
  - Jika nama file kosong, simpan ditolak dan pesan validasi ditampilkan.
  - Jika nama file valid, pengguna dapat melanjutkan proses simpan.

### 10.7 Menyimpan hasil dalam format JPG

- **ID**: TTD-007
- **Description**: Sebagai pengguna, saya ingin menyimpan hasil sebagai JPG
  agar saya memiliki file gambar yang umum dipakai dengan latar putih.
- **Acceptance criteria**:
  - Form simpan menyediakan opsi format JPG.
  - Saat JPG dipilih, hasil tersimpan dengan latar putih.
  - File hasil dapat diakses pengguna dari koleksi gambar publik perangkat.

### 10.8 Menyimpan hasil dalam format PNG

- **ID**: TTD-008
- **Description**: Sebagai pengguna, saya ingin menyimpan hasil sebagai PNG
  agar saya mendapatkan file dengan dukungan latar transparan.
- **Acceptance criteria**:
  - Form simpan menyediakan opsi format PNG.
  - Saat PNG dipilih, hasil mempertahankan transparansi.
  - File hasil dapat diakses pengguna dari koleksi gambar publik perangkat.

### 10.9 Menangani permission saat menyimpan hasil

- **ID**: TTD-009
- **Description**: Sebagai pengguna, saya ingin aplikasi menjelaskan kebutuhan
  izin akses media agar proses simpan tidak membingungkan.
- **Acceptance criteria**:
  - Aplikasi memicu flow izin saat dibutuhkan oleh Android.
  - Jika izin diberikan, proses simpan dapat dilanjutkan.
  - Jika izin ditolak, aplikasi menampilkan feedback yang jelas.
  - Jika izin ditolak permanen, aplikasi memberi arahan yang jelas untuk membuka
    setelan aplikasi.
  - Jika izin tidak tersedia, aplikasi tidak gagal diam tanpa penjelasan.

### 10.10 Mendapatkan konfirmasi setelah simpan berhasil

- **ID**: TTD-010
- **Description**: Sebagai pengguna, saya ingin mendapat konfirmasi yang jelas
  setelah simpan berhasil agar saya yakin file sudah tersimpan dan siap
  digunakan kembali.
- **Acceptance criteria**:
  - Setelah simpan berhasil, aplikasi menampilkan konfirmasi sukses yang jelas.
  - Konfirmasi sukses menyebutkan nama file atau format hasil yang baru
    disimpan.
  - File hasil dapat ditemukan pengguna di koleksi gambar publik perangkat.

### 10.11 Menangani kegagalan simpan non-permission

- **ID**: TTD-011
- **Description**: Sebagai pengguna, saya ingin mendapat pesan gagal yang jelas
  bila proses simpan tidak berhasil agar saya dapat mencoba kembali tanpa
  kehilangan hasil gambar.
- **Acceptance criteria**:
  - Jika proses simpan gagal karena masalah non-permission, aplikasi
    menampilkan pesan gagal yang jelas.
  - Saat simpan gagal, isi canvas tetap dipertahankan.
  - Pengguna tetap dapat mencoba simpan ulang setelah kegagalan.

### 10.12 Mengakses bantuan penggunaan

- **ID**: TTD-012
- **Description**: Sebagai pengguna, saya ingin melihat bantuan penggunaan agar
  saya memahami cara memakai aplikasi tanpa harus menebak flow-nya.
- **Acceptance criteria**:
  - Menu utama menyediakan akses ke bantuan.
  - Bantuan dapat dibuka tanpa mengganggu data utama aplikasi.
  - Bantuan menampilkan panduan ringkas penggunaan fitur inti.

### 10.13 Mengakses informasi tentang aplikasi

- **ID**: TTD-013
- **Description**: Sebagai pengguna, saya ingin melihat informasi versi atau
  tentang aplikasi agar saya mengetahui identitas aplikasi yang saya gunakan.
- **Acceptance criteria**:
  - Menu utama menyediakan akses ke tentang atau versi aplikasi.
  - Informasi tentang aplikasi dapat dibuka dari menu utama.
  - Informasi tersebut menampilkan identitas aplikasi secara jelas.

### 10.14 Telemetry minimal untuk event inti

- **ID**: TTD-014
- **Description**: Sebagai pemilik produk, saya ingin event inti aplikasi tetap
  tersedia agar tim dapat memverifikasi perilaku dasar aplikasi setelah migrasi.
- **Acceptance criteria**:
  - Event `app_open` tersedia bila telemetry diaktifkan.
  - Event `save_signature` tersedia bila telemetry diaktifkan.
  - Implementasi telemetry tidak mengubah fungsi utama aplikasi saat telemetry
    dimatikan.
