import 'package:drift/drift.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/account/data/models/accounts_table.dart';
import 'package:woolet/features/category/data/models/categories_table.dart';
import 'package:woolet/features/transaction/data/models/transactions_table.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';

part 'transaction_dao.g.dart';

@DriftAccessor(tables: [Transactions, Accounts, Categories])
class TransactionDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionDaoMixin {
  TransactionDao(super.attachedDatabase);

  Stream<List<TransactionRow>> watchTransactions() {
    final query = select(transactions)
      ..orderBy([
        (row) => OrderingTerm.desc(row.date),
        (row) => OrderingTerm.desc(row.id),
      ]);
    return query.watch();
  }

  Future<void> save(TransactionDetails details, {int? id}) =>
      transaction(() async {
        await _validate(details);
        final entry = TransactionsCompanion.insert(
          type: details.type,
          amountMinor: details.amountMinor,
          currency: details.currency,
          accountId: details.accountId,
          categoryId: Value(details.categoryId),
          destinationAccountId: Value(details.destinationAccountId),
          destinationAmountMinor: Value(details.destinationAmountMinor),
          date: details.date.toIso8601String().split('T').first,
          note: details.note,
        );

        if (id != null) {
          await _reverseBalances(id);
          await (update(
            transactions,
          )..where((row) => row.id.equals(id))).write(entry);
        } else {
          await into(transactions).insert(entry);
        }
        await _adjustBalance(
          details.accountId,
          details.type == TransactionType.income
              ? details.amountMinor
              : -details.amountMinor,
        );
        if (details.destinationAccountId case final destination?) {
          await _adjustBalance(destination, details.destinationAmountMinor!);
        }
      });

  Future<void> deleteTransaction(int id) => transaction(() async {
    await _reverseBalances(id);
    final count = await (delete(
      transactions,
    )..where((row) => row.id.equals(id))).go();
    if (count != 1) throw StateError('Transaction not found: $id');
  });

  // Reverse stored amounts so a change of exchange rate cannot affect the undo.
  Future<void> _reverseBalances(int id) async {
    final previous = await (select(
      transactions,
    )..where((row) => row.id.equals(id))).getSingle();
    await _adjustBalance(
      previous.accountId,
      previous.type == TransactionType.income
          ? -previous.amountMinor
          : previous.amountMinor,
    );
    if (previous.destinationAccountId case final destination?) {
      await _adjustBalance(destination, -previous.destinationAmountMinor!);
    }
  }

  Future<AccountRow> _account(int id) =>
      (select(accounts)..where((row) => row.id.equals(id))).getSingle();

  Future<void> _validate(TransactionDetails details) async {
    final source = await _account(details.accountId);
    if (details.amountMinor <= 0 ||
        details.amountMinor > 99999999999999 ||
        source.currency != details.currency) {
      throw ArgumentError('Invalid amount or source currency');
    }
    final destinationId = details.destinationAccountId;
    final categoryType = details.type.categoryType;
    if (categoryType == null) {
      if (destinationId == null ||
          destinationId == source.id ||
          details.categoryId != null) {
        throw ArgumentError('A transfer requires two distinct accounts');
      }
      final destination = await _account(destinationId);
      final credit = source.currency.convertMinor(
        details.amountMinor,
        destination.currency,
      );
      if (credit <= 0 || credit != details.destinationAmountMinor) {
        throw ArgumentError('Invalid transfer credit');
      }
    } else {
      final categoryId = details.categoryId;
      if (categoryId == null ||
          destinationId != null ||
          details.destinationAmountMinor != null) {
        throw ArgumentError('Expected one account and a category');
      }
      final category = await (select(
        categories,
      )..where((row) => row.id.equals(categoryId))).getSingle();
      if (category.type != categoryType) {
        throw ArgumentError('Invalid category type');
      }
    }
  }

  Future<void> _adjustBalance(int id, int delta) async {
    final query = update(accounts)..where((row) => row.id.equals(id));
    final count = await query.write(
      AccountsCompanion.custom(
        balanceMinor: accounts.balanceMinor + Constant(delta),
      ),
    );
    if (count != 1) throw StateError('Account not found: $id');
  }
}
