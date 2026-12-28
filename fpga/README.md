# Simulasi ATM 16-bit di DESim

Ekstrak [ATM16_DESim.zip](ATM16_DESim.zip) ke folder demos/systemverilog di DESim 2.4 untuk Windows. Pastikan vlib, vlog dan vsim dari ModelSim atau Questa tersedia di PATH. Di DESim pilih **Open Project → ATM16 → Select Folder**, lalu **Compile Testbench → Start Simulation**. Arsip memuat inti, adapter [Top.sv](Top.sv), testbench DESim dan skrip simulasi.

## Uji transaksi

Atur switch sebelum menekan tombol. Tombol aktif rendah, jadi lepas centang lalu centang kembali. HEX5 menunjukkan state. HEX3 sampai HEX0 menunjukkan saldo heksadesimal. LED8 menandai motor dan LED9 menandai kartu terkunci.

| Langkah | Input | Hasil yang diharapkan |
|---|---|---|
| Reset | Semua SW mati, tekan KEY0 | State 0, saldo 03E8 (1000) |
| Tiga PIN salah | KEY1 untuk kartu, lalu KEY1 tiga kali dengan SW0 mati | State 6, LED9 menyala. Tekan KEY1 untuk mengakhiri sesi |
| PIN benar | KEY1 untuk kartu, nyalakan hanya SW0, tekan KEY1 | State 2 (menu) |
| Tarik 200 | SW9..0 = 0011001000, tekan KEY1 | State 7, LED8 menyala, saldo 0320 (800) |
| Setor 100 | KEY1 untuk selesai, ulangi langkah PIN benar, atur 0101100100, tekan KEY1 dua kali | State 8, saldo 0384 (900) |
| Cek saldo dan batal | KEY1 ke menu, atur 1000000000, tekan KEY1 | State 5. KEY1 lalu KEY2 mengembalikan state ke 0 dengan saldo tetap 0384 |

[Video demo tanpa teks](Demo_ATM16_Tanpa_Teks.mp4)
