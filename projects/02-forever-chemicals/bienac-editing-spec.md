# Bienac Documentary Editing Grammar & 1080p Motion-Compositor Spec

> **Reference Video Analyzed:** `https://www.youtube.com/watch?v=bsun2NjJTDM` — *"Bí Mật Của Tơ Lụa"* (*Bienac*, `45:54`, 10 chapters)
> **Target Application:** Video #2 (`60:00`, `1920×1080` @ `30fps`) — *The Forever Chemical Cover-Up (Teflon, DuPont, 3M & PFAS)* for **Lucidome** (`@LucidomeLab`)

---

## 1. Why Bienac's Editing Holds Retention Over 45–60 Minutes

Most long-form science/history channels fail at 60 minutes either by cutting too frantically (exhausting viewers after 8 minutes) or holding static slides for 15–20 seconds (losing retention). **Bienac** solves this through **In-Frame Layered Pacing (`3–4s` visual beats without jarring hard cuts)**:

1. **Continuous Visual Evolution Every `3.0–4.5 Seconds` (~14–18 beats/min):**
   - Instead of cutting away from the entire scene every 3 seconds, a foreground anchor (e.g., an archival cutout of Roy Plunkett's cylinder, an internal DuPont memo card, or a 3D PFOA molecule) stays smoothly drifting in `Z`-space while:
     - **Beat 1 (`0.0s`):** Background sepia aerial / architectural engraving fades in (`18%` opacity) over dark parchment grid.
     - **Beat 2 (`3.2s`):** Foreground white-bordered archival photo card glides in with subtle `1.00x → 1.06x` parallax push.
     - **Beat 3 (`6.4s`):** Thin curved cream/gold vector leader line draws toward a key detail + 3-tier sans-serif annotation fades in.
     - **Beat 4 (`9.8s`):** Background cross-dissolves to desaturated archival `.mp4` B-roll while foreground card shifts left to make room for a quantitative comparison metric.
2. **Hard-Cut Sensory Resets Every `5–8 Minutes` (10 Chapter Pivots):**
   - No flashy spinning chapter title cards. Every new Act pivots via a crisp hard cut into **tactile macro B-roll** (shimmering water droplets on PTFE, blood vials spinning, chemical foam on a dark creek, archival Oak Ridge film) + subtle low-frequency room-tone/music shift.
3. **Zero Burned-In Subtitles:**
   - Frame remains clean full-bleed `16:9` (no letterbox bars, no TikTok-style bottom captions), leaving typography strictly for **on-canvas documentary labels, dates, locations, chemical formulas, and memo highlights** (with optional multi-language CC tracks uploaded natively to YouTube).

---

## 2. Exact Visual System & Color Palette

### 2.1 The 3-Plane Composite Canvas (`1920×1080`)
| Plane | Role | Visual Parameters |
| :--- | :--- | :--- |
| **Plane 0 (Base Canvas)** | Warm Museum-Archive Dark Backdrop | Deep charcoal-sepia / umber gradient (`#181410` center → `#0D0B09` edges) + `3%` fine paper/film grain + faint architectural notebook grid (`rgba(242, 239, 233, 0.045)`, `48px` spacing) + soft 4-corner vignette (`45%` edge darkening). |
| **Plane 1 (Mid-Ground Context)** | Desaturated Archival B-Roll or Line-Art Engraving | `.mp4` archival B-roll or historical landscape graded warm-amber or slate-cyan at `22%–55%` opacity (or framed inside an inset cinema matte), drifting slowly (`1.00x → 1.04x`). |
| **Plane 2 (Foreground Focal Cutout / Card)** | Archival Photo Card, Declassified Memo, or 3D Molecule | Vintage B&W or color archival photo framed in an authentic **off-white archival paper border (`#F2EFE9`, `14px` mat + subtle metadata stamp)** or clean subject cutout, drifting at `1.02x → 1.09x` (`2.5D` differential parallax) with soft ambient shadow. |
| **Plane 3 (Vector Annotations & HUD)** | Maps, Leader Arcs, Timelines & Typography | Thin `1.5px–2.0px` cream/gold curved leader lines with circular `5px` anchor nodes, horizontal `U`-bracket timeline bars,amber memo highlighter sweeps (`rgba(229, 201, 123, 0.32)`), and subtle `Lu` translucent watermark in bottom-right (`35%` opacity). |

### 2.2 Color Tokens
- **Canvas Charcoal-Umber:** `#161310` / `#221C16`
- **Primary Ivory Text:** `#F2EFE9`
- **Secondary Warm-Gray Sub-label:** `#B8B2A6`
- **Tertiary Dusty Slate-Blue Note / Translation:** `#7C93A8`
- **Focal Accent Gold (Dates, Key Metrics, Chemical Symbols):** `#E5C97B`
- **Toxic / Contamination Alert Crimson (Blood Spikes, C8 Plumes, EPA Limits):** `#D9534F`
- **Fluorine Shield Emerald (Molecular Diagrams Only):** `#4ADE80`

### 2.3 3-Tier Sans-Serif Typography Rules (Clean Geometric/Humanist Sans — `SF Pro Display` / `Helvetica Neue`)
Never use ornate serif titles. Every on-screen label follows Bienac's strict 3-line academic hierarchy:
1. **Tier 1 (Primary Entity / Place / Compound):** `SF Pro Display Medium`, `40–52 pt`, `#F2EFE9` (or `#E5C97B` for focal year/metric, e.g., `1950 · Korean War Serum Archive`).
2. **Tier 2 (Technical / Geographic Subtitle):** `SF Pro Text Regular`, `24–28 pt`, `#B8B2A6` (e.g., `Perfluorooctanoic Acid (C8 / PFOA)`).
3. **Tier 3 (Contextual Note / Quantitative Comparison):** `SF Pro Text Regular`, `19–22 pt`, `#7C93A8` (e.g., `0.0 ppb detected — last clean human baseline`).

---

## 3. Specialized Visual Modules for the 60-Minute PFAS Documentary

1. **Composite Historical & Contamination Maps (Bienac Map Style):**
   - Rather than Google Maps screenshots, composite **thin cream vector river/state outlines** (`Ohio River`, `Parkersburg WV`, `Lubeck`, `Little Hocking OH`, `Dry Run Creek`, `Cape Fear River NC`) directly over **desaturated aerial/topographic photographs** tinted dark slate (`#1D2731`), with glowing gold/crimson waypoint nodes and animated plume propagation along river currents.
2. **Declassified DuPont & 3M Memo Highlighter Cards:**
   - Render authentic typewriter/corporate-memo cards (`1961 Dorothy Hood Liver Memo`, `1981 Washington Works 2-of-7 Birth Defects Table`, `May 22, 1984 Wilmington Meeting Minutes`, `March 6, 2001 Rob Bilott 972-Page EPA Letter`) on aged ivory stock (`#EFEAD8`), tilted `-2.5°` with slow push-in while a translucent gold/crimson bar animates left-to-right across the exact primary quote.
3. **Minimalist 1-Concept-Per-Frame Science Diagrams:**
   - **$C\text{–}F$ Bond Energy Meter:** Clean glowing vector bond comparing $C\text{–}C$ (`347 kJ/mol`), $C\text{–}H$ (`413 kJ/mol`), and $C\text{–}F$ (`485–544 kJ/mol`) on dark grid backdrop.
   - **OAT4 Kidney Reabsorption Loop:** Outlined minimal anatomical nephron tube with drifting gold/green PFOA dots getting pulled back out of urine into blood plasma (`Half-life: 3 days in rats vs. 3.8 years in humans`).
   - **Macroeconomic Asymmetry Scale:** `$4 Billion` industry profit block vs. `$17.5 Trillion` societal cleanup/health cost column (`1 : 4,375` ratio).

---

## 4. Audio & Pacing Architecture (YouTube Audio Library + SFX Layering)

- **Voiceover Target:** `-16 LUFS` (`-18` to `-14 dBFS` RMS), calm, investigative documentary baritone/alto cadence (`~148 WPM`).
- **Auto-Ducked Score (`mix_music.swift` 48 kHz Lookahead Engine):**
  - Music sits at **`-17 dB` (`14%` gain)** underneath active speech and swells gently to **`-8.5 dB` (`38%` gain)** during `1.5–2.5s` visual transitions and archival B-roll breathers (`50ms` lookahead attack, `850ms` smooth release).
- **Subtle Tactile Documentary SFX Cues (Low-Mix `-22 dB`):**
  - Soft archival paper slide when photo cards enter; fountain-pen / felt-marker sweep on memo highlights; Geiger/spectrometer subtle pulse on data callouts; muffled 16mm projector click at historical decade jumps.
