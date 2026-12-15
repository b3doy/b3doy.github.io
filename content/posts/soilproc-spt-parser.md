---
title: "SoilProc: Parser SPT & Koreksi N₆₀/N₁,₆₀"
date: 2026-12-15T10:00:00+07:00
draft: false
categories: ["Geoteknik", "Python", "Otomasi"]
tags: ["SPT", "soilproc", "geoteknik", "pipeline", "SNI-2812"]
series: ["SoilProc Development"]
summary: "Membangun parser SPT Excel dan koreksi N-value (N₆₀, N₁,₆₀) sesuai SNI 2812 untuk pipeline otomatisasi data penyelidikan tanah."
cover:
  image: ""
  alt: "SoilProc SPT Parser"
---

<!--more-->

## Latar Belakang

Penyelidikan tanah menghasilkan data SPT (Standard Penetration Test) dalam format Excel yang bervariasi per proyek. Proses manual: buka file → cek kolom → hitung koreksi energy ratio, borehole diameter, sampler, rod length, overburden → N₆₀, N₁,₆₀. Rentan error dan memakan waktu.

**SoilProc** mengotomatisasi pipeline ini: **Ingest → Normalize → Correct → Analyze → Export**.

---

## Koreksi SPT (SNI 2812 / ASTM D1586)

Rumus standar:

$$
N_{60} = N_{raw} \times \frac{ER}{60} \times C_B \times C_S \times C_R \times C_N
$$

| Faktor | Simbol | Nilai Default | Keterangan |
|--------|--------|---------------|------------|
| Energy Ratio | $ER$ | 75% (auto hammer) | Persentase energi hammer ke teori |
| Borehole Diameter | $C_B$ | 1.0 (65-115mm) | 1.05 (150mm), 1.15 (200mm) |
| Sampler | $C_S$ | 1.0 (standard) | 0.8-0.9 (dengan liner) |
| Rod Length | $C_R$ | 1.0 (>6m) | 0.75 (<3m), 0.85 (3-4m), 0.95 (4-6m) |
| Overburden | $C_N$ | Liao & Whitman | $(P_a/\sigma'_v)^{0.5}$, max 2.0 |

> **Catatan:** Semua faktor dikonfigurasi via YAML, tidak *hardcode*.

---

## Arsitektur Parser

```python
# src/soilproc/parsers/spt_parser.py
class SPTParser:
    def parse(self, filepath: Path, column_map: dict | None = None) -> list[SPTRecord]:
        """
        column_map: mapping nama kolom standar -> nama kolom di file Excel
        Contoh: {"depth_top": "Depth (m)", "n_blows": "N-SPT"}
        """
        df = pd.read_excel(filepath)
        # Normalisasi nama kolom
        # Validasi tipe data
        # Return list[SPTRecord] (Pydantic model)
```

**Input fleksibel:** Excel multi-sheet, header di baris ke-n, satuan m/ft, N-blows per 15cm atau per 30cm.

---

## CLI Usage

```bash
# Parse SPT Excel → normalized CSV
soilproc ingest spt data/SPT_BH1.xls \
  --sheet "BH-1" \
  --col-depth "Depth (m)" \
  --col-n "N-SPT" \
  --col-desc "Soil Description" \
  --output work/bh1_normalized.csv

# Koreksi N60/N1_60
soilproc correct spt work/bh1_normalized.csv \
  --energy-ratio 75 \
  --hammer auto \
  --borehole-dia 100 \
  --rod-length auto \
  --out work/bh1_corrected.csv
```

---

## Output: Parameter per Layer

Setelah koreksi, data digabungkan dengan CPT & Lab untuk interpretasi layer:

| Layer | Depth (m) | Soil Type | N₁,₆₀ avg | qc avg (MPa) | φ' (°) | c (kPa) | E (MPa) | Derivasi |
|-------|-----------|-----------|-----------|--------------|--------|---------|---------|----------|
| 1 | 0.0 - 3.5 | Sand | 12 | 8.5 | 32 | 0 | 25 | SPT correlation |
| 2 | 3.5 - 8.0 | Clay | 4 | 1.2 | 0 | 45 | 18 | Lab UU + CPT |
| 3 | 8.0 - 15.0 | Silty Sand | 18 | 12.0 | 35 | 0 | 32 | SPT + CPT |

---

## Selanjutnya

1. **CPT Parser** — SBT Robertson 2010, koreksi qt, fs, u
2. **Lab Parser** — Index, Triaxial, Oedometer, Permeabilitas
3. **Layer Interpretation** — Semi-auto grouping dari SPT/CPT/Lab
4. **Bearing Capacity** — Meyerhof, Hansen, Vesic (shallow & deep)

---

*Bagian dari seri **SoilProc Development**. Post selanjutnya: `CPT Parser & SBT Classification`.*