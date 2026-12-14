# BukuQu 3010

Aplikasi katalog buku berbasis Flutter untuk Proyek Akhir **Aplikasi Mobile (DIF61144)** dan **Praktikum Aplikasi Mobile (DIF61145)**, Departemen Informatika, Universitas Andalas.

| | |
|---|---|
| Nama | Dede Bintang Gafendi |
| NIM | 2411533010 |
| applicationId | `dev.appmob.dede.bukuqu_3010` |
| Nama di launcher | BukuQu 3010 |
| Versi | 1.0.0 |

## Fitur

- Login, daftar, dan keluar dengan **Firebase Authentication** (email/password). Beranda hanya dapat dibuka setelah login (`AuthGate` + `authStateChanges`).
- Daftar buku dari **Open Library API** dengan pencarian, tampilan list atau grid, serta keadaan loading, data, kosong, dan error dengan tombol *Coba lagi*.
- Halaman detail buku dengan deskripsi (endpoint kedua) dan animasi **Hero** pada sampul.
- Daftar **Ingin Dibaca** yang disimpan di **SQLite** (sqflite), dengan geser untuk menghapus.
- Pengaturan **mode gelap** dan **tampilan grid** yang disimpan dengan **shared_preferences**.
- State bersama dengan **Provider** (`ReadingListProvider`, `SettingsProvider`).

## REST API

Sumber data: [Open Library](https://openlibrary.org/developers/api) (gratis, tanpa API key).

| Endpoint | Kegunaan |
|---|---|
| `GET https://openlibrary.org/search.json?q=subject:fiction&limit=20&fields=...` | Daftar buku dan pencarian |
| `GET https://openlibrary.org/works/{id}.json` | Deskripsi buku di halaman detail |
| `https://covers.openlibrary.org/b/id/{cover_i}-{S\|M\|L}.jpg` | Gambar sampul |

Contoh satu item di array `docs`:

```json
{
  "key": "/works/OL82563W",
  "title": "Harry Potter and the Philosopher's Stone",
  "author_name": ["J. K. Rowling"],
  "first_publish_year": 1997,
  "cover_i": 10521270,
  "edition_count": 350
}
```

## Penyimpanan lokal

**SQLite** — file `bukuqu.db`, tabel `reading_list`:

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT PRIMARY KEY | id karya Open Library, misalnya `OL82563W` |
| `title` | TEXT NOT NULL | judul buku |
| `data` | TEXT NOT NULL | data buku lengkap dalam JSON (`Book.toJson`) |
| `saved_at` | INTEGER NOT NULL | waktu disimpan (milidetik) |

**shared_preferences** — key `is_dark` (bool, mode gelap) dan `is_grid` (bool, tampilan grid).

## Struktur folder

```
lib/
├── main.dart                 Firebase.initializeApp, MultiProvider, tema, AuthGate
├── firebase_options.dart     konfigurasi Firebase (Android)
├── models/                   Book, SavedBook
├── services/                 BookService (HTTP), AuthService (Firebase), ReadingListDatabase (SQLite)
├── providers/                ReadingListProvider, SettingsProvider
├── pages/                    AuthGate, LoginPage, HomePage, DetailPage, ReadingListPage, SettingsPage
└── widgets/                  BookTile, BookGridCard, BookCover, BookHero, BookmarkIcon, ErrorView, dll.
test/                         unit test dan widget test (14 test)
```

## Menjalankan

```bash
flutter pub get
flutter analyze
flutter test
flutter run          # HP atau emulator Android (bukan Chrome)
```

## Build APK rilis

1. Buat keystore sendiri dengan `keytool` (lihat Modul 10 Langkah C.4).
2. Buat `android/key.properties` berisi `storePassword`, `keyPassword`, `keyAlias`, dan `storeFile`. File ini dan file `.jks` **tidak di-commit**.
3. Jalankan:

```bash
flutter build apk --release --split-per-abi
```

Hasil: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`.

## Sumber kode

Sebagian besar kode diadaptasi dari project ResepKu pada Modul Praktikum 6–10. Setiap file mencantumkan asalnya di komentar (misalnya `// Sumber: Modul 9 Langkah B.4`). Bagian yang tidak berasal dari modul (BookService untuk Open Library, pencarian, halaman detail, dan model Book) dibuat dengan bantuan AI (Claude) dan dicatat di laporan.
