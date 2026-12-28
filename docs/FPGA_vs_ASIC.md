# ATM16 pada FPGA dan ASIC

Kedua implementasi memakai [atm_core.sv](../src/atm_core.sv) dengan periode clock 20 ns (50 MHz). Quartus mengompilasi fpga_wrapper bersama inti. LibreLane hanya memproses atm_core. Perbedaan batas modul ini memengaruhi perbandingan.

| Parameter | FPGA Cyclone IV E EP4CE22F17C6 | ASIC sky130A, sky130_fd_sc_hd |
|---|---|---|
| Implementasi | 114 dari 22.320 LE, 27 register, 56 pin | 445 sel standar dan 455 sel pengisi |
| Area | Dilaporkan sebagai penggunaan sumber daya FPGA | Die 7.955,59 µm², inti 5.139,93 µm² |
| Setup / hold | +15,014 / +0,358 ns pada Slow 85 °C | Minimum lintas kondisi +8,7964 / +0,1179 ns |
| Frekuensi | Fmax 200,56 MHz pada Slow 85 °C | Target 50 MHz, Fmax tidak diukur di sini |
| Daya | Tidak tersedia dari laporan yang disertakan | Estimasi nominal 0,2981 mW, maksimum 0,3477 mW |

Kedua desain memenuhi batas setup dan hold untuk jalur yang diperiksa. Nilai slack di atas berasal dari kondisi yang berbeda. Jumlah LE tidak dapat dikonversi langsung menjadi luas silikon. Tanpa estimasi daya FPGA dengan aktivitas yang sebanding, belum ada dasar untuk menentukan implementasi yang lebih hemat daya.

Pada ASIC, jalur setup terketat berawal di `trans_amount[0]` dan berakhir di `_525_/D`. Keluaran register menuju `balance_out[15]`. DRC Magic dan KLayout masing-masing nol dan Netgen menyatakan LVS cocok. Pemeriksaan max slew masih menemukan 22, 22 dan 51 pelanggaran pada kondisi min_ss, nom_ss dan max_ss. Periksa beban serta kemampuan penggerak sebelum mengulang STA.

## Reproduksi

Buka [ATM.qpf](../fpga/ATM.qpf) di Quartus Prime Lite 25.1. Pilih revisi ATM dan jalankan kompilasi. File [ATM.sof](../fpga/ATM.sof) adalah keluaran kompilasi tim untuk Cyclone IV E. Proyek ini belum menetapkan lokasi pin board dan batas waktu I/O eksternal. Jangan program board sebelum memeriksa pemetaan pin, tegangan I/O dan perangkat target. Untuk demo simulasi gunakan [panduan DESim](../fpga/README.md).

Sumber FPGA berupa [ringkasan fitter](../fpga/ATM.fit.summary) dan [ringkasan timing](../fpga/ATM.sta.summary). Nilai Fmax berasal dari Fmax Summary dalam ATM.sta.rpt hasil kompilasi. Lihat [hasil akhir LibreLane](../librelane/runs/RUN_2026-12-14_03-01-09/) untuk metrik, layout dan laporan verifikasi.
