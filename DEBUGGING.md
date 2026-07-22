# Dokumentasi Debugging Saving Goal

## Kasus Bug

Saat fitur Saving Goal pertama kali ditambahkan, aplikasi crash pada perangkat yang sudah pernah memakai versi lama database.

## Gejala

- Error muncul ketika membaca data saving goal.
- Pesan error terkait tabel `saving_goals` tidak ditemukan.

## Penyebab

Database lama sudah terbuat pada `version: 1`, sedangkan tabel `saving_goals` baru ditambahkan setelahnya. Tanpa migrasi, pengguna lama tidak akan otomatis mendapatkan tabel baru.

## Solusi

- Naikkan versi database menjadi `2`.
- Tambahkan handler `onUpgrade` di `openDatabase`.
- Buat tabel `saving_goals` di `onUpgrade` saat `oldVersion < 2`.

## Hasil

Fitur Saving Goal bisa berjalan baik untuk:

- instalasi baru (pakai `onCreate`)
- pengguna lama yang upgrade aplikasi (pakai `onUpgrade`)
