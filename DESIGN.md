# Kelana: arah desain

Aplikasi pendamping mobil listrik untuk pemilik mobil di Indonesia. Target: iPhone.

Arah: "jalan malam". Kelana berarti mengembara, jadi mobilnya selalu berada di jalan.

Dial: ENERGY 3 / RHYTHM 2 / MOTION 2

| Keputusan | Pilihan | Alasan |
|---|---|---|
| Tema | Gelap saja, grafit | Sering dibuka di mobil dan malam hari, dan mobil di jalan malam menjadi titik fokus |
| Aksen | Mint, satu-satunya warna aksen | Hanya untuk yang sedang aktif: tab dan pilihan terpilih, kontrol menyala, isi baterai, dan tombol coba lagi |
| Huruf | Plus Jakarta Sans | Dirancang untuk Jakarta, cocok dengan produk Indonesia, dan angkanya mudah dibaca |
| Motif | Garis marka jalan | Dipakai di wordmark, penanda tab, pengukur persentase, garis rute, riwayat servis, dan jalan di bawah mobil 3D |
| Gambar mobil | Model 3D mobil konsep tanpa merek, di Beranda dan tab Mobil | Pemilik mengenali mobilnya sebagai benda, dan statusnya terlihat di bagian yang sebenarnya: lampu menyala, kap terbuka, sein berkedip saat kunci berubah |
| Mobil saat 3D tidak tersedia | Tab Mobil memakai ilustrasi tampak atas, Beranda tanpa gambar | Semua status tetap terbaca di perangkat yang tidak bisa merender 3D |
| Sentuhan pada mobil | Geser mendatar memutar, ketuk bagian mendekatkan kamera dan membuka kontrolnya | Tiap ketukan punya tombol yang setara di bilah bagian |
| Titik fokus Beranda | Sisa jarak setinggi seperempat panggung, berdiri di belakang mobil | Pertanyaan pertama pemilik mobil listrik adalah seberapa jauh masih bisa berjalan. Satuannya di atas karena kaki angkanya tertutup mobil |
| Panggung | Selebar layar, dengan aspal basah yang memantulkan mobil dan gradasi tipis di cakrawala | Mobil terasa berada di suatu tempat, dan gradasinya memisahkan mobil dari langit |
| Isi di bawah kap | Bagasi depan berisi kotak dan kabel pengisi daya | Mobil listrik tidak punya mesin di depan. Hanya panel kap yang terangkat, lampu dan spatbor tetap di tempat |
| Titik sentuh | Lingkaran kecil yang menempel pada bagian mobil, mint saat terpilih | Menunjukkan bagian mana yang bisa diketuk |
| Letak kontrol | Selalu bersebelahan dengan mobil: di tab Mobil mobilnya menetap di atas lembar kontrol, di Beranda tombolnya tepat di bawah mobil | Hasil setiap perintah terlihat di mobil tanpa menggulir |
| Tombol cepat | Lingkaran 68, terisi mint saat menyala | Statusnya terbaca sekilas. Hanya tiga kontrol ini yang bulat besar |
| Lembar di tab Mobil | Satu permukaan dengan garis pemisah, tanpa kartu | Isinya satu daftar tentang satu mobil |
| Getaran | Saat memilih bagian, dan saat mobil mengonfirmasi perintah | Hasil perintah terasa tanpa melihat layar |
| Permukaan | Solid, tanpa blur dan glow. Cahaya hanya dari lampu mobil yang menyala | Kontras teks tetap terjamin, dan cahayanya berarti lampu hidup |
| Radius | 12 kontrol, 20 kartu, 28 navbar dan lembar | Makin besar wadahnya, makin besar radiusnya |
| Gerak | 220 ms, hanya saat status berubah: data selesai dimuat, tab berpindah, atau kontrol dikonfirmasi | Menunjukkan perpindahan, dan mati saat Reduce Motion aktif |
| Gerak mobil 3D | Mobil melaju masuk 2,6 detik sekali saat aplikasi dibuka. Di tab Mobil berputar masuk sekali, dan kamera berpindah bagian dalam 700 ms | Datangnya mobil memperkenalkan aplikasinya, dan putarannya memberi isyarat bahwa mobil bisa diputar. Dengan Reduce Motion, mobil sudah parkir dan kamera langsung berpindah |

Nilai warna, jarak, dan radius berada di `lib/core/theme/`. Widget tidak menulis nilai warna sendiri.
