# Hasil akhir atm_core, 14 Desember 2026

Arsip tim menggunakan sky130A dan sky130_fd_sc_hd dengan periode clock 20 ns. Folder ini memuat keluaran terpilih dari run asli. Berkas sementara dan direktori kerja alat tidak disertakan.

1. Buka [atm_core.gds](atm_core.gds) di KLayout, pilih sel teratas atm_core dan tampilkan seluruh hierarki. File berasal dari final/gds/.
2. Periksa [metrics.json](metrics.json) dari final/ untuk luas, jumlah sel, daya dan jumlah pelanggaran DRC. [Laporan Netgen](lvs.netgen.rpt) mencatat kecocokan rangkaian. Lihat juga [ringkasan pemeriksaan fisik](manufacturability.rpt).
3. Baca [summary.rpt](summary.rpt) untuk slack per kondisi. Ekstrak [STA.zip](STA.zip) untuk membaca checks.rpt, power.rpt, max.rpt dan min.rpt pada sembilan kondisi. Batas setup dan hold terpenuhi. Max slew masih dilanggar pada min_ss, nom_ss dan max_ss.

[Analisis LibreLane](../../../docs/Analisis_LibreLane.md) · [Perbandingan FPGA dan ASIC](../../../docs/FPGA_vs_ASIC.md)
