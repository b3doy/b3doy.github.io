---
title: "AndalProc: Trip Generation (ITE/IHT/PKJI)"
date: 2026-12-15T12:00:00+07:00
draft: false
categories: ["Andal Lalin", "Python", "Otomasi"]
tags: ["andalproc", "andal-lalin", "trip-generation", "ITE", "IHT", "PKJI"]
series: ["AndalProc Development"]
summary: "Otomatisasi Trip Generation untuk Andal Lalin menggunakan rate ITE Trip Generation Manual, IHT, dan PKJI dengan dukungan internal capture mixed-use."
---

<!--more-->

## Trip Generation: Langkah Pertama Andal Lalin

Setelah survei LHR, OD, parkir, pedestrian → butuh estimasi **bangkitan perjalanan (trip generation)** dari proyek yang diusulkan.

Standar referensi:
- **ITE Trip Generation Manual** (11th Ed.) — Internasional, komprehensif
- **IHT (Indonesian Highway Capacity Manual)** — Lokal, adaptasi ITE
- **PKJI 2023** — Standar nasional terbaru (berbasis HCM)

---

## Arsitektur Trip Generation

```python
# src/andalproc/tripgen/engine.py
class TripGenerationEngine:
    def __init__(self, standard: str = "ITE", custom_rates: dict | None = None):
        self.standard = standard  # "ITE" | "IHT" | "PKJI" | "CUSTOM"
        self.rates_db = self._load_rates(standard)
        if custom_rates:
            self.rates_db.update(custom_rates)
    
    def calculate(self, land_uses: list[LandUse]) -> TripGenerationResult:
        """
        land_uses: list of {code, description, unit, size, time_period}
        Returns: total trips per time period (AM/PM peak, daily)
        """
```

---

## Land Use Codes & Units

| Kode ITE | Deskripsi | Unit | Contoh Rate (PM Peak) |
|----------|-----------|------|----------------------|
| 210 | Single-Family Detached Housing | Dwelling Unit | 0.99 trips/DU |
| 220 | Multifamily Housing (Low-Rise) | Dwelling Unit | 0.56 trips/DU |
| 221 | Multifamily Housing (Mid-Rise) | Dwelling Unit | 0.44 trips/DU |
| 710 | General Office Building | 1000 sqft GFA | 1.15 trips/ksf |
| 720 | Medical-Dental Office | 1000 sqft GFA | 3.46 trips/ksf |
| 820 | Shopping Center | 1000 sqft GLA | 3.81 trips/ksf |
| 850 | Supermarket | 1000 sqft GFA | 9.24 trips/ksf |
| 932 | High-Turnover Restaurant | 1000 sqft GFA | 9.77 trips/ksf |
| 945 | Convenience Store/Gas Station | Fueling Position | 13.51 trips/FP |

> **Rate lokal Indonesia (IHT/PKJI)** sering lebih rendah 15-30% dari ITE. Gunakan `custom_rates` untuk override.

---

## Internal Capture (Mixed-Use Development)

Proyek mixed-use (mall + apartemen + kantor) → trip internal (tidak keluar ke jalan publik).

**Metode ITE/NCHRP 684:**
1. Hitung trip per land use (unconstrained)
2. Balancing inbound/outbound per time period
3. Apply internal capture percentage matrix (land use pair → %)
4. Subtract internal trips → external trips

```python
INTERNAL_CAPTURE_MATRIX = {
    ("residential", "retail"): {"AM": 0.15, "PM": 0.25},
    ("residential", "office"): {"AM": 0.05, "PM": 0.10},
    ("office", "retail"): {"AM": 0.20, "PM": 0.30},
    # ... dst
}
```

**Output:** Trip external (yang mempengaruhi jalan) vs internal.

---

## Pass-by & Diverted Link Trips

| Jenis | Definisi | Contoh % (ITE) |
|-------|----------|----------------|
| **Primary** | Trip baru, tujuan utama proyek | 100% - pass-by - diverted |
| **Pass-by** | Sudah di jalan, mampir sebentar (belanja, makan) | Retail: 30-50%, Restaurant: 40-60% |
| **Diverted Link** | Ganti rute tapi asal-tujuan sama | Office: 10-15% |

> Hanya **Primary Trips** yang dibebankan ke analisis kapasitas jalan. Pass-by/diverted sudah ada di volume existing.

---

## CLI Usage

```bash
# Trip generation dari file YAML land use
andalproc tripgen project_landuse.yaml \
  --standard ITE \
  --period "AM,PM,Daily" \
  --internal-capture \
  --pass-by \
  --output work/tripgen_result.csv

# Land use YAML contoh:
# - code: 221
#   description: "Apartment Mid-Rise"
#   unit: "DU"
#   size: 250
# - code: 820
#   description: "Shopping Center"
#   unit: "ksf"
#   size: 15.5
# - code: 710
#   description: "Office Building"
#   unit: "ksf"
#   size: 8.2
```

---

## Output: Trip Generation Summary

| Land Use | Unit | Size | AM Peak (In/Out) | PM Peak (In/Out) | Daily | Internal Capture | Pass-by | **External Trips** |
|----------|------|------|------------------|------------------|-------|------------------|---------|-------------------|
| Apartment | DU | 250 | 22 / 63 | 67 / 43 | 1,350 | 12% | 0% | **AM: 75, PM: 97** |
| Mall | ksf | 15.5 | 34 / 21 | 71 / 77 | 1,420 | 18% | 35% | **AM: 45, PM: 96** |
| Office | ksf | 8.2 | 18 / 3 | 4 / 17 | 210 | 8% | 0% | **AM: 21, PM: 21** |
| **TOTAL** | | | **74 / 87** | **142 / 137** | **2,980** | | | **AM: 141, PM: 214** |

---

## Integrasi ke Trip Distribution

Output trip generation → input **Trip Distribution** (Gravity Model / Fratar):

```bash
# Trip distribution
andalproc distrib work/tripgen_result.csv \
  --od-survey data/od_survey.csv \
  --zones data/zones.geojson \
  --method gravity \
  --output work/trip_matrix.csv
```

---

*Bagian dari seri **AndalProc Development**. Post selanjutnya: `Trip Distribution & Assignment`.*