# Vasool OS Design System

## Document Control

| Field | Value |
|---|---|
| Version | 1.0 |
| Status | Design ready for product and accessibility review |
| Last updated | 2026-07-24 |
| Owner | Vasool OS Product Design |
| Token source | `branding/design-tokens/vasool.tokens.json` |
| Platforms | Flutter mobile, Flutter tablet/desktop, Web Admin |
| Accessibility baseline | WCAG 2.2 AA |
| Review cycle | Quarterly and before every major product release |

This document is the canonical visual and interaction specification for Vasool
OS. The token file is authoritative for machine-readable values. Figma,
Flutter, and web implementations must consume or map those semantic tokens
rather than inventing platform-specific colors, spacing, typography, radius,
motion, or elevation.

Vasool OS is recurring collection-management software, not lending software.
The interface must not introduce credit scores, interest, underwriting,
collateral, or loan-origination language or visual patterns.

## 1. Product and Design Principles

### Simple

Show the minimum information required for the current decision. Progressive
disclosure places history, notes, and secondary actions behind clear routes.
Simple does not mean hiding consequences or removing labels from unfamiliar
icons.

### Professional

Use precise alignment, restrained color, predictable language, and trustworthy
financial formatting. Avoid gambling-style colors, excessive gradients,
confetti, neon glows, glass effects, or decorative motion around money.

### Fast in the field

The daily loop—find customer, see expected amount, record result, move to the
next customer—must be operable with one hand, large targets, preserved context,
and immediate local confirmation. Frequent actions remain within thumb reach.

### Financial dashboard clarity

Amounts, status, date, customer, and next action have stable hierarchy. Every
total states its period and currency. Original and adjusted values remain
explainable.

### Mobile first, responsive everywhere

Design for the narrowest supported window first, then recompose—not merely
stretch—for tablets, foldables, desktop, and the future admin panel. Available
window size, not device marketing category, selects the layout.

### Accessibility first

Accessibility is part of component anatomy and acceptance criteria. Color is
never the only signal; text scales; focus remains visible; screen readers hear
meaningful order and state; keyboards can operate every web/desktop action.

### Material 3 inspired, Vasool OS owned

Use Material 3 behavior and interaction conventions as a foundation. Vasool OS
defines its own semantic tokens, density, financial patterns, status language,
and component compositions. Platform conventions win when they materially
improve predictability or accessibility.

### Consistent and explainable

The same action has the same label, icon, color role, placement, confirmation,
and outcome across screens. Offline, pending, adjusted, deleted, failed, and
synced states are explicit.

## 2. Brand Identity

### Brand mission

Help recurring-collection businesses replace uncertain paper records with
fast, accurate, explainable records they can trust anywhere—even offline.

### Brand promise

**Every collection clear. Every record trusted.**

This is an internal design promise, not a required marketing tagline.

### Design philosophy

Vasool OS should feel:

- calm under pressure;
- precise without looking bureaucratic;
- premium through craft, not ornament;
- familiar enough to learn in minutes;
- locally practical and globally scalable;
- reassuring after every committed action.

### Visual language

- Royal blue anchors trust, primary action, and selected navigation.
- Teal supports secondary action, information, and synchronized states.
- Neutral surfaces carry most of the interface so operational data remains
  prominent.
- Success, warning, and error colors are reserved for state; they are not
  decorative brand accents.
- Cards use borders and tonal separation before shadows.
- Corners are softly rounded, never pill-shaped by default except chips,
  avatars, badges, and circular controls.
- Layouts are clean, data-dense, and breathable: one strong hierarchy rather
  than multiple competing panels.

### Voice in the interface

- Use direct verbs: “Record collection”, “Mark missed”, “Try sync again”.
- Use everyday collection language, not technical database or finance jargon.
- State what happened and what remains: “₹200 collected · ₹300 pending”.
- Error messages explain recovery without blame: “Couldn’t sync yet. Your
  collection is saved on this device.”
- Never say “Success!” alone. Name the completed action.
- Tamil and English copy must communicate the same meaning, not literal word
  order.

### Iconography

Use Material Symbols Rounded as the system set:

- outlined at rest; filled only for selected navigation or strongly confirmed
  state;
- default weight 400, grade 0, optical size matching rendered size;
- 2 px perceived stroke at the standard 24 px size;
- familiar metaphors only; pair unfamiliar or high-impact icons with labels;
- do not use a rupee icon alone to distinguish expected, collected, pending,
  expense, or adjusted amounts.

Custom icons must match the rounded terminal, grid, stroke, and optical weight
of the system set. Logos and third-party brand marks remain original.

### Illustration style

- Simple geometric scenes with rounded forms and clear silhouettes.
- Two neutral tones plus one semantic/brand accent.
- Minimal detail at mobile size; no embedded text.
- Inclusive people and businesses without regional stereotypes, class cues, or
  caricature.
- Illustrations support onboarding, empty states, and recoverable errors; they
  do not decorate operational lists or dashboards.
- Dark-mode assets use purpose-designed colors, not automatic inversion.

### Empty-state style

An empty state contains, in order:

1. optional 96–160 px illustration or 48 px icon;
2. action-oriented title, maximum two lines;
3. explanation, maximum three short lines;
4. one primary action when the user can resolve the state;
5. optional secondary text action.

Differentiate:

- **first use:** “Add your first customer”;
- **no results:** “No customers match ‘Meena’” + clear filters;
- **completed:** “Today’s collections are complete”;
- **offline unavailable:** explain which data needs first sync;
- **permission restricted:** do not imply the data does not exist;
- **error:** recovery action and preserved-data assurance.

## 3. Token Architecture and Governance

### Token layers

1. **Reference tokens** are raw palette values such as `blue.700`.
2. **Semantic tokens** describe intent such as `color.primary`,
   `color.textSecondary`, or `color.errorContainer`.
3. **Component tokens** describe a reusable component slot such as button
   height or card padding.

Product surfaces consume semantic and component tokens. Raw reference colors
are used only while defining the system. A developer must not paste a hex value
into a feature.

### Modes

The token source contains:

- `light`;
- `dark`;
- `highContrastLight`;
- `highContrastDark`.

System theme is the default. A user override persists per account/device. High
contrast follows platform accessibility preference when available and may also
be selected explicitly.

### Versioning

- Patch: metadata, documentation, or non-visual correction.
- Minor: additive token/component/state with backward compatibility.
- Major: token removal/rename or visually breaking behavior.

Deprecated tokens remain mapped for at least two stable releases. Every change
records rationale, affected components, screenshots, contrast evidence, and
migration instructions.

## 4. Color System

### Semantic palette

| Role | Light | Dark | Purpose |
|---|---|---|---|
| Primary | `#175CD3` | `#84ADFF` | Main action, selected navigation, focus-adjacent emphasis |
| On primary | `#FFFFFF` | `#062C65` | Content placed on primary |
| Primary container | `#D1E0FF` | `#1849A9` | Selected/tonal surfaces |
| Secondary | `#0E7490` | `#67E3F9` | Secondary action, sync/information accent |
| Success | `#067647` | `#6CE9A6` | Completed/collected/synced only |
| Warning | `#B54708` | `#FDB022` | Pending attention, offline risk, overdue |
| Error | `#B42318` | `#FDA29B` | Failed, destructive, invalid |
| Info | `#175CD3` | `#84ADFF` | Neutral information |
| Background | `#F7F9FC` | `#0B1220` | Window canvas |
| Surface | `#FFFFFF` | `#111827` | Standard sheets and panels |
| Surface variant | `#F0F3F7` | `#1F2937` | Tonal groups and inactive areas |
| Card | `#FFFFFF` | `#162033` | Cards and list groups |
| Border | `#D0D5DD` | `#344054` | Default outlines |
| Strong border | `#667085` | `#98A2B3` | Selected/interactive outline |
| Divider | `#EAECF0` | `#253047` | Internal separation |
| Text primary | `#101828` | `#F9FAFB` | Titles and main content |
| Text secondary | `#475467` | `#D0D5DD` | Supporting content |
| Text tertiary | `#667085` | `#98A2B3` | Metadata |
| Text disabled | `#98A2B3` | `#667085` | Disabled content only |
| Focus | `#7F56D9` | `#D6BBFB` | Keyboard focus indicator |

Container colors always use their matching `on…Container` content color. Do
not place white text on light success/warning/error container colors.

### High contrast

High-contrast light uses pure white backgrounds, black primary text/borders,
`#003A8C` primary, and `#5F00A8` focus. High-contrast dark uses pure black
backgrounds, white primary text/borders, `#A9C7FF` primary, and `#FFEA00`
focus.

High-contrast mode also:

- increases default borders from 1 px to 2 px;
- removes low-opacity dividers and decorative shadows;
- uses text/icon/pattern with status color;
- never lowers disabled text below 4.5:1 when it must be read;
- uses persistent labels for icon-only operational actions.

### Contrast evidence

Critical default pairs:

| Pair | Ratio |
|---|---:|
| Light primary / white | 5.99:1 |
| Light secondary / white | 5.36:1 |
| Light success / white | 5.69:1 |
| Light warning / white | 5.43:1 |
| Light error / white | 6.57:1 |
| Light primary text / background | 16.83:1 |
| Light secondary text / background | 7.29:1 |
| Dark primary / on-primary | 6.04:1 |
| Dark primary text / background | 17.92:1 |
| Dark secondary text / background | 12.70:1 |
| High-contrast light primary / white | 10.59:1 |
| High-contrast dark primary / black | 12.30:1 |

Contrast must be recalculated for every real foreground/background/state pair,
including text over charts, images, gradients, disabled surfaces, and focus
outlines. Token-level evidence does not certify an assembled screen.

### Status rules

- Success means a transaction is locally committed or server-confirmed; label
  which one when sync matters.
- Warning means the user can continue but should understand a risk or pending
  condition.
- Error means an action failed, input is invalid, or the next action is
  destructive.
- Blue information is neutral; it must not look like completion.
- “Pending”, “partial”, “missed”, “offline”, and “adjusted” always include a
  label and icon/shape in addition to color.
- Avoid red/green comparison as the only encoding in charts and reports.

### Data visualization palette

Use series colors in this order:

| Series | Light | Dark | Marker |
|---:|---|---|---|
| 1 | `#175CD3` | `#84ADFF` | Circle |
| 2 | `#0E7490` | `#67E3F9` | Square |
| 3 | `#7F56D9` | `#D6BBFB` | Triangle |
| 4 | `#B54708` | `#FDB022` | Diamond |
| 5 | `#067647` | `#6CE9A6` | Cross |
| 6 | `#C11574` | `#FAA7E0` | Hexagon |
| 7 | `#3538CD` | `#A4BCFD` | Star |
| 8 | `#475467` | `#D0D5DD` | Dash |

Every chart provides legend labels, direct values on focus/selection, and an
equivalent accessible data table. More than eight series requires
aggregation/filtering, not additional indistinguishable colors.

## 5. Typography

### Font families

- Primary Latin/numeric: **Inter Variable**.
- Tamil: **Noto Sans Tamil**.
- Broad fallback: **Noto Sans**, then platform sans-serif.
- Numeric amounts enable tabular figures and lining numerals.

Fonts are bundled or reliably cached for offline use. The app never renders a
blank screen while downloading a font. Tamil is reviewed by a fluent reader at
all supported weights; synthetic bold is prohibited.

### Type scale

| Style | Size | Weight | Line height | Tracking | Use |
|---|---:|---:|---:|---:|---|
| Display large | 48 | 700 | 56 | -0.5 | Marketing/admin hero only |
| Display medium | 40 | 700 | 48 | -0.4 | Large-screen hero |
| Display small | 36 | 700 | 44 | -0.3 | Mobile success/amount hero |
| Headline large | 32 | 700 | 40 | -0.2 | Large page title |
| Headline medium | 28 | 700 | 36 | -0.1 | Dashboard section |
| Headline small | 24 | 700 | 32 | 0 | Mobile page title |
| Title large | 22 | 600 | 30 | 0 | Card group/title |
| Title medium | 16 | 600 | 24 | 0.1 | Card/list primary |
| Title small | 14 | 600 | 20 | 0.1 | Subsection |
| Body large | 16 | 400 | 24 | 0.1 | Forms and primary body |
| Body medium | 14 | 400 | 20 | 0.15 | Default supporting text |
| Body small | 12 | 400 | 18 | 0.2 | Secondary metadata |
| Label large | 14 | 600 | 20 | 0.1 | Buttons and inputs |
| Label medium | 12 | 600 | 16 | 0.3 | Chips and navigation |
| Label small | 11 | 600 | 16 | 0.4 | Compact badges |
| Caption | 12 | 400 | 16 | 0.3 | Timestamps/helper text |
| Amount hero | 36 | 700 | 44 | -0.4 | Collection confirmation |
| Amount card | 24 | 700 | 32 | -0.2 | KPI/stat cards |
| Amount inline | 16 | 600 | 24 | 0 | List amounts |

Size is in logical pixels before user scaling. Never reduce font size to make
translated or scaled text fit. Reflow, wrap, expand, or move secondary content.

### Financial formatting

- Use locale-aware grouping and decimal symbols with an explicit currency:
  `₹12,500.00`, not `12500`.
- Do not abbreviate amounts under ₹1,00,000 in operational collection flows.
- Dashboards may use `₹1.25L` only with the exact amount available on focus,
  tooltip, or detail.
- Align comparable tabular amounts by decimal position.
- Negative values use a minus sign plus semantic label/color; parentheses may
  be used only in accounting reports with a legend.
- Never communicate “no data” as `₹0.00`; use an em dash and accessible label.

## 6. Spacing, Radius, Borders, and Elevation

### 8-point spacing family

The system is based on 8 px with a 4 px half-step:

| Token | Value | Typical use |
|---|---:|---|
| `space.1` | 4 | Icon/label micro-gap, helper gap |
| `space.2` | 8 | Internal compact gap |
| `space.3` | 12 | Control content gap |
| `space.4` | 16 | Mobile margin/card padding |
| `space.6` | 24 | Section/card comfortable padding |
| `space.8` | 32 | Section separation |
| `space.10` | 40 | Large component separation |
| `space.12` | 48 | Page group separation |
| `space.16` | 64 | Large-screen region separation |

Arbitrary spacing requires a component-level rationale. Optical corrections of
1–2 px are permitted inside icons/illustrations, never for layout.

### Radius

| Role | Value | Use |
|---|---:|---|
| Small | 8 | Chips, small controls, nested items |
| Medium | 12 | Buttons, inputs, compact cards |
| Large | 16 | Standard cards, dialogs |
| Extra large | 24 | Bottom sheets, large panels |
| Circular | 999 | Avatars, circular icon buttons, pills |

Nested surfaces use a radius at least 4 px smaller than their parent when
visible together.

### Borders

- Hairline: 1 px standard outline/divider.
- Strong: 2 px selected, error, or high-contrast outline.
- Focus: 3 px outside indicator with 2 px offset where space permits.
- Borders use semantic border tokens; never apply arbitrary low-opacity black.

### Elevation

| Level | Use | Shadow guidance |
|---|---|---|
| 0 | Default surfaces, outlined cards | No shadow |
| Card | Floating/interactive card | 0 1 3, 8% neutral |
| Navigation | Bottom bar/rail boundary | 0 -2 8, 10% neutral |
| Floating | FAB, floating toolbar | 0 6 16 -2, 14% neutral |
| Sheet | Modal bottom sheet | 0 -8 24 -4, 18% neutral |
| Dialog | Alert/modal dialog | 0 12 32 -4, 20% neutral |

Dark mode communicates elevation primarily through lighter tonal surfaces and
borders; heavy black shadows disappear. High contrast removes decorative
shadows.

## 7. Icons

### Sizes

| Size | Use |
|---:|---|
| 16 | Dense metadata; never the only touch target |
| 20 | Inputs, compact buttons, status |
| 24 | Default navigation and action |
| 32 | Empty-state/supporting action |
| 48 | Hero status/empty-state icon |

Icon buttons always expose a minimum 48 × 48 touch target even when the glyph
is 20 or 24 px.

### Color and state

- Default icon uses `onSurfaceVariant`.
- Important action uses `primary`.
- Selected navigation uses primary plus a tonal container.
- Destructive action uses error only when the action is actually destructive.
- Disabled icons use the disabled semantic token and remain semantically
  disabled.
- Status icons pair with text: check circle + “Collected”, schedule +
  “Pending”, cloud-off + “Saved offline”.

### Usage

- One icon has one dominant meaning throughout the product.
- Do not mix outlined and filled variants in the same unselected state.
- Do not rotate icons to create unrelated meanings.
- Add accessible names to icon-only controls; decorative icons are excluded
  from the accessibility tree.
- Back, close, overflow, search, filter, and visibility icons follow platform
  conventions.

## 8. Component Foundations

Every interactive component specifies:

- anatomy and semantic role;
- size/density variants;
- default, hover, focus, pressed, selected, loading, disabled, error, and
  offline states where applicable;
- keyboard and screen-reader behavior;
- content limits and localization behavior;
- light, dark, and high-contrast appearance;
- responsive transformation;
- analytics event name only when product-approved and privacy-safe.

Components never own business logic. Feature patterns compose components with
domain state.

## 9. Buttons

### Shared anatomy

`container → leading icon (optional) → label → trailing icon (rare) → progress`

- Medium default: 48 px high, 20 px horizontal padding, 12 px radius.
- Large primary field action: 56 px high.
- Small visual button: 40 px high but maintains a 48 px interaction region.
- Minimum width 88 px; full width on compact screens when action prominence
  requires it.
- Gap between icon and label: 8 px.
- Labels use sentence case and a direct verb.
- One leading icon maximum; trailing icon only communicates direction or menu.
- Do not show two full-width primary buttons adjacent on mobile.

### Variants

| Variant | Visual | Use |
|---|---|---|
| Primary | Primary fill, on-primary label | One main action in a region |
| Secondary | Primary-container fill, on-container label | Strong alternative without competing |
| Outlined | Surface fill, 1 px primary/strong border | Neutral secondary action |
| Text | Transparent, primary label | Low emphasis, toolbars, dialog cancel |
| Icon | Transparent/tonal/circular, 48 target | Familiar action with accessible label |
| Destructive | Error fill for final confirmation; error text/outline earlier | Delete, revoke, void |

### States

| State | Rule |
|---|---|
| Hover | 8% semantic state overlay; pointer platforms only |
| Focus | 3 px focus ring, 2 px offset; never rely on hover |
| Pressed | 12% state overlay and 0.98 scale for 100 ms unless reduced motion |
| Loading | Preserve width; replace leading icon with 20 px progress; label becomes present participle such as “Saving…”; block duplicate activation |
| Disabled | No elevation; disabled content/container; semantic disabled state; tooltip may explain only on pointer platforms |
| Offline pending | Action remains usable when safe; resulting state says “Saved offline”, not “Synced” |

A loading button retains its accessible name and announces progress once. It
does not spin indefinitely; after the operation budget, show recoverable state.

## 10. Inputs

### Shared field specification

- Default height 56 px; multiline height grows in 24 px text-line increments.
- 16 px horizontal content padding; 12 px radius.
- Visible label is always present. Placeholder is an example, never the label.
- Supporting/error line sits 4 px below and reserves space only when stability
  is important in a dense form.
- Default border 1 px; focus 2 px primary plus external focus indicator on
  keyboard platforms; error 2 px error.
- Prefix/suffix do not reduce editable text below a useful width.
- Validation occurs on submit or after the user leaves an edited field; avoid
  errors while the first value is being typed.
- Preserve user input after errors, offline transitions, and screen rotation.
- Autocomplete, input purpose, keyboard type, and capitalization reflect the
  data.

### Text field

- One clear question per field.
- Maximum length is shown only when meaningful.
- Clear control appears only when non-empty and is separately accessible.
- Read-only fields look distinct from disabled fields and allow selection when
  safe.

### Search field

- 48 px high in bars, 56 px standalone.
- Leading search icon, visible “Search customers” label/placeholder, trailing
  clear button when populated.
- Debounce network/local filtering without delaying typing; exact offline
  results appear first.
- Recent searches contain no sensitive value unless explicitly designed and
  securely stored.
- “No results” preserves query and offers clear filters, not a generic empty
  screen.

### Password field

- Visible label, show/hide control with “Show password”/“Hide password”
  semantics, paste and password-manager support.
- Do not block paste, password managers, or long passphrases.
- Requirements appear before entry; strength feedback is advisory and
  accessible.
- Never retain the value after successful authentication or in analytics.

### Dropdown / select

- Use only for 5–20 stable choices. Use radio buttons for 2–5 and searchable
  selection for larger sets.
- Closed state shows selected value and label.
- Menu/sheet has checkmark selection, keyboard type-ahead on desktop, and
  returns focus to the field.
- Do not place destructive actions inside option lists.

### Date picker

- Locale-aware calendar plus manual-entry alternative.
- Clearly identifies business date and time zone when operationally relevant.
- Today is outlined; selected date is filled; unavailable dates are disabled
  with an explanation.
- Date ranges announce start/end and enforce allowed span before submission.

### Amount input

- Fixed, non-editable currency prefix; numeric field uses tabular figures.
- Large collection entry uses at least 24 px amount text and comfortable 56 px
  control height.
- Accept locale decimal entry, normalize to exactly two decimals on blur, and
  never expose floating-point artifacts.
- Show expected and remaining amounts adjacent: “Expected ₹500.00 · Remaining
  ₹300.00”.
- Amount must not be inferred solely from a slider.
- Overpayment, zero, negative, currency mismatch, and partial status have
  explicit errors.
- Quick amount chips are permitted only for exact, explainable values such as
  “Full ₹500”.

### OTP

- A single semantic input visually rendered as six cells; it is not six
  unrelated text fields.
- Supports OS autofill and full-code paste.
- Numeric keyboard, visible countdown, resend state, and attempts remaining
  only when policy permits disclosure.
- Screen reader announces “Verification code, 6 digits” and current count, not
  every decorative cell.
- Never auto-submit before the full code; full entry may submit with an
  announcement and visible progress.

## 11. Cards

Cards use 16 px padding on compact layouts and 24 px on comfortable layouts,
16 px radius, surface/card fill, and 1 px border. A card becomes fully tappable
only when it has one dominant destination. Embedded actions must not conflict
with the card target.

### Customer card

Anatomy:

1. 40 px avatar/initial or business icon;
2. customer name (`titleMedium`, maximum two lines);
3. customer code and primary contact;
4. collection status chip;
5. expected/remaining amount;
6. optional assignment/offline metadata;
7. trailing disclosure or one quick action.

Rules:

- Customer name, not phone number, is the visual anchor.
- Phone is partially masked in broad manager/viewer lists when policy requires.
- Pending amount never appears without currency and status.
- Swipe actions are supplementary; every action exists in the detail/overflow
  menu.
- Collector list quick action may be “Collect”, but destructive actions never
  appear on the card face.

### Collection card

Anatomy: status icon/label, amount, customer, collection/business date, method,
collector, sync badge, receipt/adjustment indicator.

- Original and adjusted amount appear as “₹500.00 · adjusted to ₹450.00” with
  history available.
- “Saved offline” and “Synced” are distinct badges.
- Voided records remain visible, use strikethrough only as a secondary cue,
  and state who/why in detail.
- Partial displays received and remaining values.

### Statistics / KPI card

- Eyebrow label, 24 px value, optional comparison, optional micro-chart.
- Period and currency are mandatory.
- Maximum one accent color and one status.
- Comparison states both direction and baseline: “8% above yesterday”.
- Cards align values on a shared baseline in a grid.
- A KPI card is not tappable unless it leads to the supporting filtered data.

### Report card

- Report type/title, inclusive period, scope, generation status, last generated
  time, and action.
- Export status uses queued/processing/ready/failed with icon + text.
- Ready downloads state format and file size; signed URL expiry is visible when
  relevant.

### Notification card

- Type icon, title, short body, timestamp, unread marker, optional action.
- Unread is communicated by weight/label and marker, not blue background alone.
- Sensitive names/amounts follow role and privacy policy.
- Actions do not disappear after read unless no longer valid.

## 12. Navigation

### App bar

- Compact height 64 px; large collapsible header up to 96 px.
- Contains back/menu, page title, optional subtitle/sync state, and up to two
  actions plus overflow.
- Title wraps only on large header; compact app bar truncates after one line
  with full semantics available.
- Search may replace title through an explicit mode that preserves back/close.
- Elevation appears only after content scrolls beneath.

### Bottom navigation

- Compact windows under 600 px.
- Three to five top-level destinations.
- Height 80 px including labels, excluding safe-area inset.
- Every destination always shows icon and label.
- Selected destination uses filled icon and primary tonal indicator.
- Preserve each destination’s navigation stack and scroll position.
- A central “Collect” action may be visually emphasized only if it remains a
  normal labeled destination, not an ambiguous floating hole.

Recommended mobile destinations: Dashboard, Collections, Customers, Reports,
More. Notifications are an app-bar action with badge.

### Navigation rail

- Medium/expanded windows from 600 px.
- 80 px collapsed; may extend to 256 px when space and labels improve clarity.
- Same destination order and state as bottom navigation.
- Primary contextual create/collect action may appear above destinations.

### Drawer

- Use for secondary destinations, account/business switch, Help, About, and
  low-frequency settings.
- Modal under 1200 px; persistent 320 px admin navigation at large widths when
  information architecture requires it.
- Current location is explicit. Sections have labels and logical keyboard
  order.

### Tabs

- Tabs switch peer views within one destination; they do not replace top-level
  navigation.
- Two to five fixed tabs; larger sets scroll with visible affordance or become
  filters.
- Labels are nouns, short, and never icon-only.
- Tab selection persists when returning to the screen where useful.
- Keyboard arrows move focus; activation behavior follows platform convention.

## 13. Feedback and System States

### Snackbar

- Use for transient result and optional single undo/action.
- Appears above navigation/safe area for at least 4 seconds; longer when text
  or action requires it.
- One at a time; queue related messages.
- Collection confirmation is also represented in persistent UI, not only a
  snackbar.
- Example: “Collection saved offline” + “View”.

### Toast

Use only for low-priority, non-actionable, non-critical acknowledgment where
the platform supports accessible announcement. Prefer snackbar. Never use toast
for errors, destructive confirmation, authentication, or collection result.

### Alert dialog

- Reserved for interruption requiring a decision.
- Maximum width 560 px; 16 px radius; title, concise body, optional icon, one
  primary and one secondary action.
- Initial focus goes to title or least destructive action based on platform and
  risk.
- Escape/back dismisses only when cancellation is safe.

### Confirmation dialog

- Names the action and consequence: “Void ₹500 collection?”
- Destructive button repeats the verb (“Void collection”), not “Yes”.
- High-risk changes require reason and possibly re-authentication outside the
  dialog.
- Avoid confirmation for reversible low-risk actions; provide Undo instead.
- Financial submission may use a review sheet rather than repeated dialogs.

### Bottom sheet

- Use for compact choice, review, filters, and mobile detail actions.
- 24 px top radius; drag handle; maximum 90% viewport height; safe-area aware.
- Modal sheet traps focus and returns it to the trigger.
- Long forms use full screens, not nested scrolling sheets.

### Success screen

- Names action, amount/customer when permitted, local/sync state, receipt
  reference, and clear next action.
- Check animation is optional and completes within 600 ms.
- Never imply server sync if only the local commit succeeded.

### Error screen

- Title states the failed task, body explains preserved state, primary recovery
  action, secondary navigation, request ID for support.
- Technical codes are not the headline.
- Full-screen error is for unavailable primary content; inline errors remain
  near their source.

### Empty state

Uses the brand empty-state anatomy in Section 2. It occupies the content region,
not the entire shell, and preserves navigation/filter controls.

### Skeleton loader

- Mirrors final geometry without showing false data.
- Uses surface-neutral shimmer of 1.2–1.8 seconds only when motion is enabled.
- After 10 seconds, replace with meaningful loading/retry state.
- Screen readers receive one “Loading” announcement; individual skeleton blocks
  are hidden.
- Do not use skeleton for actions already completed locally.

## 14. Lists

### Shared list rules

- Row minimum 64 px; 72–88 px for operational customer/collection rows.
- Primary text one or two lines; secondary metadata wraps or reflows at scale.
- 16 px horizontal mobile padding; separators align to content, not full bleed
  when an avatar/icon creates a leading column.
- Selection, swipe, hover, focus, pressed, disabled, syncing, and error states
  are visually distinct.
- Use keyset/infinite pagination with a visible retry row and retained scroll
  position.
- Provide sort/filter summary and “Clear” without hiding active filters.
- Bulk selection is a distinct mode with count, select-all scope, and clear
  exit.

### Customer list

- Search is always reachable.
- Default sort is operationally meaningful and explicit.
- Rows show customer, code/contact, expected or pending amount, and state.
- Filter sheet includes status, branch, collector, and pending state.
- Alphabetical section headers are optional; never use when operational sorting
  is by route/status.

### Collection list

- Group by business date with sticky date header when helpful.
- Rows show amount first only in transaction-history contexts; worklists lead
  with customer.
- Partial, voided, adjusted, saved-offline, conflict, and sync-failed states are
  explicit.
- Totals in headers state whether filtered and whether pending items are
  included.

### Transactions

- Chronological, newest first by default.
- Amount, method, customer, status, collector, receipt, and sync/adjustment
  indicator.
- An accessible detail view exposes audit-friendly original/effective values.

### Reports list

- Report cards/rows group by report type or period, not both simultaneously.
- Show generation status, scope, date range, format, generated/expiry time, and
  action.
- Empty report ranges explain filters/date scope instead of implying zero
  activity.

## 15. Charts and KPI Patterns

Charts explain trends; they never replace exact records.

### Shared chart anatomy

Title, plain-language insight (optional), period/scope, legend, plot, axes/units,
interactive focus/tooltip, source watermark/finality, and “View data table”.

- Axis labels use locale-aware numbers and currency.
- Do not truncate axes in ways that exaggerate comparisons without an explicit
  break indicator.
- Use markers/patterns/labels as well as color.
- Tooltips are keyboard and screen-reader reachable and do not contain the only
  copy of a value.
- Loading, empty, partial-data, stale, and error states occupy the plot region
  with explanation.
- Animation is 260–400 ms and disabled under reduced motion.

### Line chart

- Time trends; maximum four simultaneous lines on mobile and six on large
  screens.
- Minimum 2 px stroke, 3 px selected/primary stroke; visible point marker on
  focus.
- Missing data creates a gap, not a zero.

### Bar chart

- Category/period comparison; baseline starts at zero unless a clearly labeled
  analytical exception is approved.
- Minimum 12 px bar width and 8 px gap where space allows.
- Grouped bars limited to three series on mobile; use filter/small multiples
  beyond that.

### Pie / donut chart

- Part-to-whole only, total equals 100%, maximum five segments.
- Sort descending and label directly or through a clear legend.
- Donut center may show total; never show another unrelated KPI.
- Prefer bar charts when segment sizes are close or exact comparison matters.

### KPI cards

Follow Statistics Card anatomy. A row contains two cards on compact only when
text scaling and localization still fit; otherwise stack. Four-column density
is reserved for wide admin dashboards.

## 16. Motion and Animation

Motion communicates hierarchy, causality, and completion. It must never delay
field work or imply that an uncommitted collection is complete.

### Motion tokens

| Token | Duration | Use |
|---|---:|---|
| `motion.duration.instant` | 100 ms | Press, hover, focus, color changes |
| `motion.duration.fast` | 180 ms | Small controls, snackbar entry |
| `motion.duration.standard` | 260 ms | Screen/content transitions |
| `motion.duration.emphasized` | 400 ms | Sheet, dialog, expansion |
| `motion.duration.celebratory` | 600 ms maximum | Infrequent success confirmation |

Standard motion uses an ease-out curve for entry, ease-in for exit, and
emphasized deceleration for a destination entering the hierarchy. Do not stack
more than two simultaneous motion patterns.

### Pattern rules

- **Screen transitions:** compact layouts use a 260 ms shared-axis transition
  for peer screens and a subtle fade/slide for drill-down. Large layouts update
  the content pane without moving persistent navigation.
- **Button press:** 100 ms state-layer opacity change and optional scale no
  smaller than 0.98. Loading retains width, replaces the leading icon with a
  spinner, and keeps the action label available to assistive technology.
- **Card expansion:** 260 ms size/fade transition; focus moves only after a user
  explicitly opens an interactive detail.
- **Loading:** use indeterminate indicators only when progress is unknowable.
  Prefer skeletons for first content load and inline progress for a single
  action. Never animate every card indefinitely.
- **Success:** a check/status transition may run for 400–600 ms after local
  persistence succeeds. “Saved offline” is visually distinct from “Synced”.
- **Error:** reveal the error region and move focus to its summary. Avoid shake,
  flashing, or repeated vibration.
- **Pull-to-refresh:** expose pull distance and release state; refresh never
  clears locally available content.
- **Hero animation:** allowed only for a stable customer avatar/document image,
  never an amount, status, or action control.

When reduced motion is enabled, remove translation, scale, parallax, looping,
and celebratory motion. Retain immediate opacity/state changes up to 100 ms so
state remains understandable.

## 17. Responsive Layout System

Responsive behavior is based on the available content width, text scale,
orientation, display features, and input mode—not a guessed device model.

### Breakpoints and grid

| Class | Width | Columns | Outer margin | Gutter | Primary navigation |
|---|---:|---:|---:|---:|---|
| Compact | 0–599 dp | 4 | 16 dp | 16 dp | Bottom navigation |
| Medium | 600–839 dp | 8 | 24 dp | 24 dp | Navigation rail |
| Expanded | 840–1199 dp | 12 | 32 dp | 24 dp | Rail or two-pane |
| Large | 1200–1599 dp | 12 | 40 dp | 24 dp | Expanded rail/drawer |
| Extra large | 1600+ dp | 12 | 64 dp | 24 dp | Persistent drawer |

Content maximums prevent unreadably long lines: forms are 640 dp, detail
content is 960 dp, dashboards are 1440 dp, and body text is approximately
45–75 characters per line. Center content after its maximum width.

### Reflow rules

- Compact: one primary content column; bottom actions may be sticky above the
  safe area and keyboard.
- Medium: navigation rail plus one content column; forms remain single-column
  unless field relationships materially benefit from pairing.
- Expanded: use list-detail for customers, collections, notifications, and
  reports where selection is persistent.
- Large: dashboard cards use a 12-column grid; filters may live in a left panel
  and tables may add secondary columns.
- Foldables: treat a hinge or cutout as a hard gutter. Never place an input,
  chart label, dialog, or primary action across a display feature.
- Landscape mobile: preserve reachability and scroll; do not shrink controls to
  force all content above the fold.
- Pointer/keyboard layouts may add hover and shortcuts but must retain touch
  target size and a visible focus order.

Layout reads the safe area and on-screen keyboard insets. A sticky action must
not cover the last field, validation message, snackbar, or sync status.

### Density

Standard density is mandatory on mobile. A comfortable/compact table density
may be offered for desktop admin views, but row height remains at least 44 dp
and every actionable target remains 48 × 48 dp. Density never reduces type
below the defined scale.

## 18. Accessibility Standard

Vasool OS targets WCAG 2.2 Level AA across mobile and web. High-contrast mode
targets 7:1 for essential text where practical. Accessibility is an acceptance
criterion, not a post-release audit.

### Required behavior

- Interactive targets are at least 48 × 48 dp with adequate separation.
- Normal text meets 4.5:1 contrast; large text and essential graphical objects
  meet 3:1. Disabled controls remain identifiable but are not used to convey
  essential information.
- Color is never the only carrier of paid, pending, overdue, error, selected,
  chart-series, or sync status. Pair it with text, icon, shape, or pattern.
- Every control has an accessible name, role, current value/state, and hint
  where the consequence is not obvious.
- Reading and traversal order match the visual/task order. Decorative icons and
  illustrations are excluded from the semantics tree.
- Keyboard focus is visible with a 3 px focus ring, is never clipped or covered,
  and returns to the invoking control when a dialog or sheet closes.
- All actions are keyboard-operable; tab order is logical; Escape closes
  dismissible overlays; Enter/Space activates the focused control.
- Content supports 200% text resizing and platform font scaling without loss of
  information or horizontal page scrolling. Amounts may wrap with their
  currency label; they must not silently truncate.
- English and Tamil labels are tested with real strings. Never bake text into
  images. Locale, number, currency, date, and plural rules come from the
  localization layer.
- System bold text, high contrast, reduced motion, screen-reader, orientation,
  and magnification preferences are respected.
- Authentication does not require memory, transcription, or puzzle-solving as
  its only method; password managers and paste remain supported.

### Financial error prevention

Before recording or adjusting money, show customer, amount, date, method, and
the resulting status. Destructive or irreversible operations require explicit
confirmation and describe the consequence. After commit, provide a receipt or
record identifier and a clear authorized correction path. Never present an
optimistic “synced” state before server acknowledgement.

### Accessibility checklist

- [ ] Screen-reader labels and announcements describe loading, offline, saved,
      synced, conflict, success, and error states.
- [ ] Focus order and focus restoration pass keyboard and switch-control tests.
- [ ] 200% text and largest supported platform text scale do not hide actions.
- [ ] Light, dark, and both high-contrast modes pass automated contrast checks.
- [ ] Touch targets and gesture alternatives are verified.
- [ ] Charts have a data table, textual summary, and non-color series markers.
- [ ] Errors identify the field, cause, and recovery action in text.
- [ ] Tamil copy is reviewed by a fluent speaker and tested for clipping.
- [ ] Motion and flashing comply with reduced-motion and seizure-safety rules.
- [ ] A real-device screen-reader pass is included in release acceptance.

## 19. Screen Templates

Templates define information hierarchy and behavior, not fixed mockups. Every
template includes loading, empty, offline, stale, error, permission-denied, and
content states where applicable.

### Splash

Show the centered brand mark, product name, and one accessible progress
indicator on the background surface. Route as soon as secure session and local
database readiness are known; do not wait for network sync. Replace indefinite
waiting with a recoverable error after the startup budget is exceeded.

### Login

Use a centered form, maximum 480 dp wide: logo, heading, business/user
identifier, password, forgot-password, primary sign-in action, and security
support. Keep validation near fields plus an error summary. On wide screens,
optional brand content occupies a separate pane but never displaces the form.

### Dashboard

Order content by work urgency: app bar with business/branch and sync state,
period selector, KPI cards, today/pending work, quick actions, trends, and
recent activity. Compact layouts stack sections; medium uses two columns;
expanded uses the 12-column grid. A chart always has a table/detail route.

### Customer list

App bar, persistent search, filter/sort controls, active filter chips, result
count, customer list, and add action where permitted. Compact uses a full-screen
detail route; expanded uses a 5/7 or 4/8 list-detail split. Search results keep
their query and scroll position after returning.

### Customer details

Identity and lifecycle state precede contact details, next expected collection,
balance, collection plan, activity timeline, notes/documents, and authorized
actions. Separate expected schedules from recorded collections. Sticky actions
must not obscure audit or offline status.

### Add/edit customer

Use task-based sections: identity, contact/address, collection plan, assignment,
notes/documents, then review. Show progress for long forms but allow direct
error navigation. Draft locally, preserve entered values after validation or
connectivity failure, and mark required/optional fields explicitly.

### Collection

Lead with verified customer identity, expected amount/status, amount input,
payment method, date/time, notes, and a review/record action. Partial, missed,
adjustment, and custom-amount paths name their consequence. Confirmation shows
local-save and sync state independently. Numeric keyboard entry must retain an
accessible non-keyboard alternative.

### Reports

Report type, date/scope filters, KPI summary, chart/table switch, exact data
table, and export action. Compact screens use filter sheets; large screens use
a persistent filter panel. Show generation time, timezone, currency, included
status definitions, and whether data is final.

### Notifications

Group by today/earlier with unread count and meaningful category icon plus text.
Provide filter, mark-read, and destination actions. High-priority security
alerts cannot be visually confused with collection reminders.

### Profile

Identity, role/business context, contact information, trusted devices/sessions,
security actions, and sign out. Sensitive changes require re-authentication and
announce whether they affect other sessions.

### Settings

Group appearance, language, notifications, security, backup/data, privacy, and
about. Each row states current value. Destructive account/data actions are
separated, permission-gated, and never placed beside routine toggles.

## 20. Component State Matrix

Every interactive component specification and design variant must cover:

| State | Required treatment |
|---|---|
| Default | Normal surface, label, icon, and semantics |
| Hover | Pointer-only state layer; no layout shift |
| Focused | 3 px visible focus ring and preserved contrast |
| Pressed | Immediate state feedback |
| Selected | Text/icon/shape in addition to color |
| Loading | Prevent duplicate action; retain accessible label |
| Disabled | Non-interactive, visibly distinct, reason exposed when needed |
| Error | Error text/icon and recovery; never color alone |
| Offline | Local availability and consequence stated |
| Pending sync | Saved locally, queued state stated |
| Conflict | Blocking explanation and safe resolution route |
| Success | Accurate committed state and next action |

## 21. Developer Handoff

### Source of truth

Designs reference semantic token names from
`branding/design-tokens/vasool.tokens.json`. Raw hex values, arbitrary spacing,
and one-off shadows are prohibited in production designs and implementations.
Platform adapters may transform token syntax but not token meaning.

### Required design annotation

Each handed-off flow includes:

1. component and variant names;
2. token references and grid/container behavior;
3. all interactive, validation, permission, connectivity, and sync states;
4. content rules and real English/Tamil examples;
5. focus order, semantics, announcements, keyboard shortcuts, and reduced-motion
   behavior;
6. compact, medium, expanded, and relevant foldable behavior;
7. data formatting, timezone, currency, rounding, and zero/unknown rules;
8. acceptance criteria and analytics event intent without customer PII.

Components must be consumed from the shared library. A feature-specific
variation is proposed to the system first when it is likely to recur. An
exception documents owner, reason, expiry, and migration path.

### Handoff acceptance

- Tokens resolve in all four theme modes.
- Component properties map one-to-one between design and platform naming.
- Constraints/reflow are demonstrated, not described only by screenshots.
- Copy is final or explicitly owned; no lorem ipsum or invented financial data.
- Empty/error/offline/sync/conflict states are attached to the primary flow.
- Accessibility and input-mode behavior are testable.
- Design QA occurs at compact and expanded widths, light/dark modes, and maximum
  supported text scale before release.

## 22. Figma Organization and Governance

Use a team library named **Vasool OS Design System** with these pages:

1. `00 Cover & Release Notes`
2. `01 Foundations`
3. `02 Components`
4. `03 Patterns`
5. `04 Templates — Mobile`
6. `05 Templates — Responsive & Admin`
7. `06 Playground`
8. `90 Deprecated`
9. `99 Archive`

### Variables and styles

- Collections: `Primitive`, `Semantic Color`, `Typography`, `Spacing & Size`,
  `Radius & Border`, `Elevation`, `Motion`, and `Layout`.
- `Semantic Color` modes: Light, Dark, High Contrast Light, High Contrast Dark.
- Variable names mirror the JSON token path.
- Components use semantic variables only; primitives are restricted to token
  maintainers.
- Component naming follows `DS/Family/Variant`, for example
  `DS/Button/Primary`; properties use `size`, `state`, `icon`, `loading`, and
  relevant semantic options.
- Product patterns use `Pattern/Domain/Name`; screen templates use
  `Template/Platform/Name`.

### Change control

Small additive changes require design-system review and a minor token/library
version. Breaking token meaning, removing a variant, or changing component
anatomy requires an ADR, migration notes, deprecation period, and major version.
Branch changes in Figma, review with design/Flutter/web/accessibility owners,
publish release notes, then update the repository token file in the same
release. Deprecated assets move to page 90 with replacement and removal date.

## 23. Quality and Release Checklist

- [ ] Brand, semantic color, typography, spacing, radius, elevation, icon, and
      motion tokens are used consistently.
- [ ] Light, dark, and high-contrast visual regression baselines are approved.
- [ ] All component states in the state matrix exist and are documented.
- [ ] Responsive layouts are verified at 320, 600, 840, 1200, and 1600 dp plus
      a simulated hinge.
- [ ] Offline, pending-sync, conflict, and stale-data meaning is consistent.
- [ ] Monetary values, dates, timezones, and report scope are unambiguous.
- [ ] Accessibility checklist passes automated and manual tests.
- [ ] Performance avoids unbounded animation, oversized imagery, and excessive
      above-the-fold charting.
- [ ] Design tokens and Figma variables match by version and name.
- [ ] Design QA differences are fixed or recorded as approved exceptions.

## 24. References

Normative product behavior comes from Vasool OS product, architecture, security,
and API documents. External baselines are:

- WCAG 2.2 for perceivable, operable, understandable, and robust interfaces.
- Material 3 as interaction inspiration, adapted to Vasool OS semantics.
- Platform accessibility guidance for Android, iOS, web, and desktop.
- Flutter adaptive/responsive guidance for constraint-driven layouts.

If an external guideline conflicts with a safety, legal, or financial-integrity
requirement, use the safer behavior and record the decision.

## Document Version

Version: 1.0

Status: Approved

Last Updated: 2026-07-24

Owner: Vasool OS Product & Design

Next Review: 2026-10-24
