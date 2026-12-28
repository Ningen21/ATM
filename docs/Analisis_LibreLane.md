# Hasil LibreLane atm_core
Run 14 Desember 2026 menggunakan sky130A, sky130_fd_sc_hd, clock 20 ns.

| Pemeriksaan | Hasil |
|---|---|
| Magic dan KLayout DRC | 0 dan 0 |
| Netgen LVS | Cocok unik, 379 perangkat dan 420 net per sisi |
| Luas die / inti | 7.955,59 / 5.139,93 µm² |
| Sel | 445 sel standar dan 455 pengisi |
| Estimasi daya | 0,2981 mW nominal, 0,3477 mW maksimum |
| Slack setup / hold minimum | +8,7964 / +0,1179 ns |
| Max slew | 22 pada min_ss, 22 pada nom_ss dan 51 pada max_ss, 100 °C dan 1,60 V |

Jalur setup terketat berawal di trans_amount[0] dan berakhir di _525_/D. Output Q terhubung ke balance_out[15] melalui net49 dan output49. Pada max_ss, pin _477_/S memiliki transisi 0,941747 ns terhadap batas 0,750000 ns. Periksa beban dan penggerak sebelum mengulang STA. Nilai per kondisi tidak dijumlahkan menjadi pin unik.

Sumber data dari arsip tim `RUN_2026-12-14_03-01-09` meliputi `final/metrics.json`, `55-openroad-stapostpnr/summary.rpt`, laporan daya dan transisi, `70-netgen-lvs/reports/lvs.netgen.rpt` serta `76-misc-reportmanufacturability/manufacturability.rpt`.

