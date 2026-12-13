# Afterglow (Soundtix Mobile)

Aplikasi customer Soundtix untuk memesan tiket konser. Konteks ini mencakup identitas penonton, sesi masuk, dan pemesanan tiket.

## Language

**Sign in**:
Aksi tunggal yang memulai sesi Penonton dengan memverifikasi alamat email melalui kode OTP. Akun baru dibuat otomatis pada verifikasi pertama.
_Avoid_: Login, Daftar, Registrasi, Sign up

**Akun**:
Identitas penonton Soundtix yang melekat pada alamat email, menyimpan nama tampilan, serta memiliki riwayat pemesanan dan e-tiket.
_Avoid_: User, Customer, Pengguna

**Penonton**:
Orang yang menggunakan aplikasi untuk memesan dan memiliki tiket konser.
_Avoid_: Customer, User, Pemesan

**Nama tampilan**:
Nama yang mewakili Penonton di aplikasi, opsional saat Sign in pertama dan dapat diubah kemudian di Profil.
_Avoid_: Nama lengkap, username
