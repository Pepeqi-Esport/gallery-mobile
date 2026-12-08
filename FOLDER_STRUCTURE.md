# Folder Structure

lib
  - api
  # Berisi tentang koneksi ke api, contoh: koneksi ke api youtube, etc
  # Penamaan selalu berikan akhiran _api. contoh: youtube_api
  # Tiap modul selalu buat file sendiri, contoh jika modul youtube maka buat file youtube_api dengan macam macam function didalamnya

  - controllers
  # Berisi tentang controller yang digunakan untuk api
  # Penamaan selalu berikan akhiran _controller. contoh: user_controller
  # Tiap modul selalu buat file sendiri, contoh jika modul user maka buat file user_controller dengan macam macam function didalamnya

  - helpers
  # Berisi tentang helper
  # Penamaan selalu berikan akhiran _helper. contoh: formatter_helper
  # Tiap modul selalu buat file sendiri, contoh jika modul user maka buat file formatter_helper dengan macam macam function didalamnya

  - locale
  # Berisi tentang translation file untuk setiap bahasa
  # Menggunakan file json. contoh: id.json, en.json, etc

  - models
  # Berisi tentang model konversi response dari api
  # Penamaan selalu berikan akhiran _model. contoh: user_model

  - providers
  # Berisi state management provider
  # Penamaan selalu berikan akhiran _provider. contoh: user_provider
  # Tiap modul selalu buat file sendiri, contoh jika modul user maka buat file user_provider dengan macam macam function didalamnya

  - utils
  # Berisi tentang util
  # Bisa juga berisi konfigurasi tambahan dari package yang digunakan
  # Selalu bungkus file nya dengan folder dulu, contoh: util spectrum, maka bungkus di dalam folder audio
  # Penamaan file langsung sesuai dengan nama modulnya. contoh: spectrum
  # Contoh lain network_runtime, maka bisa bungkus di dalam folder network

  - validations
  # Berisi tentang validation yang digunakan untuk api
  # Penamaan selalu berikan akhiran _validation. contoh: youtube_validation
  # Tiap modul selalu buat file sendiri, contoh jika modul user maka buat file youtube_validation dengan macam macam function didalamnya

  - view
      - components
      # Berisi tentang component yang digunakan di seluruh aplikasi
      # Contoh seperti button, input, dan lainnya

      - pages
      # Berisi tentang page yang digunakan di seluruh aplikasi
      # Penamaan selalu berikan akhiran _page. contoh: home_page
      # Selalu dibungkus di dalam folder yang sesuai dengan modulenya, contoh folder produk isinya page index, detail, create, edit, etc.
      # Untuk validasi view bisa lakukan dalam 1 file