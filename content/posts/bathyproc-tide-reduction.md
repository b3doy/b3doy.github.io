---
title: "BathyProc: Tide Reduction & Konvensi Elevasi"
date: 2026-12-15T11:00:00+07:00
draft: false
categories: ["Batimetri", "Python", "Otomasi"]
tags: ["bathyproc", "batimetri", "tide-reduction", "IHO-S44", "SNI-7646"]
series: ["BathyProc Development"]
summary: "Implementasi koreksi draft & reduksi pasut (tide reduction) dengan konvensi tanda konsisten: depth_reduced positif ke bawah, elevation positif ke atas."
---

<!--more-->

## Masalah: Konvensi Tanda yang Membingungkan

Data batimetri punya banyak konvensi:
- **Transducer** baca `depth_raw` (positif ke bawah)
- **Draft** transducer (jarak transducer ke air) → positif ke bawah
- **Pasut/Tide** (tinggi muka air terhadap Chart Datum/LWS) → positif ke **ATAS**
- **Output** yang diinginkan: elevasi dasar perairan (positif ke ATAS) untuk kontur, cross-section, volume

**Kesalahan umum:** Campur aduk tanda → kontur terbalik, volume cut/fill salah.

---

## Solusi: Konvensi Eksplisit & Konsisten

| Variabel | Arah Positif | Artinya |
|----------|--------------|---------|
| `depth_raw` | Ke bawah | Kedalaman baca transducer |
| `draft` | Ke bawah | Jarak transducer ke muka air |
| `tide` / `water_level` | **Ke atas** | Tinggi muka air terhadap datum |
| `depth_reduced` | Ke bawah | Kedalaman terkoreksi ke datum |
| **`elevation`** | **Ke atas** | **Elevasi dasar perairan = -depth_reduced** |

**Rumus:**

$$
\text{depth\_reduced} = \text{depth\_raw} + \text{draft} - \text{tide}
$$

$$
\text{elevation} = -\text{depth\_reduced}
$$

**Contoh:** Kedalaman 6.5 m di bawah LWS
- `depth_reduced` = **+6.5 m**
- `elevation` = **-6.5 m**

> **Semua modul (kontur, cross-section, volume) menggunakan `elevation` (positif ke atas).**

---

## Tide Reduction: Interpolasi Waktu

Data sounding punya timestamp, data pasut punya timestamp. Butuh interpolasi linier:

```python
def reduce_soundings(points: list[SoundingPoint], 
                     tide_records: list[TideRecord],
                     default_draft: float = 0.0,
                     timezone: str = "WIB",
                     out_of_bounds: str = "clamp") -> list[SoundingPoint]:
    """
    out_of_bounds: "clamp" (pakai nilai terdekat + warning), 
                   "skip" (lewati baris + warning), 
                   "error" (raise ValueError)
    """
    # 1. Seragamkan timezone (WIB/UTC+7 atau naive konsisten)
    # 2. Sort tide_records by timestamp
    # 3. Untuk tiap sounding point:
    #    - Interpolasi linier tide_val dari tide_records
    #    - Handle out-of-bounds per opsi
    #    - Hitung depth_reduced & elevation
```

---

## Spike Filter (MAD-based Robust)

Outlier lokal (spike) dideteksi dengan **Median Absolute Deviation (MAD)**:

```python
def filter_spikes(points, k_neighbors=8, z_threshold=3.0, 
                  drop_outliers=False, min_mad=0.05):
    # KDTree untuk k-nearest neighbors
    # med = median(elevasi tetangga)
    # mad = median(|elevasi - med|)
    # sigma = 1.4826 * max(mad, min_mad)
    # flag outlier jika |elevasi - med| > z_threshold * sigma
```

**Parameter per kondisi:**

| Kondisi | k_neighbors | z_threshold | min_mad |
|---------|-------------|-------------|---------|
| Dasar datar / waduk | 6-8 | 2.5-3.0 | 0.02-0.05 |
| Lereng curam / palung | 12-16 | 3.5-4.0 | 0.1-0.2 |
| Data noisy (gelombang) | 8-10 | 2.0-2.5 | 0.05 |
| Default aman | 8 | 3.0 | 0.05 |

> Flag `is_outlier` disimpan, **tidak langsung dihapus** — bisa diinspeksi manual dulu.

---

## Gridding + Boundary Masking

Interpolasi ke grid reguler (DEM) dengan `scipy.interpolate.griddata`:

```python
def build_dem_grid(points, cell_size=2.0, method="linear", 
                   boundary_polygon=None):
    valid_pts = [p for p in points if not p.is_outlier]
    # bounding box dari valid_pts saja
    # griddata(linear/nearest/cubic)
    # JIKA boundary_polygon ADA:
    #   point-in-polygon mask → NaN di luar batas survei
    return grid_x, grid_y, grid_z
```

**Penting:** Masking boundary **sebelum** kontur/section/volume → `area_m2` & volume akurat (tidak hitung area di luar batas survei).

---

## Volume: Cut & Fill vs Waduk (Pisah Fungsi!)

```python
# PENGERUKAN (Cut & Fill)
def compute_cut_fill_volume(grid_z, cell_size, design_elev):
    # dz = elevation - design_elev
    # dz > 0 → CUT (dasar lebih dangkal/tinggi dari desain)
    # dz < 0 → FILL (dasar lebih dalam/rendah dari desain)

# WADUK (Reservoir Storage)
def compute_reservoir_volume(grid_z, cell_size, water_elev):
    # Hanya sel dengan elevation < water_elev
    # storage += (water_elev - elevation) * cell_area
```

**Sanity Check:**
- Dasar -10m, design -5m → dz = -5 → **FILL** ✓
- Dasar -3m, design -5m → dz = +2 → **CUT** ✓
- Waduk water_elev +10m, dasar -5m → storage = 15m × area ✓

---

## CLI Preview

```bash
# Clean: parse XYZ + tide reduction + spike filter
bathyproc clean raw.xyz --tide tide.csv --draft 0.5 --out clean.csv

# Kontur interval 0.5m → DXF + PNG
bathyproc contour clean.csv --interval 0.5 --out-dxf kontur.dxf --out-png kontur.png

# Cross-section
bathyproc section clean.csv --start 500100,9200100 --end 500300,9200100 --out section.png

# Volume pengerukan design elev -5m
bathyproc volume clean.csv --design-elev -5.0 --cell-size 2.0

# GUI desktop
bathyproc gui
```

---

*Bagian dari seri **BathyProc Development**. Post selanjutnya: `Gridding, Kontur & Cross-Section`.*