# Kelana: arah desain

Aplikasi pendamping mobil listrik untuk pemilik mobil di Indonesia. Target: iPhone.

Dial: ENERGY 2 / RHYTHM 2 / MOTION 2

| Keputusan | Pilihan | Alasan |
|---|---|---|
| Tema | Gelap saja, grafit | Sering dibuka di mobil dan malam hari, dan gambar mobil menjadi titik fokus |
| Aksen | Mint, satu-satunya warna aksen | Hanya untuk yang sedang aktif: tab dan pilihan terpilih, kontrol menyala, isi baterai, dan tombol coba lagi |
| Huruf | Plus Jakarta Sans | Dirancang untuk Jakarta, cocok dengan produk Indonesia, dan angkanya mudah dibaca |
| Motif | Garis marka jalan | Nama Kelana berarti mengembara. Dipakai di wordmark, penanda tab, pengukur persentase, garis rute, dan riwayat servis |
| Gambar mobil | Ilustrasi umum tampak atas | Belum ada aset final, dan bentuknya sengaja tidak meniru merek tertentu |
| Permukaan | Solid, tanpa blur dan glow | Kontras teks tetap terjamin di seluruh area kartu |
| Radius | 12 kontrol, 20 kartu, 28 navbar | Makin besar wadahnya, makin besar radiusnya |
| Gerak | 220 ms, hanya saat status berubah: data selesai dimuat, tab berpindah, atau kontrol dikonfirmasi | Menunjukkan perpindahan, dan mati saat Reduce Motion aktif |

Nilai warna, jarak, dan radius berada di `lib/core/theme/`. Widget tidak menulis nilai warna sendiri.
