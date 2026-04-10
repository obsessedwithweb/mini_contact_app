# Design System Specification: The Architectural Database

## 1. Overview & Creative North Star
**Creative North Star: "The Digital Lithograph"**
This design system moves away from the "utility-first" clutter of traditional database tools. Instead, it adopts the precision of high-end architectural software and the elegance of editorial design. We treat data as art. By utilizing intentional asymmetry, expansive negative space, and a "tonal layering" approach, we transform a local SQLite manager into a premium, tactile experience. The goal is to make the user feel like a curator, not just a data entry clerk.

---

## 2. Colors: Tonal Depth & Sophistication
We move beyond flat hex codes to create a "Living UI." The palette is anchored in deep charcoals and sophisticated blues, utilizing Material 3 logic but with a custom, high-end execution.

### The "No-Line" Rule
**Borders are forbidden for sectioning.** To define structure, use background shifts. 
*   Place a `surface_container_high` card against a `surface` background. 
*   Use `surface_container_lowest` to create "inset" wells for data tables, providing a sense of physical carving into the interface.

### Surface Hierarchy & Nesting
Treat the UI as a series of stacked sheets.
*   **Base Layer:** `surface` (#131313)
*   **Sectioning:** `surface_container_low` (#1c1b1b)
*   **Interactive Cards:** `surface_container_high` (#2a2a2a)
*   **Floating Modals:** `surface_bright` (#393939)

### The "Glass & Gradient" Rule
For primary actions and the "Database Hero" section, apply a subtle linear gradient: `primary` (#adc6ff) to `primary_container` (#005bc2) at a 135-degree angle. For floating headers, use a 70% opacity `surface` with a 20px backdrop-blur to create a "Frosted Obsidian" effect.

---

## 3. Typography: The Editorial Edge
We use a tri-font system to establish an immediate sense of "High-End Production."

*   **Display & Headlines (Manrope):** Use `manrope` for all `display` and `headline` scales. It provides a geometric, modern authority. Set `headline-lg` with a -2% letter spacing to mimic premium print layouts.
*   **Body & Utility (Inter):** `inter` is our workhorse. It ensures maximum readability for complex SQLite strings. Use `body-md` for standard data rows.
*   **Technical Labels (Space Grotesk):** All `label` scales and metadata (row IDs, timestamps, file sizes) must use `spaceGrotesk`. Its monospaced-adjacent feel signals "Technical/Professional" without looking dated.

---

## 4. Elevation & Depth: Tonal Layering
Traditional drop shadows are too "web 2.0." We use light and tone to define space.

*   **The Layering Principle:** To lift a "Query Result" card, do not add a shadow. Instead, transition the background from `surface_container_low` to `surface_container_highest`.
*   **Ambient Shadows:** If an element must float (e.g., a Floating Action Button), use a shadow tinted with `primary` (#adc6ff) at 8% opacity with a 32px blur. It should look like a soft glow, not a dark smudge.
*   **The Ghost Border:** For input fields or high-density data cells where separation is critical, use a 1px "Ghost Border" of `outline_variant` (#424752) at 15% opacity.

---

## 5. Components: Precision Engineering

### Buttons
*   **Primary:** Gradient fill (`primary` to `primary_container`), `xl` (0.75rem) roundedness. No border. Text in `on_primary`.
*   **Secondary:** `surface_container_highest` fill with a `label-md` (Space Grotesk) text style.
*   **Tertiary:** Ghost style. No background, `primary` text, highlights to `surface_variant` on press.

### The Data Grid (Cards & Lists)
*   **Forbid Dividers:** Do not use 1px lines between rows. Use a 4dp vertical gap and alternating background tones (`surface` to `surface_container_low`).
*   **The "Data Cell":** Use `spaceGrotesk` for numerical values to ensure column alignment.
*   **Interactive State:** On tap, a row should transition to `surface_bright` with a 2px `primary` leading edge accent.

### Input Fields (SQL Console)
*   **Surface:** `surface_container_lowest`.
*   **Active State:** No heavy border. Instead, the "Ghost Border" increases to 40% opacity, and the `label-sm` (floating label) shifts to `primary`.
*   **Cursor:** Custom `primary` (#adc6ff) cursor for that high-end tool feel.

### Specialized Component: The "Query Breadcrumb"
A horizontal scroll of `chips` using `secondary_container` backgrounds and `on_secondary_container` text to track nested SQL joins or table history.

---

## 6. Do's and Don'ts

### Do
*   **DO** use `xl` (0.75rem) corners for large containers and `sm` (0.125rem) corners for small data tags to create a "Nested Geometric" look.
*   **DO** use `tertiary` (#ffb691) sparingly for destructive actions or "Warning" states to provide a sophisticated pop against the cool blue palette.
*   **DO** embrace white space. If a table feels cramped, increase the padding—don't add a border.

### Don't
*   **DON'T** use pure black (#000000). Use our `surface_container_lowest` (#0e0e0e) for the deepest blacks to maintain tonal texture.
*   **DON'T** use standard Android "Ripple" effects in high-contrast white. Use a subtle `surface_variant` overlay for touch feedback.
*   **DON'T** use icons with varying stroke weights. All iconography must be 1.5px or 2px "Linear" style to match the `outline` tokens.

---

## 7. Light Mode Transition
For the Light Mode variant, invert the logic:
*   `surface` becomes a soft, warm grey.
*   `surface_container_low` becomes a bright, crisp white.
*   Shadows transition from `primary`-tinted glows to subtle `surface_variant` (cool grey) whispers.
*   The hierarchy remains identical; only the "Light Pressure" of the colors changes.