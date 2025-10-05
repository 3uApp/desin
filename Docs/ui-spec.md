# 🎨 UI Specification — Designer Touch v1.0

## 1. General Design Language
- Style: Clean, minimal, dynamic (motion-inspired)
- Corner Radius: 16pt (buttons, cards)
- Shadow: y=4, blur=12, opacity=12%
- Layout Margin: 20pt horizontal, 12pt vertical gaps
- Typography:  
  - Display — 34/Bold  
  - Title — 28/Semibold  
  - Heading — 20/Semibold  
  - Body — 16/Regular  
  - Caption — 12/Regular  
- Color Palette:
  | Role | Light | Dark |
  |------|-------|------|
  | Primary | #5B7CFF | #738CFF |
  | Primary/Dark | #3B56E0 | #5865E0 |
  | Success | #22C55E | #22C55E |
  | Warning | #F59E0B | #FBBF24 |
  | Danger | #EF4444 | #F87171 |
  | Surface | #FFFFFF | #1A1B1E |
  | Background | #F6F7FB | #0B0F1A |
  | Text/Primary | #0F172A | #E5E7EB |
  | Text/Secondary | #64748B | #9CA3AF |

## 2. Components

### Buttons
| Type | Background | Text | Border | Corner | Height |
|------|-------------|-------|---------|---------|---------|
| Primary | Primary | White | None | 16pt | 52pt |
| Secondary | Transparent | #0F172A | 1pt #E2E8F0 | 16pt | 52pt |

Press state: Opacity 0.92 + Scale 0.98 (120ms)

---

### Cards
- Background: Surface  
- Corner radius: 16pt  
- Shadow: subtle (as above)  
- Padding: 16pt  
- Divider spacing: 12pt  

---

### TemplateCell
- Preview: 16:9 thumbnail  
- Duration badge (top-right): capsule, bg `#00000040`, text white 12pt  
- Title: 16pt Semibold  
- CTA: small "Customize ✏️" label below thumbnail

---

### Progress Row (Jobs)
| State | Color |
|--------|--------|
| queued | Gray (#94A3B8) |
| running | Primary |
| done | Success |
| failed | Danger |

Progress bar height: 6pt, rounded ends.

---

## 3. Motion Guidelines
- Transitions: 220ms EaseInOut
- Button press: 120ms Scale 0.98
- Progress updates: 400ms linear
- Success (download): Pop-in (Scale 0.9→1.0 in 160ms)

---

## 4. Layout Grids
- iPhone: 2 columns (Card min width 160pt)
- iPad: 3–4 columns
- Vertical gap: 12pt, Horizontal gap: 12pt
- Safe margins: 20pt

---

## 5. Accessibility
- Contrast ≥7:1 primary text, ≥4.5:1 secondary.
- Min touch area: 44x44pt.
- Dynamic type supported up to XL.

---

_Designer Touch UI system v1.0 — Approved baseline._
