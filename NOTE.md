# Rules
1. Gunakan kode yang beginer / newbie friendly, jangan terlalu sulit untuk dipahami
2. Untuk conditional usahakan gunakan if else bracket, jangan gunakan ternary operator

# Folder Structure

```text
.
├── assets/
│   ├── images/                     # Berisi image untuk project (penamaan sesuai modul, contoh: logo.png)
│   └── markdown/                   # Berisi aset media yang digunakan pada markdown (image, video, dll.)
│
└── lib/
    ├── app/
    │   ├── api/                    # Koneksi ke API eksternal (akhiran _api, contoh: youtube_api)
    │   ├── helpers/                # Helper functions (akhiran _helper, contoh: formatter_helper)
    │   ├── models/                 # Menyimpan model response dari API (akhiran _model, contoh: user_model)
    │   ├── providers/                # State management (akhiran _provider, contoh: user_provider)
    │   ├── services/               # Logika bisnis utama (akhiran _service, contoh: user_service)
    │   ├── utils/                  # Utilitas & konfigurasi tambahan package (contoh: audio/spectrum, network/network_runtime)
    │   └── validations/            # Validasi input (akhiran _validation, contoh: user_validation)
    │
    ├── config/                     # Konfigurasi aplikasi seperti database, s3, dll. (contoh: database)
    │
    ├── locale/                     # File translasi multi-bahasa format JSON (contoh: id.json, en.json)
    │
    ├── shared/                     # Shared files
    │
    └── views/
        ├── components/             # Komponen UI reusable seperti button, input, dll. (contoh: button)
        ├── layouts/                # Layout aplikasi, layout utama wajib bernama main (contoh: main_layout)
        └── pages/                  # Halaman aplikasi (contoh: home_page, detail_page)
```