---
name: Vivid Dynamic Ledger
colors:
  surface: '#faf8ff'
  surface-dim: '#d2d9f4'
  surface-bright: '#faf8ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f3ff'
  surface-container: '#eaedff'
  surface-container-high: '#e2e7ff'
  surface-container-highest: '#dae2fd'
  on-surface: '#131b2e'
  on-surface-variant: '#444557'
  inverse-surface: '#283044'
  inverse-on-surface: '#eef0ff'
  outline: '#757689'
  outline-variant: '#c5c5da'
  surface-tint: '#2540ff'
  primary: '#0021cd'
  on-primary: '#ffffff'
  primary-container: '#1937fe'
  on-primary-container: '#c9ceff'
  inverse-primary: '#bcc2ff'
  secondary: '#841cd8'
  on-secondary: '#ffffff'
  secondary-container: '#9e42f2'
  on-secondary-container: '#fffbff'
  tertiary: '#004b48'
  on-tertiary: '#ffffff'
  tertiary-container: '#006560'
  on-tertiary-container: '#11e9e0'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dfe0ff'
  primary-fixed-dim: '#bcc2ff'
  on-primary-fixed: '#000a63'
  on-primary-fixed-variant: '#0023d9'
  secondary-fixed: '#f0dbff'
  secondary-fixed-dim: '#ddb7ff'
  on-secondary-fixed: '#2c0050'
  on-secondary-fixed-variant: '#6900b3'
  tertiary-fixed: '#3dfbf1'
  tertiary-fixed-dim: '#00ddd4'
  on-tertiary-fixed: '#00201e'
  on-tertiary-fixed-variant: '#00504c'
  background: '#faf8ff'
  on-background: '#131b2e'
  surface-variant: '#dae2fd'
typography:
  display-lg:
    fontFamily: Montserrat
    fontSize: 3.5rem
    fontWeight: '700'
    lineHeight: 4.25rem
    letterSpacing: -0.02em
  display-lg-mobile:
    fontFamily: Montserrat
    fontSize: 2.25rem
    fontWeight: '700'
    lineHeight: 2.75rem
    letterSpacing: -0.01em
  headline-lg:
    fontFamily: Montserrat
    fontSize: 2rem
    fontWeight: '600'
    lineHeight: 2.5rem
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Montserrat
    fontSize: 1.5rem
    fontWeight: '600'
    lineHeight: 2rem
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Montserrat
    fontSize: 1.25rem
    fontWeight: '600'
    lineHeight: 1.75rem
    letterSpacing: 0em
  headline-sm:
    fontFamily: Montserrat
    fontSize: 1.125rem
    fontWeight: '600'
    lineHeight: 1.5rem
    letterSpacing: 0em
  body-lg:
    fontFamily: Montserrat
    fontSize: 1rem
    fontWeight: '400'
    lineHeight: 1.5rem
    letterSpacing: 0em
  body-md:
    fontFamily: Montserrat
    fontSize: 0.875rem
    fontWeight: '400'
    lineHeight: 1.25rem
    letterSpacing: 0.01em
  body-sm:
    fontFamily: Montserrat
    fontSize: 0.75rem
    fontWeight: '400'
    lineHeight: 1rem
    letterSpacing: 0.02em
  label-lg:
    fontFamily: Montserrat
    fontSize: 0.875rem
    fontWeight: '500'
    lineHeight: 1.25rem
    letterSpacing: 0.01em
  label-md:
    fontFamily: Montserrat
    fontSize: 0.75rem
    fontWeight: '500'
    lineHeight: 1rem
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Montserrat
    fontSize: 0.6875rem
    fontWeight: '500'
    lineHeight: 0.875rem
    letterSpacing: 0.03em
  currency-display:
    fontFamily: Montserrat
    fontSize: 2.5rem
    fontWeight: '700'
    lineHeight: 3rem
    letterSpacing: -0.02em
  currency-card:
    fontFamily: Montserrat
    fontSize: 1.25rem
    fontWeight: '700'
    lineHeight: 1.5rem
    letterSpacing: -0.01em
rounded:
  sm: 0.5rem
  DEFAULT: 1rem
  md: 1.5rem
  lg: 2rem
  xl: 3rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-tablet: 1.5rem
  gutter-desktop: 2rem
  margin: 1rem
  margin-tablet: 2rem
  margin-desktop: 3rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
  space-2xl: 2.5rem
  space-3xl: 3.5rem
---

## Brand & Style

This design system expresses a forward-leaning, trustworthy, and energizing approach to personal wealth management. It bridges high-clarity Material Design 3 ergonomics with a tactile, fluid aesthetic driven by electric cobalt gradients, luminescent ambient lighting, and organic curvature. 

### Brand Personality & Core Atmosphere
- **Energizing & Empowering:** Financial tracking shifts from a punitive chore to a fluid, celebratory experience through dynamic atmospheric cards and crisp data hierarchy.
- **Precision & Reliability:** Absolute visual grounding through deliberate typographic hierarchy, robust numerical scannability, and deterministic status feedback.
- **Tactile Softness:** Substantial corner radii (28px to 40px) paired with hyper-diffused, directional ambient glows create an inviting, humanized digital physical surface.

### Aesthetic Methodology
The aesthetic blends **Modern Material Design 3** spatial discipline with **Ambient Luminescence**:
- Key visual anchors use 135° directional gradients that imply depth through internal refraction, augmented by subtle internal blur orbs.
- Interactive surfaces prioritize deep, soft pill containers, floating action nodes, and layered cards that lift off neutral foundation planes without harsh dividers.
- Currency display standardizes on the Indian Rupee (`₹`), treating numbers as architectural layout anchors.

## Colors

The color system delivers high spectral contrast, distinct state separation, and full parity between light and dark environments while maintaining WCAG 2.1 AA legibility across numerical displays.

### Brand & Atmospheric Gradients
- **Primary Action Gradient:** `linear-gradient(135deg, #4960F9 0%, #1937FE 100%)`. Applied to high-emphasis transaction actions, key summary cards, and the floating creation button.
- **Secondary Accent Gradient:** `linear-gradient(135deg, #4A00E0 0%, #8E2DE2 100%)`. Reserved for high-yield insights, premium categorization chips, and milestone badges.
- **Atmospheric Card Spotlights:** Translucent radial blurs using Cyan (`rgba(58, 249, 239, 0.25)`) and Violet (`rgba(199, 47, 248, 0.22)`) nested inside dark and primary gradient cards.

### Functional Roles
- **Key Figure & Balance Accent:** `#2D99FF` (Light) / `#60A5FA` (Dark). Used for non-income totals, neutral balance statements, and interactive line-chart nodes.
- **Income (Positive Cashflow):**
  - Light Mode: `#10B981` (Surface Tint: `#ECFDF5`, Border: `#A7F3D0`)
  - Dark Mode: `#34D399` (Surface Tint: `#064E3B`, Border: `#059669`)
- **Expense (Outflow):**
  - Light Mode: `#EF4444` (Surface Tint: `#FEF2F2`, Border: `#FECACA`)
  - Dark Mode: `#F87171` (Surface Tint: `#7F1D1D`, Border: `#B91C1C`)

### Neutral Foundations
- **Light Theme:**
  - Base Background: `#F8FAFC`
  - Surface Level 1 (Cards): `#FFFFFF`
  - Surface Level 2 (Sub-sections, Inputs): `#F1F5F9`
  - Text Primary: `#0F172A`
  - Text Secondary: `#64748B`
  - Outline & Borders: `#E2E8F0`
- **Dark Theme:**
  - Base Background: `#0B1120`
  - Surface Level 1 (Container Low): `#0F172A`
  - Surface Level 2 (Container Medium): `#1E293B`
  - Surface Level 3 (Container High / Active States): `#334155`
  - Text Primary: `#F8FAFC`
  - Text Secondary: `#94A3B8`
  - Outline & Borders: `#334155`

## Typography

The design system employs **Montserrat** universally, leveraging specific weights to define strict structural affordance. The geometric qualities of Montserrat provide an architectural quality suitable for numbers, tab bars, and operational cards.

### Typographic Hierarchy Rules
- **Numerical Amounts (Bold 700):** All financial values (`currency-display`, `currency-card`) must use Bold 700 with tabular figures (`font-variant-numeric: tabular-nums`) to prevent horizontal jitter during data refreshes.
- **Section Titles & Metric Labels (SemiBold 600):** Applied across top bars, card titles, sheet headers, and list categories.
- **Component Affordances & Metadata (Medium 500):** Chips, segment selectors, bottom sheet pill tabs, and input field floating states utilize Medium 500 for crisp visual boundary definition.
- **Continuous Reading & Subtitles (Regular 400):** Transaction descriptions, helper guidelines, and timestamp markers remain relaxed with standard line height buffers.
- **Currency Symbol Notation:** The Indian Rupee symbol (`₹`) is followed by an intentional single space before the quantity (e.g., `₹ 86,300`).

## Layout & Spacing

A fluid responsive grid governs density across breakpoints, paired with an 8pt base layout rhythm.

### Grid Foundations
- **Mobile (<640px):** 4-column fluid layout with `16px` (1rem) margins and gutters. Single vertical scrolling pane. 
- **Tablet (640px - 1023px):** 8-column layout with `32px` margins and `24px` gutters. Introduction of a persistent left Navigation Rail (`72px` width).
- **Desktop (≥1024px):** 12-column layout with `48px` margins and `32px` gutters. Incorporates a docked left Navigation Drawer (`280px` width) and a 2-pane spatial architecture (master financial ledger on the left 7 columns, live detail/analytics panel on the right 5 columns). Maximum layout constraint is `1440px`.

### Safe Areas & Vertical Rhythms
- Mobile top header cards span full viewport width edge-to-edge, terminating at the base with a `40px` radius curve (`rounded-b-[40px]`).
- Bottom navigation clearances require a `84px` baseline offset on mobile, plus dynamic hardware home bar inset (`safe-area-inset-bottom`).

## Elevation & Depth

Visual elevation adheres to Material Design 3 z-axis layering, translated via colored atmospheric luminescence in light mode and calibrated tonal luminance in dark mode.

### Light Mode Elevation
- **Level 0 (Flat Base):** `#F8FAFC`. Zero elevation.
- **Level 1 (Default Content Cards):** `#FFFFFF`, Shadow: `0 4px 20px -2px rgba(15, 23, 42, 0.05)`.
- **Level 2 (Interactive Floating Surfaces / Action Cards):** `#FFFFFF`, Shadow: `0 10px 30px -5px rgba(73, 96, 249, 0.12)`.
- **Level 3 (Modals, Overlays, Floating Action Button):** `#FFFFFF`, Shadow: `0 20px 40px -8px rgba(25, 55, 254, 0.22)`.
- **Primary Hero Banner:** High-saturation gradient with no drop shadow; depth is rendered internally through backdrop filters and inset ambient highlight strokes (`1px solid rgba(255, 255, 255, 0.2)`).

### Dark Mode Elevation (Tonal Stacking)
Dark environments drop drop-shadows in favor of surface luminance steps:
- **Base Canvas:** `#0B1120`
- **Level 1 Surface:** `#0F172A` (with a hairline border: `1px solid rgba(255, 255, 255, 0.06)`)
- **Level 2 Surface (Sheets, Dialogs):** `#1E293B` (Border: `1px solid rgba(255, 255, 255, 0.08)`)
- **Level 3 Active Focus Tiers:** `#334155`
- **Glow Accents:** Floating interactive nodes project a subtle backlight blur: `0 0 24px rgba(73, 96, 249, 0.35)`.

## Shapes

The design system embraces an ultra-rounded, soft geometric profile. High corner curvature minimizes visual fatigue in data-dense tracking views.

### Curvature Tokens
- **Standard Surfaces & Action Buttons:** `28px` corner radius.
- **Primary Cards & Containers:** `32px` to `36px` corner radius.
- **Top Summary Canvas Deck:** Top corners squared (`0px`), bottom corners styled to `40px` radius.
- **Full Radius (Pill / Circular):** `9999px`. Applied to secondary chips, transaction icon badges (`48px x 48px`), bottom sheet grab handles, and primary CTA buttons.
- **Input Fields:** `28px` fully rounded pill enclosures for single lines; `24px` for multiline text areas.

## Components

### Buttons
- **Primary Gradient Button:**
  - Height: `56px`. Full width or inline with min-width `160px`.
  - Radius: `9999px` (Pill).
  - Background: Primary brand gradient (`135deg, #4960F9 -> #1937FE`).
  - Content: Montserrat SemiBold 600, `1rem`, pure white `#FFFFFF`. Center aligned.
  - Hover/Focus: 1.02 scale transform, drop-shadow `0 12px 28px -4px rgba(25, 55, 254, 0.35)`.
- **Secondary Tonal Button:**
  - Height: `48px` or `56px`. Radius: `28px`.
  - Light: Surface `#EEF2FF`, Text `#1937FE`.
  - Dark: Surface `#1E293B`, Text `#2D99FF`, Border `1px solid #334155`.
- **Floating Action Button (Add Node):**
  - Mobile bottom navigation center node. Dimensions: `60px x 60px` circle.
  - Background: Primary Gradient. Shadow: `0 8px 24px rgba(25, 55, 254, 0.4)`.
  - Icon: Centered `+` in pure white, stroke thickness `2.5px`.

### Navigation Shells
- **Mobile Bottom Navigation:**
  - Height: `76px` + safe inset. Background: Light (`rgba(255, 255, 255, 0.92)`), Dark (`rgba(15, 23, 42, 0.92)`) with `backdrop-filter: blur(16px)`.
  - 4 Navigation Items: Home, Transactions, Insights, Settings.
  - Middle gap cut-out or raised plateau accommodating the `60px` floating "+" button.
  - Active indicator: Pill highlight in brand primary tint; label changes to SemiBold 600.
- **Tablet Navigation Rail:**
  - Width: `76px`. Fixed left axis. Center-aligned icons with vertical stack labels (`label-sm`).
- **Desktop Navigation Drawer:**
  - Width: `280px`. Left pinned. Top area displays user profile and workspace switch. Navigation links utilize `24px` radius selection capsules with `16px` horizontal padding.

### Financial Hero Card (Balance Deck)
- Top surface container spanning view width on mobile, rounded bottom `40px`.
- Gradient: `linear-gradient(135deg, #4960F9 0%, #1937FE 100%)`.
- Overlaid with two internal decorative blurs: cyan spot (`#3AF9EF`, 35% opacity, `blur(48px)`) top-right, violet spot (`#C72FF8`, 30% opacity, `blur(56px)`) bottom-left.
- Foreground: White text. Metric layout displays Total Balance labeled in Montserrat Medium (`label-lg`), balance digits in `display-lg` ("₹ 86,300").
- Inline breakdown pills: Income indicator chip featuring `#10B981` pill, Outflow indicator featuring `#EF4444` pill.

### Transaction List Items
- Padding: `16px` vertical, `16px` horizontal. Margin-bottom `8px`.
- Container: Surface Level 1 with `28px` corner radius.
- Category Icon Node: `48px x 48px` circle. Neutral low background with crisp vector graphic in category color.
- Labeling: Two-line stack. Line 1: Merchant / Category name in Montserrat SemiBold (`headline-sm`). Line 2: Account type and time in Montserrat Regular (`body-sm`).
- Trailing Amount: Right-aligned. Montserrat Bold (`currency-card`). Formatted with explicit sign prefix:
  - Income: `+ ₹ 4,500` (Emerald)
  - Expense: `- ₹ 1,240` (Coral)

### Input Fields & Controls
- **Text Inputs:**
  - Container Height: `58px`. Border radius: `28px`.
  - Light: Filled background `#F1F5F9`, border `1px solid transparent`. Active focus: `#FFFFFF`, border `2px solid #1937FE`.
  - Dark: Filled background `#1E293B`, border `1px solid #334155`. Focus: border `2px solid #2D99FF`.
  - Floating label: Montserrat Medium transitioning from `body-lg` to `label-sm` (-8px translate).
  - Currency Prefix: Fixed locked prefix ("₹") styled in SemiBold 600.
- **Filter Chips:**
  - Height: `38px`. Radius: `9999px` (Pill).
  - Unselected: Light (`#F1F5F9`), Dark (`#1E293B`).
  - Selected: Secondary Accent Gradient or Brand Primary with pure white text.

### Budget Progress Bar
- Track: Height `10px`, radius `9999px`. Neutral low (`#E2E8F0` / `#334155`).
- Indicator Fill: Continuous gradient. Shifts to Warning (`#F59E0B`) at 80% capacity and Coral (`#EF4444`) at 100% capacity.
- Metadata: Accompanying label row showing "₹ Spent of ₹ Total" in `body-sm`.

### Bottom Sheet & Handles
- Top corners: `36px` radius. Top padding: `12px`.
- Drag Handle: Centered horizontal bar, dimensions `44px x 5px`, radius `9999px`, color `#CBD5E1` (Light) / `#475569` (Dark).

### Empty States & Visual Indicators
- Graphic: Translucent dual-tone icon wrapped in a `96px` circular container illuminated with cyan-to-violet secondary glow.
- Narrative: Montserrat SemiBold title followed by a compact `body-md` instruction and a primary gradient button.