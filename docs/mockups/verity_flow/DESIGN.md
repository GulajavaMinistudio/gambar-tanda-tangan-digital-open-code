# Design System Specification: High-End Editorial Utility

## 1. Overview & Creative North Star

The Creative North Star for this design system is **"The Digital Atelier."**

While the app serves a utilitarian purpose—signing documents—the experience must feel like stepping into a high-end, sun-drenched architectural studio. We are moving away from the "cluttered utility" of traditional enterprise software. Instead, we embrace **Soft Minimalism**: a high-contrast, editorial approach where generous white space and sophisticated tonal layering replace traditional borders and heavy shadows.

The system breaks the "template" look by using intentional asymmetry in card layouts and a dramatic typographic scale. By treating every screen as a digital canvas, we transform a mundane task into a premium, tactile ritual.

---

## 2. Colors: The Organic Palette

Our color strategy relies on the interplay between a deep, authoritative forest green and a vibrant, human-centric coral.

### Core Tones

- **Primary (`#005232`):** Used for primary actions and brand presence. It conveys deep-rooted trust.
- **Secondary (`#a43c12`) & Tertiary (`#832800`):** These "Warm Coral" tones are reserved for high-impact CTAs and critical highlights.
- **Surface & Background (`#f8f9fa`):** The stage upon which everything sits. It is airy, light, and clinical without being cold.

### The "No-Line" Rule

**Explicit Instruction:** Do not use 1px solid borders to section content. Boundaries must be defined through background color shifts. Use `surface_container_low` for the background and `surface_container_lowest` (pure white) for cards. This creates "invisible" structure that feels more modern and less "boxed in."

### The "Glass & Gradient" Rule

For floating elements, such as the signature toolbar, use **Glassmorphism**. Apply a semi-transparent `surface` color with a 20px backdrop blur. For the main "Sign Now" CTA, apply a subtle linear gradient from `primary` to `primary_container` (135°) to give the button "soul" and a tactile, slightly convex feel.

---

## 3. Typography: Editorial Authority

We utilize two distinct sans-serifs to create a hierarchy that feels both functional and curated.

- **Display & Headline (Manrope):** This is our "Editorial" voice. It is geometric and modern. Use `display-lg` (3.5rem) with tight letter-spacing for empty states or welcome screens to create a bold, "poster" effect.
- **Title, Body, & Label (Inter):** This is our "Functional" voice. Inter’s high x-height ensures maximum readability for document names and legal fine print.

**Hierarchy Note:** Use `headline-sm` (`1.5rem`) for card titles to ensure they command attention without crowding the layout. All labels (`label-md`) should be in `on_surface_variant` to keep the UI from feeling too heavy.

---

## 4. Elevation & Depth: Tonal Layering

Traditional Material shadows are too "digital." We use **Tonal Layering** to define physics.

- **The Layering Principle:**
    1. **Level 0 (Base):** `surface` (`#f8f9fa`)
    2. **Level 1 (Sections):** `surface_container_low` (`#f3f4f5`)
    3. **Level 2 (Active Cards):** `surface_container_lowest` (`#ffffff`)
- **Ambient Shadows:** Only use shadows for "Floating Action Buttons" or "Modals." Shadows must be `on_surface` at **4% opacity** with a **32px blur** and an **8px Y-offset**.
- **The "Ghost Border" Fallback:** If a field needs a boundary (like the signature canvas), use the `outline_variant` token at **15% opacity**. Never use 100% opaque outlines.

---

## 5. Components: The Signature Kit

### The Signature Canvas

The centerpiece of the app. It should occupy a `surface_container_lowest` area with an `xl` (1.5rem) rounded corner.

- **Style:** No visible border. Use a soft `primary_fixed` background transition when the stylus touches the screen to provide haptic visual feedback.

### Buttons

- **Primary:** Rounded `full`. Background: `primary` to `primary_container` gradient. Text: `on_primary`.
- **Secondary:** Rounded `full`. Background: `secondary_fixed`. Text: `on_secondary_fixed`.
- **States:**
  - **Active:** Full saturation.
  - **Disabled:** 20% opacity of the container, no shadow, `on_surface_variant` text.

### Cards & Lists

**Rule:** Forbid divider lines.

- **Menu Cards:** Use `surface_container_high` for inactive cards and `surface_container_lowest` for the active/featured document.
- **Spacing:** Use Scale `6` (2rem) between cards to allow the layout to "breathe."

### Input Fields

Avoid the "boxed" input. Use a "Soft Underline" approach or a very light `surface_container_highest` pill shape.

- **Focus State:** Instead of a thick border, use a 2px `primary` glow (8px blur) to indicate the field is active.

### Contextual Chips

Use `tertiary_fixed` for status chips like "Pending" or "Urgent." The warm orange against the green primary creates a sophisticated high-contrast look that is impossible to miss.

---

## 6. Do’s and Don’ts

### Do

- **Do** use asymmetrical spacing. (e.g., more padding at the top of a card than the bottom) to create an editorial feel.
- **Do** use `display-sm` for numbers (e.g., "3 Documents Pending") to make them hero elements.
- **Do** lean into the `xl` (1.5rem) corner radius for large containers to soften the "utilitarian" nature of the app.

### Don’t

- **Don’t** use pure black `#000000`. Always use `on_surface` (`#191c1d`) for text to maintain a premium, ink-on-paper look.
- **Don’t** use standard Material 3 icons without modifying their weight. Use "Light" or "Thin" stroke weights (100-200) to match the airy aesthetic.
- **Don’t** cram more than three primary actions on a single screen. If it's not essential, hide it in a "More" glassmorphic menu.
