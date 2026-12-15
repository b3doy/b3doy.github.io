---
title: "Tentang"
date: 2026-12-15
draft: false
summary: "Profil Utis Sutisna — Engineer otomatisasi geoteknik, batimetri, andal lalin, arsitektur."
type: "about"
---

## Utis Sutisna

**Engineer · Otomasi Geoteknik & Batimetri · Python · BIM/CAD**

Saya membangun *tooling* dan *pipeline* otomatisasi untuk mengurangi pekerjaan manual berulang di bidang:
- **Geoteknik** — SPT/CPT parsing, koreksi N-value, analisis daya dukung & penurunan, bor log generator
- **Batimetri** — Tide reduction, spike filter, gridding, kontur, cross-section, volume pengerukan/waduk
- **Andal Lalin** — Trip generation/distribution/assignment, kapasitas jalan (MKJI/PKJI/HCM), analisis simpang
- **Arsitektur** — Code compliance (KDB/KDH/KTB), area calc, parking, pre-sizing struktur, early cost estimation

---

## Filosofi

> **"Otomatisasi bukan menggantikan keahlian, tapi membebaskan engineer dari pekerjaan repetitif agar fokus pada *engineering judgment*."**

- Semua rumus & standar **transparan & configurable** (YAML, bukan hardcode)
- Output **auditable** — setiap perhitungan bisa di-trace ke standar asal
- **Modular** — pakai modul yang dibutuhkan, skip yang tidak
- **Local-first** — data tidak keluar mesin, tidak butuh cloud/license mahal

---

## Project Tools (Open Source / Internal)

| Tool | Domain | Status | Deskripsi |
|------|--------|--------|-----------|
| **SoilProc** | Geoteknik | 🚧 Sprint 1 | SPT/CPT/Lab parser, koreksi, analisis daya dukung/penurunan, bor log export |
| **BathyProc** | Batimetri | 📋 Desain v1.0 | Tide reduction, spike filter, gridding, kontur, cross-section, volume cut/fill/waduk |
| **AndalProc** | Andal Lalin | 📋 Desain v1.0 | Trip gen/dist/assign, kapasitas MKJI/PKJI/HCM, simpang, parkir, mitigasi |
| **Archiproc** | Arsitektur | 📋 Desain v1.0 | Code check KDB/KDH/KTB, area calc, parking, struct pre-sizing, cost est, doc gen |

---

## Stack Teknis

| Layer | Teknologi |
|-------|-----------|
| **Core** | Python 3.11+, pydantic, pandas, numpy, scipy |
| **CLI** | typer + rich |
| **GUI** | Flet (native .exe) / Streamlit (web) |
| **Geometry** | shapely, trimesh, ezdxf, ifcopenshell |
| **Export** | openpyxl, python-docx, reportlab, ezdxf, matplotlib |
| **Config** | YAML (standar, korelasi, rate) |
| **Packaging** | PyInstaller / Nuitka → standalone .exe |

---

## Kontak

- **Email:** utis@utis.dev
- **GitHub:** [github.com/utis-sutisna](https://github.com/utis-sutisna)
- **LinkedIn:** [linkedin.com/in/utis-sutisna](https://linkedin.com/in/utis-sutisna)

---

*Blog ini dibangun dengan **Hugo** + theme **PaperMod**, di-hosting di GitHub Pages / Cloudflare Pages.*