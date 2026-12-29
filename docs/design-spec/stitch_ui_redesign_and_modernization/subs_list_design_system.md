---
name: "Subs List — Calm Ledger"
description: "A calm, local-first Material 3 design system seeded from deep emerald teal (#0F766E) with crisp geometric headlines, tabular numerals, and tonal surface elevation."
---

## Overview

**Subs List** is a local-first subscription manager built for clarity, privacy, and zero financial anxiety. Where traditional finance and subscription apps feel cluttered, Subs List pairs a **calm, editorial-utility aesthetic** with **Liquid Glass surfaces** and **Material 3 tonal layering** across both Light and Dark modes.

- **Brand personality:** Calm, trustworthy, transparent, and unhurried.
- **Target audience:** Individuals managing recurring digital and household subscriptions across mobile and desktop who want immediate answers to *"What do I pay each month, and what renews next?"*
- **Design style:** Liquid Glass + Material 3 tonal surfaces—translucent frosted-glass cards (`backdrop-blur-xl`) with crisp `1px` specular rim highlights, subtle ambient emerald-teal and terracotta backdrop glows, deep emerald-teal primary actions (`#005C55` / `#0F766E` light, `#80D5CB` dark), and warm terracotta accents (`#7F4025` / `#FFB598`) reserved for time-sensitive renewal cues.

## Colors

The palette is seeded from Subs List's signature **Emerald Teal** (`#0F766E`), paired with cool mineral neutrals and a warm terracotta tertiary accent for **Due soon** and renewal-attention states. Both **Light** and **Dark** modes are first-class, with an interactive theme toggle in the app shell.

- **Primary:** Deep emerald teal (`#005C55` light / `#80D5CB` dark) for primary actions, active navigation indicators, and key totals.
- **Primary Container:** `#0F766E` for high-emphasis Liquid Glass hero cards and floating action buttons.
- **Secondary:** Muted sage-slate (`#466460` light / `#ACCDC8` dark) for filter chips, tonal badges, and secondary controls.
- **Tertiary:** Warm terracotta (`#7F4025` light / `#FFB598` dark) for **Due soon** badges and upcoming renewal highlights.
- **Semantic Status:** `success` (`#0F766E`), `warning` (`#B45309`), and `error` (`#BA1A1A` / `#FFB4AB`) are strictly reserved for status indicators, validation, and destructive actions.

```yaml
colors:
  success: "#0F766E"
  on-success: "#FFFFFF"
  success-container: "#CCFBF1"
  on-success-container: "#115E59"
  warning: "#B45309"
  on-warning: "#FFFFFF"
  warning-container: "#FEF3C7"
  on-warning-container: "#78350F"
  light:
    primary: "#005C55"
    on-primary: "#FFFFFF"
    primary-container: "#0F766E"
    on-primary-container: "#A3FAEF"
    secondary: "#466460"
    on-secondary: "#FFFFFF"
    secondary-container: "#C5E6E1"
    on-secondary-container: "#1E3A36"
    tertiary: "#7F4025"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#FFE5DB"
    on-tertiary-container: "#552007"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F7FAF8"
    on-background: "#181C1C"
    surface: "#F7FAF8"
    surface-dim: "#D7DBD9"
    surface-bright: "#F7FAF8"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F1F4F3"
    surface-container: "#EBEFED"
    surface-container-high: "#E5E9E7"
    surface-container-highest: "#E0E3E1"
    on-surface: "#181C1C"
    surface-variant: "#D9E5E2"
    on-surface-variant: "#3E4947"
    outline: "#6E7977"
    outline-variant: "#BDC9C6"
    inverse-surface: "#2D3130"
    inverse-on-surface: "#EEF1F0"
    inverse-primary: "#80D5CB"
  dark:
    primary: "#80D5CB"
    on-primary: "#003733"
    primary-container: "#0F766E"
    on-primary-container: "#A3FAEF"
    secondary: "#ACCDC8"
    on-secondary: "#173532"
    secondary-container: "#304E4B"
    on-secondary-container: "#C8E9E4"
    tertiary: "#FFB598"
    on-tertiary: "#552007"
    tertiary-container: "#9C573A"
    on-tertiary-container: "#FFE5DB"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#101414"
    on-background: "#E0E3E1"
    surface: "#101414"
    surface-dim: "#101414"
    surface-bright: "#363A39"
    surface-container-lowest: "#0B0F0E"
    surface-container-low: "#181C1C"
    surface-container: "#1C2020"
    surface-container-high: "#262B2A"
    surface-container-highest: "#313635"
    on-surface: "#E0E3E1"
    surface-variant: "#3E4947"
    on-surface-variant: "#BDC9C6"
    outline: "#889391"
    outline-variant: "#3E4947"
    inverse-surface: "#E0E3E1"
    inverse-on-surface: "#2D3130"
    inverse-primary: "#006A63"
```

## Typography

A three-role Google Fonts system balances geometric clarity with high numerical legibility:
- **Headline (`Jost`):** Clean geometric sans for totals, page titles, and section headers.
- **Body (`Instrument Sans`):** Crisp, open neo-grotesque for subscription names, form fields, and UI copy.
- **Mono (`Spline Sans Mono`):** Used for ISO currency codes, exact renewal dates in compact badges, and tabular figures when needed.

Every currency figure, percentage, and date uses `tabular-nums` so totals align cleanly across rows and cards. Display and headline levels above `32px` have `-mobile` counterparts for 390px viewports.

```yaml
typography:
  display-lg:
    fontFamily: "Jost"
    fontSize: 44px
    fontWeight: 600
    lineHeight: 50px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Jost"
    fontSize: 32px
    fontWeight: 600
    lineHeight: 38px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Jost"
    fontSize: 28px
    fontWeight: 600
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Jost"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Instrument Sans"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.3px
  mono-sm:
    fontFamily: "Spline Sans Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Subs List uses a responsive shell that adapts seamlessly between phone and desktop:
- **Mobile (`390px`):** Single-column fluid layout with `16px` page margins, `12px` card gaps, a fixed bottom navigation bar (`Home`, `Calendar`, `Subscriptions`, `Settings`), and a primary Floating Action Button (`+ Add`) anchored above the nav bar.
- **Desktop / Web (`1280px`):** A persistent `240px` left navigation rail paired with a centered content area (max `1080px` width) and generous `24px`–`32px` gutters. Multi-column grids (`2-col` or `3-col`) display summary totals alongside upcoming renewals or calendar cells without stretching single-column forms.
- **Spacing scale:** Built on an `8px` base unit (`4px` half-step for micro-adjustments).

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 32px
  page-margin: 24px
```

## Elevation & Depth

Hierarchy pairs **Liquid Glass translucency** with **tonal surface stepping**:
- The page canvas sits on `light-surface` (`#F7FAF8`) or `dark-surface` (`#101414`), layered with soft, low-opacity radial emerald-teal and terracotta ambient glows so frosted surfaces visibly refract depth.
- Primary content cards, side rails, and sticky bars use translucent frosted glass (`bg-light-surface-container-lowest/70` light / `bg-dark-surface-container-low/65` dark with `backdrop-blur-xl`), a crisp `1px` specular rim border (`border-white/60` light / `border-white/15` dark), and a subtle top-edge specular highlight.
- Secondary groupings, calendar day cells, and input fields use `surface-container-low/75` or `surface-container/60` with `backdrop-blur-md`.
- Floating elements (FAB, popovers, modal sheets) use elevated Liquid Glass with deeper ambient shadow.

## Shapes

Friendly, tactile Material 3 geometry with nested radius harmony:
- Cards and calendar containers use `lg` (`16px`) or `xl` (`24px` for hero summary cards).
- Buttons, inputs, and list items use `md` (`12px`).
- Chips, status badges, and navigation indicators use `full` (`9999px`).

```yaml
rounded:
  sm: 6px
  DEFAULT: 10px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Motion is crisp, purposeful, and understated. Interactive controls respond within `100ms`, while drawers, modals, and filter transitions decelerate smoothly over `220ms`. Only `transform`, `opacity`, and color properties animate.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone:** Clear, calm, and factual—never preachy about spending. Example: *"3 subscriptions renewing in the next 7 days"* rather than *"Watch out! Upcoming charges!"*
- **Terminology (per `GLOSSARY.md`):** Always use **Subscription**, **Base Currency**, **Billing Cycle**, **Next Renewal Date**, **Due Soon**, **Active**, **Paused**, **Canceled**, **Monthly Total**, and **Yearly Total**. Never use *Plan*, *Due date*, *Cancelled* (double-l), or *Monthly spend*.
- **Capitalisation:** Sentence case for headings, buttons, and labels; title case only for proper service names (e.g., *Netflix*, *Spotify*, *Cursor*).
- **Actions:** Verb-first labels (*Add subscription*, *Mark canceled*, *Save changes*, *Clear filters*).
- **Numbers & dates:** Always pair currency symbols with ISO codes in settings/pickers (`USD $`), use `tabular-nums` for amounts, and format dates clearly (`Dec 28, 2026` or `Jan 1, 2027`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
