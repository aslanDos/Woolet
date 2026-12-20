# Woolet — design system for new screens

Read this before building or changing any UI in this app. It describes the
look the product owner approved.

Reference screens (copy their structure):

| Pattern | File |
|---|---|
| Modal form with editable fields and a primary action | [TransactionFormSheet](lib/features/transaction/widgets/transaction_form_sheet.dart) |

## 0. One job — one component (mandatory)

Screens must not look different from each other. Every recurring UI job has
exactly one shared component; a feature never builds its own variant. If the
shared one cannot do something, extend it in `lib/shared/widgets/` (one change
for the whole app) instead of copying it into the feature.

## 1. Tokens

Use `Theme.of(context).colorScheme` and theme extensions for colors. Use
`AppSpacings`, `AppSizes`, and `AppRadiuses` for shared dimensions.

| Role | Theme color |
|---|---|
| Modal form background | `surfaceContainerLow` |
| Form row and input surfaces | `surface` |
| Neutral icon backgrounds | `surfaceContainer` |
| Neutral icons, trailing chevrons, and secondary labels | `onSurfaceVariant` |
| Subtle focus outline | `outlineVariant` |

## 2. Spacing and shape

| Thing | Value |
|---|---|
| Screen side padding | 16 |
| List top / bottom padding | 8 / 24–32 |
| Gap between sections | 24 (20 inside sheets) |
| Gap between fields in one sheet section | 8 |
| Gap between repeated cards | 12 |
| Row padding | horizontal 16, vertical 10–12, min height 52 |
| Leading icon container in a form row | 32 × 32, radius 10, gap to label 10 |
| Trailing chevron in a form row | 16 × 16, inset 16 from trailing edge |
| Card radius | 22–24 (hero cards) |
| Small radius | 14 (buttons, inputs, tinted cells), 9–10 (icon squares) |
| Pills / chips | radius 20, padding 14×9 |

No shadows except one soft shadow on a hero card:
`BoxShadow(color: black 4%, blurRadius: 24, offset: (0, 8))`.

## 3. Typography

System font via the theme (Manrope). Localized copy, sentence case — never use ALL CAPS or `.toUpperCase()` in UI labels, ARB strings, or section captions.

| Role | Size / weight |
|---|---|
| Page title in an app bar | 16 w600, centred |
| Big tab title (Services) | 28 w600 |
| Form row label | `titleSmall`, 14 w600 |
| Prominent amount | `amountLarge`, 32 w700 with tabular digits |

## 4. Components (reuse, do not re-invent)

All in `lib/shared/widgets/` unless noted.

| Component | Use |
|---|---|
| [AmountField](lib/shared/widgets/amount_field.dart) | Currency entry. Centre the number and currency symbol together, with the symbol directly after the number. Start at `0` and restore it when the field is cleared. |
| [AccountSelector](lib/shared/widgets/account_selector.dart) | Account name, balance, and trailing chevron. Use the same row when composing a pair of transfer accounts. |
| [DateSelector](lib/shared/widgets/date_selector.dart) and [NoteField](lib/shared/widgets/note_field.dart) | Date selection and note entry with consistent row alignment and typography. |
| [AppRowIcon](lib/shared/widgets/app_row_icon.dart) and [AppTrailingChevron](lib/shared/widgets/app_trailing_chevron.dart) | Shared leading icon container and trailing affordance. Use the same dimensions and alignment across form rows. |
| [SaveButton](lib/shared/widgets/save_button.dart) | Primary Save action. The form owns validation, submission, and placement. |

Field labels stay inside an empty input, including on focus. The app theme
sets `FloatingLabelBehavior.never`. When `AmountField` or `NoteField` receives
focus, show a 1 dp `outlineVariant` border. Tapping outside clears focus.

## 5. Modal forms

- Keep the drag handle and centred title above a scrollable form body. Place
  the close button in the header and the primary action below the scroll area.
- Keep the sheet height stable when the form changes mode. Cap the height to
  the available space and let the body scroll. The transaction form uses a
  preferred height of 580 dp.
- Respect the bottom safe area. When the keyboard is open, leave 12 dp between
  the keyboard and the primary action.

## 6. Selection and motion

- Use one sliding highlight for the active option in a segmented control. The
  highlight moves when the selection changes.
- In the [transaction category picker](lib/features/transaction/widgets/transaction_category_picker.dart),
  snap the chosen category to the centre. Make the active icon larger, animate
  the label change, and give one light haptic response per selection change.
- When switching to a transfer, reveal both account rows in one card. The top
  row is the source and the bottom row is the destination. Centre the swap
  control between the rows and keep its touch target at least 48 × 48 dp.
- Respect the system setting for reduced motion in selection and swap
  animations.
