# Woolet

Woolet is a Flutter personal finance app for Android and iOS.

**Never build APKs.** aslanDos builds them himself. A request to test means
running tests and static analysis without building an APK.

## Before editing

- Check `git status --short` and inspect the relevant diff. Preserve existing
  work, including untracked files. Keep unrelated refactoring, formatting and
  dependency upgrades out of the change.
- Read the closest implementation and its tests under `test/`. For a bug,
  reproduce it with a failing regression test when feasible, then verify the
  fix with the same test. Cover new behavior and its most likely failure case.
- Use synthetic data in tests. Keep real financial records, notes,
  credentials and tokens out of logs, test fixtures and screenshots.

## Architecture and UI

- Before building or changing any screen or widget, read and follow
  [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md). Section 7 also describes the feature
  architecture. Use `lib/features/category/` as a reference for new features.
- Keep widgets focused on rendering and user actions. Cubits use domain
  repository contracts. Map rows in repository implementations and keep
  queries and atomic writes in Drift DAOs. Wire dependencies in
  `lib/app/dependency_injection.dart`. Close subscriptions with their Cubit.
- Reuse `lib/shared/widgets/`, theme tokens and `AppIcons`. When changing a
  shared component, check its callers across features. For layout changes,
  exercise narrow widths, long labels or amounts, and both themes as relevant.
- For async forms, prevent duplicate submissions, retain input on failure and
  check that the context is still mounted before navigating after an await.

## Financial correctness

- Keep money in integer minor units through parsing, storage and arithmetic.
  Reuse `lib/shared/formatters/amount_parser.dart` and
  `AccountCurrency.convertMinor`. Test rounding and boundary amounts when
  changing these paths. Never add balances in different currencies directly.
- Validate writes in the data layer even when the UI validates input. Income
  and expenses need a matching category. Transfers need distinct accounts,
  no category and a positive credit in the destination currency.
- In `TransactionDao`, write the transaction and all balance changes in one
  Drift transaction. On edit or delete, reverse the original stored amounts
  on the original accounts. Recalculating with a new rate changes history.
- For changes to this flow, assert the saved row and affected balances after
  create, edit and delete. Include a cross-currency transfer and a failed
  write that rolls back both sides. See
  `test/features/transaction/transaction_repository_test.dart`.
- Preserve `RecordInUse` protection for linked categories and accounts,
  including transfer destinations. Keep transaction dates as local calendar
  dates (`yyyy-MM-dd`) without UTC conversion.

## Storage and upgrades

- For schema changes, increment `schemaVersion` in
  `lib/app/database/app_database.dart` and implement the upgrade path from
  supported older versions. Treat persisted enum names, preference keys and
  import IDs as data contracts. Migrate existing values when renaming them.
- Test fresh creation and upgrades with existing rows. Reopen the database
  and verify IDs, links and balances. Never clear user data to fix an upgrade.
  Keep legacy imports and their completion markers atomic and safe to retry.
- After changing Drift definitions, run `dart run build_runner build`.
  Review and include the relevant tracked `*.g.dart` changes. Never hand-edit
  generated files.

## Verification

Run commands from the repository root. Use `flutter pub get` first if
dependencies are missing or changed.

1. Format only the Dart source and test files you edited with `dart format`.
2. Run focused tests while iterating, for example
   `flutter test --no-pub test/features/transaction/transaction_repository_test.dart`.
3. For code changes or a test request, run `flutter analyze --no-pub` and
   `flutter test --no-pub`. Investigate failures without weakening assertions
   or suppressing diagnostics to get a pass.
4. For asset changes, verify references and inspect the resulting assets.
   For launcher icons, check Android mipmap sizes and iOS AppIcon entries,
   dimensions and absence of an alpha channel in the iOS PNGs.
5. Review the final diff and run `git diff --check`. Report what changed,
   which checks passed or failed and any remaining device-only checks.
