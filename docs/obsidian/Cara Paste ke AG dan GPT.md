---
tags: [seed-hunt, delegasi]
---
# Cara Paste Prompt ke AG dan GPT

## AG (Gemini / Anti-Gravity)

### Urutan paste:
1. Copy isi **Skill - Codebase Reference.md** (bawah frontmatter `---`) → paste ke AG
2. Tunggu AG bilang "siap" / acknowledge
3. Copy isi **Prompt AG - Semua Tugas.md** → paste ke AG

### Urutan kerja AG:
- **Batch 0**: Restyle 7 model ke graffiti (petak-tanah, pagar, papan-nama, kios, lapak, pohon-kebun, batu)
- **Batch 1**: Fix 11 issues + prep 30 draft module → `imports/draft/ready/`
- **Batch 2**: Draft scripts Fase 1 baru (ServerFull, Controls, Streaming, icon mapping, colorblind check)
- **Batch 3**: Integration instructions Fase 2–9 (semua heavy tasks)
- **Batch 4**: Code review per fase setelah CC integrate

---

## GPT (ChatGPT Plus)

### Urutan paste:
1. Copy isi **Skill - Codebase Reference.md** → paste ke GPT
2. Tunggu GPT acknowledge
3. Copy isi **Prompt GPT - Semua Tugas.md** → paste ke GPT

### Urutan kerja GPT:
- **Batch 1**: Asset mapping, GamePass/DevProduct list, proofread strings
- **Batch 2**: UI copy semua 13 screen, NPC dialog lengkap
- **Batch 3**: Achievement list, daily quest templates, login streak rewards, kode promo
- **Batch 4**: Marketing copy, icon/thumbnail spec
- **Batch 5**: Balance audit, test scenario master list

---

## Catatan
- AG dan GPT bisa jalan **paralel** (beda tab/window)
- Semua output AG taruh di `imports/draft/ready/`
- Semua output GPT taruh di `imports/chatgpt-*`
- CC (Claude Code) hanya review → copy ke `src/` → execute di Studio → git commit
- Setelah selesai tiap batch, bilang ke user untuk di-forward ke CC
