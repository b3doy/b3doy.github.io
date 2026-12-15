---
title: "Proyek"
date: 2026-12-15
draft: false
type: "projects"
summary: "Daftar proyek tools otomatisasi: SoilProc, BathyProc, AndalProc, Archiproc."
---

## Proyek Tools Otomatisasi

Kumpulan *toolkit* modular untuk mengotomatisasi pipeline teknis di bidang geoteknik, batimetri, andal lalin, dan arsitektur.

---

### SoilProc — Geoteknik Data Pipeline

**Status:** 🚧 Sprint 1 (SPT Parser + Koreksi N₆₀/N₁,₆₀)

| Fitur | Status |
|-------|--------|
| SPT Excel Parser | ✅ Done |
| Koreksi N₆₀/N₁,₆₀ (SNI 2812) | ✅ Done |
| CPT Parser + SBT Robertson | 📋 Planned |
| Lab Parser (Index, Triaxial, Oedometer) | 📋 Planned |
| Layer Interpretation | 📋 Planned |
| Bearing Capacity (Meyerhof, Hansen, Vesic) | 📋 Planned |
| Settlement Analysis | 📋 Planned |
| Bor Log Export (Excel/PDF/DXF) | 📋 Planned |

**Standar:** SNI 2812, 3428, 2811, 8460, 7656 + Eurocode 7

---

### BathyProc — Batimetri Data Processing

**Status:** 📋 Desain v1.0 (Siap Implementasi Sprint 1)

| Fitur | Status |
|-------|--------|
| XYZ/CSV Parser + Tide Reduction | 📋 Sprint 1 |
| Spike Filter (MAD-based) | 📋 Sprint 1 |
| Gridding + Boundary Masking | 📋 Sprint 2 |
| Kontur & Spot Depth (DXF/PNG) | 📋 Sprint 2 |
| Cross-Section & Long-Section | 📋 Sprint 3 |
| Volume Cut & Fill (Pengerukan) | 📋 Sprint 4 |
| Volume Waduk (Storage Curve) | 📋 Sprint 4 |
| GUI Desktop (.exe) | 📋 Sprint 5 |

**Standar:** IHO S-44, SNI 7646

**Ekspansi:** SSS (Side-Scan Sonar), SBP (Sub-Bottom Profiler)

---

### AndalProc — Andal Lalin Toolkit

**Status:** 📋 Desain v1.0

| Modul | Fitur Utama |
|-------|-------------|
| `andalproc-tripgen` | ITE/IHT/PKJI trip generation, internal capture, pass-by |
| `andalproc-distrib` | Gravity model, Fratar, manual OD |
| `andalproc-assign` | All-or-nothing, UE (via VISUM/EMME wrapper) |
| `andalproc-capacity` | MKJI + PKJI/HCM dual output |
| `andalproc-intersection` | Webster, HCM delay, SIDRA/Synchro wrapper |
| `andalproc-parking` | Kebutuhan parkir (PKJI/Perda), layout generator |
| `andalproc-mitigation` | Rekomendasi mitigasi standar + estimasi biaya |
| `andalproc-report` | Generate laporan SK Andal dari template |

---

### Archiproc — Arsitektur Toolkit

**Status:** 📋 Desain v1.0

| Modul | Fitur Utama |
|-------|-------------|
| `archiproc-code` | Code check KDB/KDH/KTB/FAR, kebakaran, aksesibilitas |
| `archiproc-area` | Area calc dari CAD/BIM (KDB, KDH, FAR, GFA/NFA) |
| `archiproc-parking` | Parking calc + layout generator |
| `archiproc-struct` | Pre-sizing kolom/balok/plate/pondasi (SNI/ACI/Eurocode) |
| `archiproc-mep` | Cooling load, electrical load, plumbing sizing |
| `archiproc-cost` | Early cost estimation (elemental, BIM-based) |
| `archiproc-sun` | Sun path, shadow study, daylight factor |
| `archiproc-doc` | Schedule auto-gen (room, door, window, finishing) |
| `archiproc-sheet` | Drawing sheet setup & viewport automation |
| `archiproc-4d` | 4D/5D simulation (schedule + model + cost) |
| `archiproc-handover` | COBie/Asset register export |

---

## Roadmap Umum

| Kuartal | Fokus |
|---------|-------|
| Q1 2027 | SoilProc MVP (CLI), BathyProc Sprint 1-2 |
| Q2 2027 | SoilProc Bearing/Settlement, BathyProc Sprint 3-4 |
| Q3 2027 | BathyProc GUI .exe, AndalProc TripGen/Capacity |
| Q4 2027 | Archiproc Code/Area MVP, integrasi antar tools |

---

*Semua tools dirancang **modular**, **configurable via YAML**, dan **compile ke standalone .exe** untuk Windows.*