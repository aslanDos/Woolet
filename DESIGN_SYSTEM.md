# Woolet — design system and feature architecture

Read this before building or changing any UI in this app. It describes the
look the product owner approved and the structure to follow for new features.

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

### Icons

- Use [AppIcons](lib/shared/icons/app_icons.dart) for every icon supplied by Woolet. For a new icon, add the Lucide SVG to `assets/icons/lucide/` and register its path in `AppIcons`. Pass the constant to shared widgets or render it with `SvgPicture.asset`. Keep raw SVG paths in the registry and avoid `Icons` and `CupertinoIcons` for icons supplied by the app.
- Use shared widgets for recurring icon roles, including `AppRowIcon` for leading form icons and `AppTrailingChevron` for trailing arrows. Use `AppSizes` for icon dimensions and tint SVGs from the active theme. Keep decorative icons out of accessibility semantics and give icon-only buttons a localized tooltip.
- Currency signs are text. Use `AmountField` for amounts and `AppRowIcon.symbol` for the leading currency badge. Illustrations and the icons built into framework controls such as `showDatePicker` are outside the registry.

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
| Top-level tab title | `headlineLarge`, 32 w700 |
| Form row label | `titleSmall`, 14 w600 |
| Prominent amount | `amountLarge`, 32 w700 with tabular digits |

## 4. Components (reuse, do not re-invent)

All in `lib/shared/widgets/` unless noted.

| Component | Use |
|---|---|
| [AppEmptyState](lib/shared/widgets/app_empty_state.dart) | Centre the 120 dp muted fox and a short, context-specific message in the available space after an empty result. Use a 12 dp gap and `onSurfaceVariant` for the caption. |
| [AppTabHeader](lib/shared/widgets/app_tab_header.dart) | Leading title for top-level tabs, with a minimum height of 48 and an optional trailing action. |
| [AmountField](lib/shared/widgets/amount_field.dart) | Currency entry. Centre the number and currency symbol together, with the symbol directly after the number. Start at `0` and restore it when the field is cleared. |
| [AccountSelector](lib/shared/widgets/account_selector.dart) | Account name, balance, and trailing chevron. Use the same row when composing a pair of transfer accounts. |
| [AppSelectionRow](lib/shared/widgets/app_selection_row.dart) | Shared layout for selector rows, including [DateSelector](lib/shared/widgets/date_selector.dart) and the currency row. |
| [AppTextField](lib/shared/widgets/app_text_field.dart) | Text entry for names and notes, with an optional leading icon. |
| [AppRowIcon](lib/shared/widgets/app_row_icon.dart) and [AppTrailingChevron](lib/shared/widgets/app_trailing_chevron.dart) | Shared leading icon container and trailing affordance. Use the same dimensions and alignment across form rows. |
| [SaveButton](lib/shared/widgets/save_button.dart) | Primary Save action. The form owns validation, submission, and placement. |

Field labels stay inside an empty input, including on focus. The app theme
sets `FloatingLabelBehavior.never`. When `AmountField` or `AppTextField` receives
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

- Use [AppSegmentedControl](lib/shared/widgets/app_segmented_control.dart) for
  type selectors. It moves one sliding highlight as the selection changes.
- Use [AppIconPicker](lib/shared/widgets/app_icon_picker.dart) for grouped
  icon selection. Scroll groups horizontally in one surface with up to three
  rows. Only the selected icon has a tinted background and outline.
- Use [AppOptionPicker](lib/shared/widgets/app_option_picker.dart) for transaction
  categories and color swatches. Tapping an option centres it. While scrolling,
  update the selection as each option passes through the centre. Enlarge the
  active tile and give one light haptic response per selection change.
  Animate the caption for icon options. Color swatches have no visual caption.
- When switching to a transfer, reveal both account rows in one card. The top
  row is the source and the bottom row is the destination. Centre the swap
  control between the rows and keep its touch target at least 48 × 48 dp.
- Respect the system setting for reduced motion in selection and swap
  animations.

## 7. Feature architecture

Use [category](lib/features/category/) as the Clean Architecture reference for
new features under `lib/features/`. Create each folder as its responsibility
appears in the feature.

```text
category/
├── cubit/
│   └── categories_cubit.dart
├── data/
│   ├── category_repository_impl.dart
│   ├── datasource/
│   │   ├── category_local_data_source.dart
│   │   └── default_categories.dart
│   └── models/
│       ├── categories_table.dart
│       └── category_dao.dart
├── domain/
│   ├── category.dart
│   └── category_repository.dart
├── presentation/
│   └── category_style.dart
└── widgets/
```

- **`domain/`** holds immutable entities, domain types, and repository contracts.
  Use `Equatable` for entities and include all fields that define value equality
  in `props`. Keep domain types independent of Flutter, Drift, and storage APIs.
- **`data/`** holds the repository implementation in `<feature>_repository_impl.dart`.
  Implement the domain contract and map storage rows to domain entities at this boundary.
- **`data/datasource/`** holds storage adapters such as `<feature>_local_data_source.dart`.
  The local data source coordinates storage, initial data, and any import of legacy data.
- **`data/models/`** holds persistence models, Drift table definitions, and
  `<feature>_dao.dart`. Keep database queries, ordering, and transactions in the DAO.
- **`cubit/`** holds state and actions. Inject the domain repository contract
  into the Cubit and let it manage subscriptions and loading, success, and error states.
- **`presentation/`** holds UI mappings such as display labels, icon assets,
  and palette colors. **`widgets/`** holds feature-specific UI that reads Cubit
  state, sends user actions, and composes shared widgets.

Keep source dependencies pointing toward the domain. Widgets use the Cubit and
domain types, and the Cubit uses the repository contract. At runtime the
repository implementation delegates to the data source, which calls the DAO.
Wire the chain in [dependency injection](lib/app/dependency_injection.dart)
by binding the implementation to the domain contract. Register Drift tables
and DAOs in [AppDatabase](lib/app/database/app_database.dart).
