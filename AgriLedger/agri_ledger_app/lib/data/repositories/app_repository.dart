// lib/data/repositories/app_repository.dart
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../local/local_database.dart';
import '../models/employee_models.dart';
import '../remote/supabase_sync_service.dart';
import 'package:drift/drift.dart' show Value;

class AppRepository {
  final LocalDatabase _local;
  final SupabaseSyncService _supabaseSync;
  final _uuid = const Uuid();

  AppRepository(
      {required LocalDatabase local, required SupabaseSyncService supabaseSync})
      : _local = local,
        _supabaseSync = supabaseSync;

  // ── Connectivity check ────────────────────────────────────────
  Future<bool> get _isOnline async {
    try {
      final result = await Connectivity().checkConnectivity();
      return result.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return false; // Assume offline if check fails
    }
  }

  // ──────────────────────────────────────────────────────────────
  // PARTIES
  // ──────────────────────────────────────────────────────────────

  Future<List<PartiesTableData>> getParties({String? type, String? search}) =>
      _local.getAllParties(type: type, search: search);

  Stream<List<PartiesTableData>> watchParties({String? type}) =>
      _local.watchAllParties(type: type);

  Future<PartiesTableData?> getPartyById(String id) => _local.getPartyById(id);

  Stream<PartiesTableData?> watchPartyById(String id) =>
      _local.watchPartyById(id);

  Future<String> createParty({
    required String name,
    required String partyType,
    String? phone,
    String? village,
    String? notes,
  }) async {
    final id = _uuid.v4();
    final now = _nowUtcIso();

    final companion = PartiesTableCompanion.insert(
      id: id,
      name: name,
      partyType: partyType,
      phone: Value(phone),
      village: Value(village),
      notes: Value(notes),
      isActive: const Value(true),
      createdAt: now,
      updatedAt: now,
    );

    await _local.upsertParty(companion);

    final payload = {
      'id': id,
      'name': name,
      'partyType': partyType,
      'phone': phone,
      'village': village,
      'notes': notes,
      'isActive': true,
      'createdAt': now,
      'updatedAt': now,
    };

    await _pushOrQueue(
      entityType: 'party',
      entityId: id,
      operation: 'insert',
      payload: payload,
      pushAction: () => _supabaseSync.pushParty(payload),
      onSynced: (ts) => _local.updatePartyById(
          id, PartiesTableCompanion(syncedAt: Value(ts))),
    );

    return id;
  }

  Future<void> updateParty(
    String id, {
    required String name,
    required String partyType,
    String? phone,
    String? village,
    String? notes,
  }) async {
    final now = _nowUtcIso();
    final existing = await _local.getPartyById(id);
    if (existing == null) {
      throw StateError('Party not found');
    }

    await _local.updatePartyById(
      id,
      PartiesTableCompanion(
        name: Value(name),
        partyType: Value(partyType),
        phone: Value(phone),
        village: Value(village),
        notes: Value(notes),
        updatedAt: Value(now),
        syncedAt: const Value(null),
      ),
    );

    final payload = {
      'id': id,
      'name': name,
      'partyType': partyType,
      'phone': phone,
      'village': village,
      'notes': notes,
      'isActive': existing.isActive,
      'createdAt': existing.createdAt,
      'updatedAt': now,
    };

    await _pushOrQueue(
      entityType: 'party',
      entityId: id,
      operation: 'update',
      payload: payload,
      pushAction: () => _supabaseSync.pushParty(payload),
      onSynced: (ts) => _local.updatePartyById(
          id, PartiesTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<void> deleteParty(String id) async {
    await _local.softDeleteParty(id);
    final payload = {'id': id, 'isActive': false, 'updatedAt': _nowUtcIso()};
    await _pushOrQueue(
      entityType: 'party',
      entityId: id,
      operation: 'delete',
      payload: payload,
      pushAction: () => _supabaseSync.deleteParty(id),
      onSynced: (ts) => _local.updatePartyById(
          id, PartiesTableCompanion(syncedAt: Value(ts))),
    );
  }

  // ──────────────────────────────────────────────────────────────
  // TRANSACTIONS
  // ──────────────────────────────────────────────────────────────

  Future<List<TransactionsTableData>> getTransactions({
    String? partyId,
    String? txnType,
    DateTime? from,
    DateTime? to,
  }) =>
      _local.getTransactions(
        partyId: partyId,
        txnType: txnType,
        from: from,
        to: to,
      );

  Stream<List<TransactionsTableData>> watchRecentTransactions() =>
      _local.watchRecentTransactions();

  Stream<List<TransactionsTableData>> watchTransactionsForParty(
          String partyId) =>
      _local.watchTransactionsForParty(partyId);

  Future<String> createTransaction({
    required String partyId,
    required String txnType,
    String? commodity,
    double? quantityKg,
    double? ratePerKg,
    required double amount,
    String paymentMode = 'cash',
    String? notes,
    String? voiceRaw,
    DateTime? entryDate,
  }) async {
    final id = _uuid.v4();
    final now = _nowUtcIso();
    final dateStr =
        (entryDate ?? DateTime.now()).toIso8601String().substring(0, 10);
    final direction = _directionForType(txnType);

    await _local.upsertTransaction(TransactionsTableCompanion.insert(
      id: id,
      partyId: partyId,
      txnType: txnType,
      commodity: Value(commodity),
      quantityKg: Value(quantityKg),
      ratePerKg: Value(ratePerKg),
      amount: amount,
      direction: direction,
      paymentMode: Value(paymentMode),
      notes: Value(notes),
      voiceRaw: Value(voiceRaw),
      entryDate: dateStr,
      createdAt: now,
      updatedAt: now,
    ));

    final payload = {
      'id': id,
      'partyId': partyId,
      'txnType': txnType,
      'commodity': commodity,
      'quantityKg': quantityKg,
      'ratePerKg': ratePerKg,
      'amount': amount,
      'direction': direction,
      'paymentMode': paymentMode,
      'notes': notes,
      'voiceRaw': voiceRaw,
      'entryDate': dateStr,
      'createdAt': now,
      'updatedAt': now,
    };

    await _pushOrQueue(
      entityType: 'transaction',
      entityId: id,
      operation: 'insert',
      payload: payload,
      pushAction: () => _supabaseSync.pushTransaction(payload),
      onSynced: (ts) => _local.updateTransactionById(
          id, TransactionsTableCompanion(syncedAt: Value(ts))),
    );

    return id;
  }

  Future<void> updateTransaction({
    required String id,
    required String partyId,
    required String txnType,
    String? commodity,
    double? quantityKg,
    double? ratePerKg,
    required double amount,
    String paymentMode = 'cash',
    String? notes,
    DateTime? entryDate,
  }) async {
    final now = _nowUtcIso();
    final dateStr =
        (entryDate ?? DateTime.now()).toIso8601String().substring(0, 10);
    final direction = _directionForType(txnType);
    final existing = await _local.getTransactionById(id);
    if (existing == null) {
      throw StateError('Transaction not found');
    }

    await _local.updateTransactionById(
      id,
      TransactionsTableCompanion(
        partyId: Value(partyId),
        txnType: Value(txnType),
        commodity: Value(commodity),
        quantityKg: Value(quantityKg),
        ratePerKg: Value(ratePerKg),
        amount: Value(amount),
        direction: Value(direction),
        paymentMode: Value(paymentMode),
        notes: Value(notes),
        entryDate: Value(dateStr),
        updatedAt: Value(now),
        syncedAt: const Value(null),
      ),
    );

    final payload = {
      'id': id,
      'partyId': partyId,
      'txnType': txnType,
      'commodity': commodity,
      'quantityKg': quantityKg,
      'ratePerKg': ratePerKg,
      'amount': amount,
      'direction': direction,
      'paymentMode': paymentMode,
      'notes': notes,
      'entryDate': dateStr,
      'createdAt': existing.createdAt,
      'updatedAt': now,
    };

    await _pushOrQueue(
      entityType: 'transaction',
      entityId: id,
      operation: 'update',
      payload: payload,
      pushAction: () => _supabaseSync.pushTransaction(payload),
      onSynced: (ts) => _local.updateTransactionById(
          id, TransactionsTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<void> deleteTransaction(String id) async {
    await _local.softDeleteTransaction(id);
    await _pushOrQueue(
      entityType: 'transaction',
      entityId: id,
      operation: 'delete',
      payload: {'id': id},
      pushAction: () => _supabaseSync.deleteTransaction(id),
      onSynced: (ts) => _local.updateTransactionById(
          id, TransactionsTableCompanion(syncedAt: Value(ts))),
    );
  }

  // ──────────────────────────────────────────────────────────────
  // BALANCE & SUMMARY
  // ──────────────────────────────────────────────────────────────

  Future<double> getBalanceForParty(String partyId) =>
      _local.getBalanceForParty(partyId);

  Future<int> getBagsOutstanding(String partyId) =>
      _local.getBagsOutstandingForParty(partyId);

  Future<int> getTotalOutstandingBags() => _local.getTotalOutstandingBags();

  Future<Map<String, double>> getTodaySummary() => _local.getTodaySummary();

  // ──────────────────────────────────────────────────────────────
  // BAGS
  // ──────────────────────────────────────────────────────────────

  Future<List<BagMovementsTableData>> getBagMovements(String partyId) =>
      _local.getBagMovementsForParty(partyId);

  Stream<List<BagMovementsTableData>> watchRecentBagMovements() =>
      _local.watchRecentBagMovements();

  Stream<List<BagMovementsTableData>> watchBagMovementsForParty(
          String partyId) =>
      _local.watchBagMovementsForParty(partyId);

  Future<String> createBagMovement({
    required String partyId,
    required String movement,
    required int quantity,
    String? linkedTxnId,
    String? notes,
    DateTime? entryDate,
  }) async {
    final id = _uuid.v4();
    final now = _nowUtcIso();
    final dateStr =
        (entryDate ?? DateTime.now()).toIso8601String().substring(0, 10);

    await _local.upsertBagMovement(BagMovementsTableCompanion.insert(
      id: id,
      partyId: partyId,
      movement: movement,
      quantity: quantity,
      linkedTxnId: Value(linkedTxnId),
      notes: Value(notes),
      entryDate: dateStr,
      createdAt: now,
      updatedAt: now,
    ));

    final payload = {
      'id': id,
      'partyId': partyId,
      'movement': movement,
      'quantity': quantity,
      'linkedTxnId': linkedTxnId,
      'notes': notes,
      'entryDate': dateStr,
      'createdAt': now,
      'updatedAt': now,
    };

    await _pushOrQueue(
      entityType: 'bag_movement',
      entityId: id,
      operation: 'insert',
      payload: payload,
      pushAction: () => _supabaseSync.pushBagMovement(payload),
      onSynced: (ts) => _local.updateBagMovementById(
          id, BagMovementsTableCompanion(syncedAt: Value(ts))),
    );

    return id;
  }

  Future<void> updateBagMovement(BagMovementsTableData bag) async {
    final now = _nowUtcIso();
    final rowsAffected = await _local.updateBagMovementById(
      bag.id,
      BagMovementsTableCompanion(
        partyId: Value(bag.partyId),
        movement: Value(bag.movement),
        quantity: Value(bag.quantity),
        linkedTxnId: Value(bag.linkedTxnId),
        notes: Value(bag.notes),
        entryDate: Value(bag.entryDate),
        updatedAt: Value(now),
        syncedAt: const Value(null),
      ),
    );
    if (rowsAffected == 0) {
      throw StateError('Bag movement not found');
    }

    final payload = {
      'id': bag.id,
      'partyId': bag.partyId,
      'movement': bag.movement,
      'quantity': bag.quantity,
      'linkedTxnId': bag.linkedTxnId,
      'notes': bag.notes,
      'entryDate': bag.entryDate,
      'createdAt': bag.createdAt,
      'updatedAt': now,
      'isDeleted': bag.isDeleted,
    };

    await _pushOrQueue(
      entityType: 'bag_movement',
      entityId: bag.id,
      operation: 'update',
      payload: payload,
      pushAction: () => _supabaseSync.pushBagMovement(payload),
      onSynced: (ts) => _local.updateBagMovementById(
          bag.id, BagMovementsTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<void> deleteBagMovement(String id) async {
    // Soft-delete locally to preserve tombstone for sync
    await _local.softDeleteBagMovement(id);
    await _pushOrQueue(
      entityType: 'bag_movement',
      entityId: id,
      operation: 'delete',
      payload: {'id': id},
      pushAction: () => _supabaseSync.deleteBagMovement(id),
      onSynced: (ts) => _local.updateBagMovementById(
          id, BagMovementsTableCompanion(syncedAt: Value(ts))),
    );
  }

  // ──────────────────────────────────────────────────────────────
  // SYNC
  // ──────────────────────────────────────────────────────────────

  Stream<int> watchPendingSyncCount() => _local.watchPendingSyncCount();

  Future<bool> pingKeepAlive() => _supabaseSync.pingKeepAlive();

  String _nowUtcIso() => DateTime.now().toUtc().toIso8601String();

  bool _isLocalNewer(String? localIso, String? serverIso) {
    if (localIso == null || serverIso == null) return false;
    final localDt = DateTime.tryParse(localIso)?.toUtc();
    final serverDt = DateTime.tryParse(serverIso)?.toUtc();
    if (localDt != null && serverDt != null) {
      return localDt.isAfter(serverDt);
    }
    return localIso.compareTo(serverIso) > 0;
  }

  int _dependencyOrder(String entityType) => switch (entityType) {
        'party' || 'employee' || 'beneficiary' || 'contact' => 0,
        'transaction' ||
        'attendance' ||
        'employee_payment' ||
        'bank_payment' =>
          1,
        'bag_movement' => 2,
        _ => 3,
      };

  List<SyncQueueTableData> _sortSyncItemsByDependency(
      List<SyncQueueTableData> items) {
    final sorted = List<SyncQueueTableData>.from(items);
    sorted.sort((a, b) {
      final tierCmp = _dependencyOrder(a.entityType)
          .compareTo(_dependencyOrder(b.entityType));
      if (tierCmp != 0) return tierCmp;
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  Future<void> _markEntitySynced(
      SyncQueueTableData item, String syncedAt) async {
    if (item.entityType == 'party') {
      await _local.updatePartyById(
          item.entityId, PartiesTableCompanion(syncedAt: Value(syncedAt)));
    } else if (item.entityType == 'transaction') {
      await _local.updateTransactionById(
          item.entityId, TransactionsTableCompanion(syncedAt: Value(syncedAt)));
    } else if (item.entityType == 'bag_movement') {
      await _local.updateBagMovementById(
          item.entityId, BagMovementsTableCompanion(syncedAt: Value(syncedAt)));
    } else if (item.entityType == 'employee') {
      await _local.updateEmployeeById(
          item.entityId, EmployeesTableCompanion(syncedAt: Value(syncedAt)));
    } else if (item.entityType == 'attendance' && item.operation != 'delete') {
      await _local.updateAttendanceById(
          item.entityId, AttendancesTableCompanion(syncedAt: Value(syncedAt)));
    } else if (item.entityType == 'employee_payment' &&
        item.operation != 'delete') {
      await _local.updateEmployeePaymentById(item.entityId,
          EmployeePaymentsTableCompanion(syncedAt: Value(syncedAt)));
    } else if (item.entityType == 'beneficiary') {
      await _local.updateBeneficiaryById(item.entityId,
          BeneficiariesTableCompanion(syncedAt: Value(syncedAt)));
    } else if (item.entityType == 'contact') {
      await _local.updateContactById(
          item.entityId, ContactsTableCompanion(syncedAt: Value(syncedAt)));
    } else if (item.entityType == 'bank_payment') {
      await _local.updateBankPaymentById(
          item.entityId, BankPaymentsTableCompanion(syncedAt: Value(syncedAt)));
    }
  }

  Future<void> _tryPushParentsForFkFailures(
      List<SyncQueueTableData> fkItems) async {
    for (final item in fkItems) {
      try {
        final payload = jsonDecode(item.payload) as Map<String, dynamic>;
        final partyId = (payload['partyId'] ?? payload['party_id']) as String?;
        if (partyId != null && partyId.isNotEmpty) {
          final party = await _local.getPartyById(partyId);
          if (party != null) {
            await _supabaseSync.pushParty({
              'id': party.id,
              'name': party.name,
              'partyType': party.partyType,
              'phone': party.phone,
              'village': party.village,
              'notes': party.notes,
              'isActive': party.isActive,
              'createdAt': party.createdAt,
              'updatedAt': party.updatedAt,
            });
          }
        }
        final empId =
            (payload['employeeId'] ?? payload['employee_id']) as String?;
        if (empId != null && empId.isNotEmpty) {
          final emp = await _local.getEmployeeById(empId);
          if (emp != null) {
            await _supabaseSync.pushEmployee({
              'id': emp.id,
              'name': emp.name,
              'daily_wage_rate': emp.dailyWageRate,
              'phone': emp.phone,
              'email': emp.email,
              'aadhaar_number': emp.aadhaarNumber,
              'address': emp.address,
              'joining_date': emp.joiningDate,
              'employee_type': emp.employeeType,
              'team_group': emp.teamGroup,
              'is_active': emp.isActive,
              'left_date': emp.leftDate,
              'leave_reason': emp.leaveReason,
              'is_deleted': emp.isDeleted,
              'emergency_contact': emp.emergencyContact,
              'notes': emp.notes,
              'created_at': emp.createdAt,
              'updated_at': emp.updatedAt,
            });
          }
        }
        final benId =
            (payload['beneficiaryId'] ?? payload['beneficiary_id']) as String?;
        if (benId != null && benId.isNotEmpty) {
          final ben = await _local.getBeneficiaryById(benId);
          if (ben != null) {
            await _ensureBeneficiarySyncedBeforePayment(ben);
          }
        }
        final contactId =
            (payload['contactId'] ?? payload['contact_id']) as String?;
        if (contactId != null && contactId.isNotEmpty) {
          final contact = await _local.getContactById(contactId);
          if (contact != null) {
            await _ensureContactSyncedBeforePayment(contact);
          }
        }
      } catch (_) {
        // Ignore parent resolution error; retry result determines outcome
      }
    }
  }

  Future<SyncResult> syncNow({bool force = false}) async {
    if (!force && !await _isOnline) {
      return SyncResult(success: false, message: 'No internet connection');
    }

    final prefs = await SharedPreferences.getInstance();

    // 1. PUSH PENDING CHANGES (ordered by FK dependency, no 50-item starvation)
    final rawPending = await _local.getAllPendingSyncItems();
    final pending = _sortSyncItemsByDependency(rawPending);
    int pushed = 0;
    String? pushError;
    int pushFailedCount = 0;

    if (pending.isNotEmpty) {
      var pushResult = await _supabaseSync.processSyncQueueDetailed(pending);
      final acceptedQueueIds = Set<int>.from(pushResult.acceptedQueueIds);

      if (pushResult.fkFailedQueueIds.isNotEmpty) {
        final fkItems = pending
            .where((item) => pushResult.fkFailedQueueIds.contains(item.id))
            .toList();
        await _tryPushParentsForFkFailures(fkItems);
        final retryResult =
            await _supabaseSync.processSyncQueueDetailed(fkItems);
        acceptedQueueIds.addAll(retryResult.acceptedQueueIds);
        pushResult = SyncQueueProcessResult(
          acceptedQueueIds: acceptedQueueIds,
          acceptedEntityIds: {
            ...pushResult.acceptedEntityIds,
            ...retryResult.acceptedEntityIds,
          },
          failedErrors: {
            for (final e in pushResult.failedErrors.entries)
              if (!acceptedQueueIds.contains(e.key)) e.key: e.value,
            for (final e in retryResult.failedErrors.entries)
              if (!acceptedQueueIds.contains(e.key)) e.key: e.value,
          },
          firstError: retryResult.firstError ?? pushResult.firstError,
        );
      }

      final syncedNow = _nowUtcIso();
      for (final item in pending) {
        if (acceptedQueueIds.contains(item.id)) {
          await _local.removeSyncItem(item.id);
          await _markEntitySynced(item, syncedNow);
        } else {
          await _local.incrementSyncRetry(item.id);
        }
      }

      pushed = acceptedQueueIds.length;
      pushFailedCount = pushResult.failedErrors.length;
      if (pushFailedCount > 0) {
        pushError = pushResult.firstError;
      }
    }

    // 2. PULL CHANGES — with conflict resolution
    final lastSync = prefs.getString('last_sync_timestamp');
    final pullResult = await _supabaseSync.pullChangesDetailed(lastSync);
    final pulledData = pullResult.data;

    // Get current pending sync items to check for local-wins scenarios
    final currentPending = await _local.getAllPendingSyncItems();
    final pendingEntityIds = <String>{};
    final pendingEntityTimestamps = <String, String>{};
    for (final item in currentPending) {
      pendingEntityIds.add(item.entityId);
      try {
        final payload = jsonDecode(item.payload) as Map<String, dynamic>;
        final localUpdatedAt =
            (payload['updatedAt'] ?? payload['updated_at']) as String?;
        if (localUpdatedAt != null) {
          pendingEntityTimestamps[item.entityId] = localUpdatedAt;
        }
      } catch (_) {
        // Malformed payload — treat as no timestamp
      }
    }

    int pulled = 0;

    // ── MERGE PARTIES ──
    for (final p in pulledData['parties'] ?? const []) {
      try {
        final entityId = p['id'] as String;
        final serverIsActive = p['isActive'] == true || p['isActive'] == 1;

        if (pendingEntityIds.contains(entityId) && serverIsActive) {
          final serverUpdatedAt = p['updatedAt'] as String?;
          final localUpdatedAt = pendingEntityTimestamps[entityId];
          if (_isLocalNewer(localUpdatedAt, serverUpdatedAt)) {
            continue;
          }
        }

        await _local.upsertParty(_mapToPartyCompanion(p));
        if (!serverIsActive) {
          await _local.removeSyncQueueItemsForEntity('party', entityId);
        }
        pulled++;
      } catch (_) {
        // Skip malformed party
      }
    }

    // ── MERGE TRANSACTIONS ──
    for (final t in pulledData['transactions'] ?? const []) {
      try {
        final entityId = t['id'] as String;
        final serverIsDeleted = t['isDeleted'] == true || t['isDeleted'] == 1;

        if (pendingEntityIds.contains(entityId) && !serverIsDeleted) {
          final serverUpdatedAt = t['updatedAt'] as String?;
          final localUpdatedAt = pendingEntityTimestamps[entityId];
          if (_isLocalNewer(localUpdatedAt, serverUpdatedAt)) {
            continue;
          }
        }

        await _local.upsertTransaction(_mapToTxnCompanion(t));
        if (serverIsDeleted) {
          await _local.removeSyncQueueItemsForEntity('transaction', entityId);
        }
        pulled++;
      } catch (_) {
        // Skip malformed transaction
      }
    }

    // ── MERGE BAG MOVEMENTS ──
    for (final b in pulledData['bag_movements'] ?? const []) {
      try {
        final entityId = b['id'] as String;
        final serverIsDeleted = b['isDeleted'] == true || b['isDeleted'] == 1;

        if (pendingEntityIds.contains(entityId) && !serverIsDeleted) {
          final serverUpdatedAt = b['updatedAt'] as String?;
          final localUpdatedAt = pendingEntityTimestamps[entityId];
          if (_isLocalNewer(localUpdatedAt, serverUpdatedAt)) {
            continue;
          }
        }

        await _local.upsertBagMovement(_mapToBagCompanion(b));
        if (serverIsDeleted) {
          await _local.removeSyncQueueItemsForEntity('bag_movement', entityId);
        }
        pulled++;
      } catch (_) {
        // Skip malformed bag movement
      }
    }

    // ── MERGE EMPLOYEES ──
    for (final e in pulledData['employees'] ?? const []) {
      try {
        final entityId = e['id'] as String;
        final serverIsDeleted = e['isDeleted'] == true || e['isDeleted'] == 1;

        if (pendingEntityIds.contains(entityId) && !serverIsDeleted) {
          final serverUpdatedAt = e['updatedAt'] as String?;
          final localUpdatedAt = pendingEntityTimestamps[entityId];
          if (_isLocalNewer(localUpdatedAt, serverUpdatedAt)) {
            continue;
          }
        }

        await _local.upsertEmployee(_mapToEmployeeCompanion(e));
        if (serverIsDeleted) {
          await _local.removeSyncQueueItemsForEntity('employee', entityId);
        }
        pulled++;
      } catch (_) {
        // Skip malformed employee
      }
    }

    // ── MERGE ATTENDANCES ──
    for (final a in pulledData['attendances'] ?? const []) {
      try {
        final entityId = a['id'] as String;
        if (pendingEntityIds.contains(entityId)) {
          final serverUpdatedAt = a['updatedAt'] as String?;
          final localUpdatedAt = pendingEntityTimestamps[entityId];
          if (_isLocalNewer(localUpdatedAt, serverUpdatedAt)) {
            continue;
          }
        }

        final empId = a['employeeId'] as String?;
        final attDate = a['attendanceDate']?.toString().substring(0, 10);
        if (empId != null && attDate != null) {
          final dup =
              await _local.getAttendanceByEmployeeAndDate(empId, attDate);
          if (dup != null && dup.id != entityId) {
            if (pendingEntityIds.contains(dup.id) &&
                _isLocalNewer(pendingEntityTimestamps[dup.id],
                    a['updatedAt'] as String?)) {
              continue;
            }
            await _local.deleteAttendance(dup.id);
          }
        }

        await _local.upsertAttendance(_mapToAttendanceCompanion(a));
        pulled++;
      } catch (_) {
        // Skip malformed attendance
      }
    }

    // ── MERGE EMPLOYEE PAYMENTS ──
    for (final ep in pulledData['employee_payments'] ?? const []) {
      try {
        final entityId = ep['id'] as String;
        if (pendingEntityIds.contains(entityId)) {
          final serverUpdatedAt = ep['updatedAt'] as String?;
          final localUpdatedAt = pendingEntityTimestamps[entityId];
          if (_isLocalNewer(localUpdatedAt, serverUpdatedAt)) {
            continue;
          }
        }

        await _local.upsertEmployeePayment(_mapToEmployeePaymentCompanion(ep));
        pulled++;
      } catch (_) {
        // Skip malformed employee payment
      }
    }

    // ── MERGE BENEFICIARIES ──
    for (final ben in pulledData['beneficiaries'] ?? const []) {
      try {
        final entityId = ben['id'] as String;
        final serverIsDeleted =
            ben['isDeleted'] == true || ben['isDeleted'] == 1;
        final serverIsActive = ben['isActive'] == true || ben['isActive'] == 1;

        if (pendingEntityIds.contains(entityId) &&
            !serverIsDeleted &&
            serverIsActive) {
          final serverUpdatedAt = ben['updatedAt'] as String?;
          final localUpdatedAt = pendingEntityTimestamps[entityId];
          if (_isLocalNewer(localUpdatedAt, serverUpdatedAt)) {
            continue;
          }
        }

        await _local.upsertBeneficiary(_mapToBeneficiaryCompanion(ben));
        if (serverIsDeleted || !serverIsActive) {
          await _local.removeSyncQueueItemsForEntity('beneficiary', entityId);
        }
        pulled++;
      } catch (_) {
        // Skip malformed beneficiary
      }
    }

    // ── MERGE CONTACTS ──
    for (final c in pulledData['contacts'] ?? const []) {
      try {
        final entityId = c['id'] as String;
        final serverIsDeleted = c['isDeleted'] == true || c['isDeleted'] == 1;
        final serverIsActive = c['isActive'] == true || c['isActive'] == 1;

        if (pendingEntityIds.contains(entityId) &&
            !serverIsDeleted &&
            serverIsActive) {
          final serverUpdatedAt = c['updatedAt'] as String?;
          final localUpdatedAt = pendingEntityTimestamps[entityId];
          if (_isLocalNewer(localUpdatedAt, serverUpdatedAt)) {
            continue;
          }
        }

        await _local.upsertContact(_mapToContactCompanion(c));
        if (serverIsDeleted || !serverIsActive) {
          await _local.removeSyncQueueItemsForEntity('contact', entityId);
        }
        pulled++;
      } catch (_) {
        // Skip malformed contact
      }
    }

    // ── MERGE BANK PAYMENTS ──
    for (final bp in pulledData['bank_payments'] ?? const []) {
      try {
        final entityId = bp['id'] as String;
        final serverIsDeleted = bp['isDeleted'] == true || bp['isDeleted'] == 1;

        if (pendingEntityIds.contains(entityId) && !serverIsDeleted) {
          final serverUpdatedAt = bp['updatedAt'] as String?;
          final localUpdatedAt = pendingEntityTimestamps[entityId];
          if (_isLocalNewer(localUpdatedAt, serverUpdatedAt)) {
            continue;
          }
        }

        await _local.upsertBankPayment(_mapToBankPaymentCompanion(bp));
        if (serverIsDeleted) {
          await _local.removeSyncQueueItemsForEntity('bank_payment', entityId);
        }
        pulled++;
      } catch (_) {
        // Skip malformed bank payment
      }
    }

    // Only advance last_sync_timestamp when core pull succeeded, using server time
    // with a 5-second overlap window to protect against device clock skew.
    if (!pullResult.hasCriticalErrors) {
      final serverTs = pullResult.maxServerUpdatedAt != null
          ? DateTime.tryParse(pullResult.maxServerUpdatedAt!)?.toUtc()
          : null;
      final anchor = (serverTs ?? DateTime.now().toUtc())
          .subtract(const Duration(seconds: 5));
      await prefs.setString('last_sync_timestamp', anchor.toIso8601String());
    }

    final remainingPending = await _local.getPendingSyncCount();
    if (pushFailedCount > 0 || remainingPending > 0) {
      return SyncResult(
        success: false,
        pushed: pushed,
        pulled: pulled,
        message: pushError ?? '$remainingPending entries pending sync',
      );
    }

    if (pullResult.hasCriticalErrors) {
      return SyncResult(
        success: false,
        pushed: pushed,
        pulled: pulled,
        message: pullResult.tableErrors.values.first,
      );
    }

    return SyncResult(success: true, pushed: pushed, pulled: pulled);
  }

  // Helper mappers for pull sync
  PartiesTableCompanion _mapToPartyCompanion(Map<String, dynamic> data) {
    final now = DateTime.now().toUtc().toIso8601String();
    return PartiesTableCompanion(
      id: Value(data['id']),
      name: Value(data['name']),
      partyType: Value(data['partyType']),
      phone: Value(data['phone']),
      village: Value(data['village']),
      notes: Value(data['notes']),
      isActive: Value(data['isActive'] == true || data['isActive'] == 1),
      createdAt: Value(data['createdAt'] ?? now),
      updatedAt: Value(data['updatedAt'] ?? now),
      syncedAt: Value(now),
    );
  }

  TransactionsTableCompanion _mapToTxnCompanion(Map<String, dynamic> data) {
    final now = DateTime.now().toUtc().toIso8601String();
    return TransactionsTableCompanion(
      id: Value(data['id']),
      partyId: Value(data['partyId']),
      txnType: Value(data['txnType']),
      commodity: Value(data['commodity']),
      quantityKg: Value(data['quantityKg'] != null
          ? (data['quantityKg'] as num).toDouble()
          : null),
      ratePerKg: Value(data['ratePerKg'] != null
          ? (data['ratePerKg'] as num).toDouble()
          : null),
      amount: Value((data['amount'] as num).toDouble()),
      direction: Value(data['direction']),
      paymentMode: Value(data['paymentMode'] ?? 'cash'),
      notes: Value(data['notes']),
      voiceRaw: Value(data['voiceRaw']),
      entryDate: Value(data['entryDate']),
      createdAt: Value(data['createdAt'] ?? now),
      updatedAt: Value(data['updatedAt'] ?? now),
      syncedAt: Value(now),
      isDeleted: Value(data['isDeleted'] == true || data['isDeleted'] == 1),
    );
  }

  BagMovementsTableCompanion _mapToBagCompanion(Map<String, dynamic> data) {
    final now = DateTime.now().toUtc().toIso8601String();
    return BagMovementsTableCompanion(
      id: Value(data['id']),
      partyId: Value(data['partyId']),
      movement: Value(data['movement']),
      quantity: Value((data['quantity'] as num).toInt()),
      linkedTxnId: Value(data['linkedTxnId']),
      notes: Value(data['notes']),
      entryDate: Value(data['entryDate']),
      createdAt: Value(data['createdAt'] ?? now),
      updatedAt: Value(data['updatedAt'] ?? now),
      syncedAt: Value(now),
      isDeleted: Value(data['isDeleted'] == true || data['isDeleted'] == 1),
    );
  }

  EmployeesTableCompanion _mapToEmployeeCompanion(Map<String, dynamic> data) {
    final now = _nowUtcIso();
    final rawLeft = data['leftDate']?.toString();
    return EmployeesTableCompanion(
      id: Value(data['id']),
      name: Value(data['name']),
      phone: Value(data['phone']),
      email: Value(data['email']),
      dailyWageRate: Value((data['dailyWageRate'] as num?)?.toDouble() ?? 0.0),
      aadhaarNumber: Value(data['aadhaarNumber']),
      address: Value(data['address']),
      joiningDate: Value(data['joiningDate'] != null
          ? data['joiningDate'].toString().substring(0, 10)
          : DateTime.now().toIso8601String().substring(0, 10)),
      employeeType: Value(data['employeeType'] ?? 'labour'),
      teamGroup: Value(data['teamGroup']),
      isActive: Value(data['isActive'] == true || data['isActive'] == 1),
      leftDate: Value(
        (rawLeft != null && rawLeft.length >= 10)
            ? rawLeft.substring(0, 10)
            : rawLeft,
      ),
      leaveReason: Value(data['leaveReason'] as String?),
      isDeleted: Value(data['isDeleted'] == true || data['isDeleted'] == 1),
      emergencyContact: Value(data['emergencyContact']),
      notes: Value(data['notes']),
      createdAt: Value(data['createdAt'] ?? now),
      updatedAt: Value(data['updatedAt'] ?? now),
      syncedAt: Value(now),
    );
  }

  AttendancesTableCompanion _mapToAttendanceCompanion(
      Map<String, dynamic> data) {
    return AttendancesTableCompanion(
      id: Value(data['id']),
      employeeId: Value(data['employeeId']),
      attendanceDate: Value(data['attendanceDate'] != null
          ? data['attendanceDate'].toString().substring(0, 10)
          : DateTime.now().toIso8601String().substring(0, 10)),
      status: Value(data['status'] ?? 'present'),
      checkInTime: Value(data['checkInTime']),
      checkOutTime: Value(data['checkOutTime']),
      absenceReason: Value(data['absenceReason']),
      voiceRaw: Value(data['voiceRaw']),
      overtimeHours: Value((data['overtimeHours'] as num?)?.toDouble()),
      notificationSent: Value(
          data['notificationSent'] == true || data['notificationSent'] == 1),
      notes: Value(data['notes']),
      createdAt:
          Value(data['createdAt'] ?? DateTime.now().toUtc().toIso8601String()),
      updatedAt:
          Value(data['updatedAt'] ?? DateTime.now().toUtc().toIso8601String()),
      syncedAt: Value(DateTime.now().toUtc().toIso8601String()),
    );
  }

  EmployeePaymentsTableCompanion _mapToEmployeePaymentCompanion(
      Map<String, dynamic> data) {
    return EmployeePaymentsTableCompanion(
      id: Value(data['id']),
      employeeId: Value(data['employeeId']),
      paymentDate: Value(data['paymentDate'] != null
          ? data['paymentDate'].toString().substring(0, 10)
          : DateTime.now().toIso8601String().substring(0, 10)),
      amount: Value((data['amount'] as num?)?.toDouble() ?? 0.0),
      paymentMode: Value(data['paymentMode'] ?? 'cash'),
      paymentType: Value(data['paymentType'] ?? 'wage'),
      referenceNumber: Value(data['referenceNumber']),
      notes: Value(data['notes']),
      voiceRaw: Value(data['voiceRaw']),
      createdAt:
          Value(data['createdAt'] ?? DateTime.now().toUtc().toIso8601String()),
      updatedAt:
          Value(data['updatedAt'] ?? DateTime.now().toUtc().toIso8601String()),
      syncedAt: Value(DateTime.now().toUtc().toIso8601String()),
    );
  }

  BeneficiariesTableCompanion _mapToBeneficiaryCompanion(
      Map<String, dynamic> data) {
    final now = DateTime.now().toUtc().toIso8601String();
    return BeneficiariesTableCompanion(
      id: Value(data['id'] as String),
      beneficiaryName: Value(data['beneficiaryName'] as String),
      nickName: Value((data['nickName'] as String?) ?? ''),
      accountNumber: Value(data['accountNumber'] as String),
      ifscCode: Value(data['ifscCode'] as String?),
      bankName: Value(data['bankName'] as String?),
      upiId: Value(data['upiId'] as String?),
      phone: Value(data['phone'] as String?),
      linkedPartyId: Value(data['linkedPartyId'] as String?),
      notes: Value(data['notes'] as String?),
      isActive: Value(data['isActive'] == true || data['isActive'] == 1),
      createdAt: Value((data['createdAt'] as String?) ?? now),
      updatedAt: Value((data['updatedAt'] as String?) ?? now),
      syncedAt: Value(now),
      isDeleted: Value(data['isDeleted'] == true || data['isDeleted'] == 1),
    );
  }

  ContactsTableCompanion _mapToContactCompanion(Map<String, dynamic> data) {
    final now = DateTime.now().toUtc().toIso8601String();
    return ContactsTableCompanion(
      id: Value(data['id'] as String),
      name: Value(data['name'] as String),
      phone: Value((data['phone'] as String?) ?? ''),
      altPhone: Value(data['altPhone'] as String?),
      organization: Value(data['organization'] as String?),
      upiId: Value(data['upiId'] as String?),
      linkedBeneficiaryId: Value(data['linkedBeneficiaryId'] as String?),
      linkedPartyId: Value(data['linkedPartyId'] as String?),
      notes: Value(data['notes'] as String?),
      isActive: Value(data['isActive'] == true || data['isActive'] == 1),
      createdAt: Value((data['createdAt'] as String?) ?? now),
      updatedAt: Value((data['updatedAt'] as String?) ?? now),
      syncedAt: Value(now),
      isDeleted: Value(data['isDeleted'] == true || data['isDeleted'] == 1),
    );
  }

  BankPaymentsTableCompanion _mapToBankPaymentCompanion(
      Map<String, dynamic> data) {
    final now = DateTime.now().toUtc().toIso8601String();
    return BankPaymentsTableCompanion(
      id: Value(data['id'] as String),
      beneficiaryId: Value(data['beneficiaryId'] as String?),
      contactId: Value(data['contactId'] as String?),
      receiverName: Value(data['receiverName'] as String?),
      receiverMobile: Value(data['receiverMobile'] as String?),
      senderName: Value(data['senderName'] as String?),
      amount: Value((data['amount'] as num?)?.toDouble() ?? 0.0),
      paymentDate: Value(data['paymentDate'] != null
          ? data['paymentDate'].toString().substring(0, 10)
          : DateTime.now().toIso8601String().substring(0, 10)),
      paymentTime: Value(data['paymentTime'] as String?),
      status: Value((data['status'] as String?) ?? 'pending'),
      paymentChannel: Value((data['paymentChannel'] as String?) ?? 'upi'),
      sourceApp: Value(data['sourceApp'] as String?),
      utrReference: Value(data['utrReference'] as String?),
      upiIdUsed: Value(data['upiIdUsed'] as String?),
      notes: Value(data['notes'] as String?),
      createdAt: Value((data['createdAt'] as String?) ?? now),
      updatedAt: Value((data['updatedAt'] as String?) ?? now),
      syncedAt: Value(now),
      isDeleted: Value(data['isDeleted'] == true || data['isDeleted'] == 1),
    );
  }

  // ──────────────────────────────────────────────────────────────
  // EMPLOYEES
  // ──────────────────────────────────────────────────────────────

  Future<List<EmployeesTableData>> getEmployees({
    String? type,
    String? search,
    bool includeInactive = false,
    bool onlyLeft = false,
  }) =>
      _local.getAllEmployees(
        type: type,
        search: search,
        includeInactive: includeInactive,
        onlyLeft: onlyLeft,
      );

  Stream<List<EmployeesTableData>> watchEmployees({String? type}) =>
      _local.watchAllEmployees(type: type);

  Stream<List<EmployeesTableData>> watchLeftEmployees() =>
      _local.watchLeftEmployees();

  Future<EmployeesTableData?> getEmployeeById(String id) =>
      _local.getEmployeeById(id);

  Stream<EmployeesTableData?> watchEmployeeById(String id) =>
      _local.watchEmployeeById(id);

  Future<String> createEmployee({
    required String name,
    required double dailyWageRate,
    String? phone,
    String? email,
    String? aadhaarNumber,
    String? address,
    DateTime? joiningDate,
    String employeeType = 'labour',
    String? teamGroup,
    String? emergencyContact,
    String? notes,
  }) async {
    final id = _uuid.v4();
    final now = _nowUtcIso();
    final joinStr =
        (joiningDate ?? DateTime.now()).toIso8601String().substring(0, 10);

    final companion = EmployeesTableCompanion.insert(
      id: id,
      name: name,
      dailyWageRate: Value(dailyWageRate),
      phone: Value(phone),
      email: Value(email),
      aadhaarNumber: Value(aadhaarNumber),
      address: Value(address),
      joiningDate: joinStr,
      employeeType: Value(employeeType),
      teamGroup: Value(teamGroup),
      isActive: const Value(true),
      isDeleted: const Value(false),
      emergencyContact: Value(emergencyContact),
      notes: Value(notes),
      createdAt: now,
      updatedAt: now,
    );

    await _local.upsertEmployee(companion);

    final payload = {
      'id': id,
      'name': name,
      'daily_wage_rate': dailyWageRate,
      'phone': phone,
      'email': email,
      'aadhaar_number': aadhaarNumber,
      'address': address,
      'joining_date': joinStr,
      'employee_type': employeeType,
      'team_group': teamGroup,
      'is_active': true,
      'left_date': null,
      'leave_reason': null,
      'is_deleted': false,
      'emergency_contact': emergencyContact,
      'notes': notes,
      'created_at': now,
      'updated_at': now,
    };

    await _pushOrQueue(
      entityType: 'employee',
      entityId: id,
      operation: 'insert',
      payload: payload,
      pushAction: () => _supabaseSync.pushEmployee(payload),
      onSynced: (ts) => _local.updateEmployeeById(
          id, EmployeesTableCompanion(syncedAt: Value(ts))),
    );

    return id;
  }

  Future<void> updateEmployee(
    String id, {
    required String name,
    required double dailyWageRate,
    String? phone,
    String? email,
    String? aadhaarNumber,
    String? address,
    DateTime? joiningDate,
    String employeeType = 'labour',
    String? teamGroup,
    bool isActive = true,
    DateTime? leftDate,
    String? leaveReason,
    String? emergencyContact,
    String? notes,
  }) async {
    final now = _nowUtcIso();
    final joinStr =
        (joiningDate ?? DateTime.now()).toIso8601String().substring(0, 10);
    final existing = await _local.getEmployeeById(id);
    if (existing == null) {
      throw StateError('Employee not found');
    }

    final resolvedLeftDate = isActive
        ? null
        : (leftDate?.toIso8601String().substring(0, 10) ??
            existing.leftDate ??
            DateTime.now().toIso8601String().substring(0, 10));
    final resolvedLeaveReason = isActive
        ? null
        : (leaveReason?.trim().isEmpty == true
            ? null
            : (leaveReason?.trim() ?? existing.leaveReason));

    await _local.updateEmployeeById(
      id,
      EmployeesTableCompanion(
        name: Value(name),
        dailyWageRate: Value(dailyWageRate),
        phone: Value(phone),
        email: Value(email),
        aadhaarNumber: Value(aadhaarNumber),
        address: Value(address),
        joiningDate: Value(joinStr),
        employeeType: Value(employeeType),
        teamGroup: Value(teamGroup),
        isActive: Value(isActive),
        leftDate: Value(resolvedLeftDate),
        leaveReason: Value(resolvedLeaveReason),
        isDeleted: const Value(false),
        emergencyContact: Value(emergencyContact),
        notes: Value(notes),
        updatedAt: Value(now),
        syncedAt: const Value(null),
      ),
    );

    final payload = {
      'id': id,
      'name': name,
      'daily_wage_rate': dailyWageRate,
      'phone': phone,
      'email': email,
      'aadhaar_number': aadhaarNumber,
      'address': address,
      'joining_date': joinStr,
      'employee_type': employeeType,
      'team_group': teamGroup,
      'is_active': isActive,
      'left_date': resolvedLeftDate,
      'leave_reason': resolvedLeaveReason,
      'is_deleted': false,
      'emergency_contact': emergencyContact,
      'notes': notes,
      'created_at': existing.createdAt,
      'updated_at': now,
    };

    await _pushOrQueue(
      entityType: 'employee',
      entityId: id,
      operation: 'update',
      payload: payload,
      pushAction: () => _supabaseSync.pushEmployee(payload),
      onSynced: (ts) => _local.updateEmployeeById(
          id, EmployeesTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<void> markEmployeeLeft(
    String id, {
    required DateTime leftDate,
    String? leaveReason,
  }) async {
    final existing = await _local.getEmployeeById(id);
    if (existing == null) {
      throw StateError('Employee not found');
    }
    final now = _nowUtcIso();
    final leftStr = leftDate.toIso8601String().substring(0, 10);
    final cleanReason =
        leaveReason?.trim().isEmpty == true ? null : leaveReason?.trim();

    await _local.markEmployeeLeft(
      id,
      leftDate: leftStr,
      leaveReason: cleanReason,
    );

    final payload = {
      'id': id,
      'name': existing.name,
      'daily_wage_rate': existing.dailyWageRate,
      'phone': existing.phone,
      'email': existing.email,
      'aadhaar_number': existing.aadhaarNumber,
      'address': existing.address,
      'joining_date': existing.joiningDate,
      'employee_type': existing.employeeType,
      'team_group': existing.teamGroup,
      'is_active': false,
      'left_date': leftStr,
      'leave_reason': cleanReason,
      'is_deleted': false,
      'emergency_contact': existing.emergencyContact,
      'notes': existing.notes,
      'created_at': existing.createdAt,
      'updated_at': now,
    };

    await _pushOrQueue(
      entityType: 'employee',
      entityId: id,
      operation: 'update',
      payload: payload,
      pushAction: () => _supabaseSync.pushEmployee(payload),
      onSynced: (ts) => _local.updateEmployeeById(
          id, EmployeesTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<void> rejoinEmployee(
    String id, {
    double? dailyWageRate,
    String? notes,
  }) async {
    final existing = await _local.getEmployeeById(id);
    if (existing == null) {
      throw StateError('Employee not found');
    }
    final now = _nowUtcIso();
    final cleanNotes =
        notes?.trim().isEmpty == true ? existing.notes : notes?.trim();
    final newRate = dailyWageRate ?? existing.dailyWageRate;

    await _local.rejoinEmployee(
      id,
      dailyWageRate: dailyWageRate,
      notes: cleanNotes,
    );

    final payload = {
      'id': id,
      'name': existing.name,
      'daily_wage_rate': newRate,
      'phone': existing.phone,
      'email': existing.email,
      'aadhaar_number': existing.aadhaarNumber,
      'address': existing.address,
      'joining_date': existing.joiningDate,
      'employee_type': existing.employeeType,
      'team_group': existing.teamGroup,
      'is_active': true,
      'left_date': null,
      'leave_reason': null,
      'is_deleted': false,
      'emergency_contact': existing.emergencyContact,
      'notes': cleanNotes,
      'created_at': existing.createdAt,
      'updated_at': now,
    };

    await _pushOrQueue(
      entityType: 'employee',
      entityId: id,
      operation: 'update',
      payload: payload,
      pushAction: () => _supabaseSync.pushEmployee(payload),
      onSynced: (ts) => _local.updateEmployeeById(
          id, EmployeesTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<void> deleteEmployee(String id) async {
    await _local.softDeleteEmployee(id);
    await _pushOrQueue(
      entityType: 'employee',
      entityId: id,
      operation: 'delete',
      payload: {'id': id, 'is_active': false, 'is_deleted': true},
      pushAction: () => _supabaseSync.deleteEmployee(id),
      onSynced: (ts) => _local.updateEmployeeById(
          id, EmployeesTableCompanion(syncedAt: Value(ts))),
    );
  }

  // ──────────────────────────────────────────────────────────────
  // ATTENDANCE
  // ──────────────────────────────────────────────────────────────

  Future<List<AttendancesTableData>> getAttendanceForDate(DateTime date) {
    final dateStr = date.toIso8601String().substring(0, 10);
    return _local.getAttendanceForDate(dateStr);
  }

  Stream<List<AttendancesTableData>> watchAttendanceForDate(DateTime date) {
    final dateStr = date.toIso8601String().substring(0, 10);
    return _local.watchAttendanceForDate(dateStr);
  }

  Future<String> markAttendance({
    required String employeeId,
    required DateTime date,
    required String status,
    String? absenceReason,
    String? voiceRaw,
    double? overtimeHours,
    String? notes,
  }) async {
    final id = _uuid.v4();
    final now = _nowUtcIso();
    final dateStr = date.toIso8601String().substring(0, 10);

    final existingList = await _local.getAttendanceForDate(dateStr);
    final existing =
        existingList.where((a) => a.employeeId == employeeId).firstOrNull;

    final targetId = existing != null ? existing.id : id;

    final companion = AttendancesTableCompanion(
      id: Value(targetId),
      employeeId: Value(employeeId),
      attendanceDate: Value(dateStr),
      status: Value(status),
      absenceReason: Value(absenceReason),
      voiceRaw: Value(voiceRaw),
      overtimeHours: Value(overtimeHours),
      notes: Value(notes),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
      syncedAt: const Value(null),
    );

    await _local.upsertAttendance(companion);

    final payload = {
      'id': targetId,
      'employee_id': employeeId,
      'attendance_date': dateStr,
      'status': status,
      'absence_reason': absenceReason,
      'voice_raw': voiceRaw,
      'overtime_hours': overtimeHours,
      'notes': notes,
      'created_at': existing?.createdAt ?? now,
      'updated_at': now,
    };

    await _pushOrQueue(
      entityType: 'attendance',
      entityId: targetId,
      operation: existing != null ? 'update' : 'insert',
      payload: payload,
      pushAction: () => _supabaseSync.pushAttendance(payload),
      onSynced: (ts) => _local.updateAttendanceById(
          targetId, AttendancesTableCompanion(syncedAt: Value(ts))),
    );
    return targetId;
  }

  Future<void> bulkMarkAttendance({
    required DateTime date,
    required List<Map<String, dynamic>> items,
  }) async {
    for (final item in items) {
      await markAttendance(
        employeeId: item['employeeId'],
        date: date,
        status: item['status'] ?? 'present',
        absenceReason: item['absenceReason'],
        voiceRaw: item['voiceRaw'],
        overtimeHours: item['overtimeHours'],
        notes: item['notes'],
      );
    }
  }

  Future<List<AttendancesTableData>> getAttendanceForEmployee(
    String employeeId, {
    DateTime? from,
    DateTime? to,
  }) {
    final fromStr = from?.toIso8601String().substring(0, 10);
    final toStr = to?.toIso8601String().substring(0, 10);
    return _local.getAttendanceForEmployee(employeeId,
        from: fromStr, to: toStr);
  }

  Future<List<AttendancesTableData>> getAttendanceInRange({
    String? employeeId,
    required DateTime from,
    required DateTime to,
  }) {
    final fromStr = from.toIso8601String().substring(0, 10);
    final toStr = to.toIso8601String().substring(0, 10);
    return _local.getAttendanceInRange(
        employeeId: employeeId, from: fromStr, to: toStr);
  }

  Stream<List<AttendancesTableData>> watchAttendanceForEmployee(
          String employeeId) =>
      _local.watchAttendanceForEmployee(employeeId);

  Future<void> deleteAttendance(String id) async {
    await _local.deleteAttendance(id);
    await _pushOrQueue(
      entityType: 'attendance',
      entityId: id,
      operation: 'delete',
      payload: {'id': id},
      pushAction: () => _supabaseSync.deleteAttendance(id),
    );
  }

  // ──────────────────────────────────────────────────────────────
  // EMPLOYEE PAYMENTS
  // ──────────────────────────────────────────────────────────────

  Future<String> recordEmployeePayment({
    required String employeeId,
    required DateTime paymentDate,
    required double amount,
    String paymentMode = 'cash',
    String paymentType = 'wage',
    String? referenceNumber,
    String? notes,
    String? voiceRaw,
  }) async {
    final id = _uuid.v4();
    final now = _nowUtcIso();
    final dateStr = paymentDate.toIso8601String().substring(0, 10);

    final companion = EmployeePaymentsTableCompanion.insert(
      id: id,
      employeeId: employeeId,
      paymentDate: dateStr,
      amount: amount,
      paymentMode: paymentMode,
      paymentType: paymentType,
      referenceNumber: Value(referenceNumber),
      notes: Value(notes),
      voiceRaw: Value(voiceRaw),
      createdAt: now,
      updatedAt: now,
    );

    await _local.upsertEmployeePayment(companion);

    final payload = {
      'id': id,
      'employee_id': employeeId,
      'payment_date': dateStr,
      'amount': amount,
      'payment_mode': paymentMode,
      'payment_type': paymentType,
      'reference_number': referenceNumber,
      'notes': notes,
      'voice_raw': voiceRaw,
      'created_at': now,
      'updated_at': now,
    };

    await _pushOrQueue(
      entityType: 'employee_payment',
      entityId: id,
      operation: 'insert',
      payload: payload,
      pushAction: () => _supabaseSync.pushEmployeePayment(payload),
      onSynced: (ts) => _local.updateEmployeePaymentById(
          id, EmployeePaymentsTableCompanion(syncedAt: Value(ts))),
    );
    return id;
  }

  Future<void> updateEmployeePayment({
    required String id,
    required String employeeId,
    required DateTime paymentDate,
    required double amount,
    String paymentMode = 'cash',
    String paymentType = 'wage',
    String? referenceNumber,
    String? notes,
    String? voiceRaw,
  }) async {
    final now = _nowUtcIso();
    final dateStr = paymentDate.toIso8601String().substring(0, 10);
    final existing = await _local.getEmployeePaymentById(id);
    if (existing == null) {
      throw StateError('Payment record not found');
    }

    await _local.updateEmployeePaymentById(
      id,
      EmployeePaymentsTableCompanion(
        employeeId: Value(employeeId),
        paymentDate: Value(dateStr),
        amount: Value(amount),
        paymentMode: Value(paymentMode),
        paymentType: Value(paymentType),
        referenceNumber: Value(referenceNumber),
        notes: Value(notes),
        voiceRaw: Value(voiceRaw),
        updatedAt: Value(now),
        syncedAt: const Value(null),
      ),
    );

    final payload = {
      'id': id,
      'employee_id': employeeId,
      'payment_date': dateStr,
      'amount': amount,
      'payment_mode': paymentMode,
      'payment_type': paymentType,
      'reference_number': referenceNumber,
      'notes': notes,
      'voice_raw': voiceRaw,
      'created_at': existing.createdAt,
      'updated_at': now,
    };

    await _pushOrQueue(
      entityType: 'employee_payment',
      entityId: id,
      operation: 'update',
      payload: payload,
      pushAction: () => _supabaseSync.pushEmployeePayment(payload),
      onSynced: (ts) => _local.updateEmployeePaymentById(
          id, EmployeePaymentsTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<List<EmployeePaymentsTableData>> getPaymentsForEmployee(
    String employeeId, {
    DateTime? from,
    DateTime? to,
  }) {
    final fromStr = from?.toIso8601String().substring(0, 10);
    final toStr = to?.toIso8601String().substring(0, 10);
    return _local.getPaymentsForEmployee(employeeId, from: fromStr, to: toStr);
  }

  Future<List<EmployeePaymentsTableData>> getAllPaymentsInRange({
    DateTime? from,
    DateTime? to,
  }) {
    final fromStr = from?.toIso8601String().substring(0, 10);
    final toStr = to?.toIso8601String().substring(0, 10);
    return _local.getAllPaymentsInRange(from: fromStr, to: toStr);
  }

  Stream<List<EmployeePaymentsTableData>> watchPaymentsForEmployee(
          String employeeId) =>
      _local.watchPaymentsForEmployee(employeeId);

  Future<void> deleteEmployeePayment(String id) async {
    await _local.deleteEmployeePayment(id);
    await _pushOrQueue(
      entityType: 'employee_payment',
      entityId: id,
      operation: 'delete',
      payload: {'id': id},
      pushAction: () => _supabaseSync.deleteEmployeePayment(id),
    );
  }

  // ──────────────────────────────────────────────────────────────
  // WORKFORCE & LEDGER SUMMARIES
  // ──────────────────────────────────────────────────────────────

  Future<WorkforceSummary> getTodayWorkforceStats() async {
    final data = await _local.getTodayWorkforceStats();
    return WorkforceSummary(
      totalEmployees: data['total'] ?? 0,
      presentCount: data['present'] ?? 0,
      absentCount: data['absent'] ?? 0,
      halfDayCount: data['half_day'] ?? 0,
      overtimeCount: data['overtime'] ?? 0,
      notMarkedCount: data['not_marked'] ?? 0,
      totalWagesToday: (data['wages'] ?? 0 as num).toDouble(),
    );
  }

  Future<Map<String, dynamic>> getEmployeeLedger(String employeeId) =>
      _local.getEmployeeLedgerSummary(employeeId);

  // ──────────────────────────────────────────────────────────────
  // BANK BENEFICIARIES & PAYMENTS
  // ──────────────────────────────────────────────────────────────

  bool _beneficiariesSeeded = false;

  /// Seeds beneficiaries from the bundled Word export JSON idempotently.
  /// Existing rows (by primary key) are ignored to preserve user edits.
  Future<int> ensureBeneficiariesSeeded({String? rawJson}) async {
    if (_beneficiariesSeeded && rawJson == null) return 0;
    try {
      final jsonStr = rawJson ??
          await rootBundle.loadString('assets/data/beneficiaries.json');
      final decoded = jsonDecode(jsonStr) as List<dynamic>;
      final now = _nowUtcIso();
      final items = <BeneficiariesTableCompanion>[];

      for (final raw in decoded) {
        if (raw is! Map<String, dynamic>) continue;
        final id = (raw['id'] ?? '').toString().trim();
        final name = (raw['beneficiaryName'] ?? '').toString().trim();
        final nick = (raw['nickName'] ?? '').toString().trim();
        final account = (raw['accountNumber'] ?? '').toString().trim();
        if (id.isEmpty || name.isEmpty || account.isEmpty) continue;

        items.add(BeneficiariesTableCompanion.insert(
          id: id,
          beneficiaryName: name,
          nickName: nick.isEmpty ? name : nick,
          accountNumber: account,
          ifscCode: Value((raw['ifscCode'] as String?)?.trim()),
          bankName: Value((raw['bankName'] as String?)?.trim()),
          upiId: Value((raw['upiId'] as String?)?.trim()),
          phone: Value((raw['phone'] as String?)?.trim()),
          linkedPartyId: Value((raw['linkedPartyId'] as String?)?.trim()),
          notes: Value((raw['notes'] as String?)?.trim()),
          isActive: const Value(true),
          createdAt: now,
          updatedAt: now,
          isDeleted: const Value(false),
        ));
      }

      await _local.insertBeneficiariesIgnoreDuplicates(items);
      for (final raw in decoded) {
        if (raw is! Map<String, dynamic>) continue;
        final id = (raw['id'] ?? '').toString().trim();
        final phone = (raw['phone'] as String?)?.trim();
        if (id.isNotEmpty && phone != null && phone.isNotEmpty) {
          await _local.fillMissingBeneficiaryPhone(id, phone);
        }
      }
      _beneficiariesSeeded = true;
      return items.length;
    } catch (_) {
      return 0;
    }
  }

  bool _contactsSeeded = false;

  /// Seeds Google CSV contacts cleanly and idempotently.
  Future<int> ensureContactsSeeded({String? rawJson}) async {
    if (_contactsSeeded && rawJson == null) return 0;
    try {
      final jsonStr =
          rawJson ?? await rootBundle.loadString('assets/data/contacts.json');
      final decoded = jsonDecode(jsonStr) as List<dynamic>;
      final now = _nowUtcIso();
      final items = <ContactsTableCompanion>[];

      for (final raw in decoded) {
        if (raw is! Map<String, dynamic>) continue;
        final id = (raw['id'] ?? '').toString().trim();
        final name = (raw['name'] ?? '').toString().trim();
        final phone = (raw['phone'] ?? '').toString().trim();
        if (id.isEmpty || name.isEmpty || phone.isEmpty) continue;

        items.add(ContactsTableCompanion.insert(
          id: id,
          name: name,
          phone: phone,
          altPhone: Value((raw['altPhone'] as String?)?.trim()),
          organization: Value((raw['organization'] as String?)?.trim()),
          upiId: Value((raw['upiId'] as String?)?.trim()),
          linkedBeneficiaryId:
              Value((raw['linkedBeneficiaryId'] as String?)?.trim()),
          linkedPartyId: Value((raw['linkedPartyId'] as String?)?.trim()),
          notes: Value((raw['notes'] as String?)?.trim()),
          isActive: const Value(true),
          createdAt: now,
          updatedAt: now,
          isDeleted: const Value(false),
        ));
      }

      await _local.insertContactsIgnoreDuplicates(items);
      _contactsSeeded = true;
      return items.length;
    } catch (_) {
      return 0;
    }
  }

  Stream<List<ContactsTableData>> watchContacts() => _local.watchAllContacts();

  Future<List<ContactsTableData>> getContacts({String? search}) =>
      _local.getAllContacts(search: search);

  Future<ContactsTableData?> getContactById(String id) =>
      _local.getContactById(id);

  Future<ContactsTableData?> getContactByPhone(String phone) =>
      _local.getContactByPhone(phone.trim());

  Future<String> createContact({
    required String name,
    required String phone,
    String? altPhone,
    String? organization,
    String? upiId,
    String? linkedBeneficiaryId,
    String? linkedPartyId,
    String? notes,
  }) async {
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    if (cleanName.isEmpty || cleanPhone.isEmpty) {
      throw ArgumentError('Contact name and phone are required');
    }

    final id = _uuid.v4();
    final now = _nowUtcIso();

    await _local.upsertContact(
      ContactsTableCompanion.insert(
        id: id,
        name: cleanName,
        phone: cleanPhone,
        altPhone: Value(altPhone?.trim()),
        organization: Value(organization?.trim()),
        upiId: Value(upiId?.trim()),
        linkedBeneficiaryId: Value(linkedBeneficiaryId),
        linkedPartyId: Value(linkedPartyId),
        notes: Value(notes?.trim()),
        isActive: const Value(true),
        createdAt: now,
        updatedAt: now,
        isDeleted: const Value(false),
      ),
    );

    final payload = {
      'id': id,
      'name': cleanName,
      'phone': cleanPhone,
      'altPhone': altPhone?.trim(),
      'organization': organization?.trim(),
      'upiId': upiId?.trim(),
      'linkedBeneficiaryId': linkedBeneficiaryId,
      'linkedPartyId': linkedPartyId,
      'notes': notes?.trim(),
      'isActive': true,
      'createdAt': now,
      'updatedAt': now,
      'isDeleted': false,
    };

    await _pushOrQueue(
      entityType: 'contact',
      entityId: id,
      operation: 'insert',
      payload: payload,
      pushAction: () => _supabaseSync.pushContact(payload),
      onSynced: (ts) => _local.updateContactById(
          id, ContactsTableCompanion(syncedAt: Value(ts))),
    );

    return id;
  }

  Future<void> updateContact(
    String id, {
    required String name,
    required String phone,
    String? altPhone,
    String? organization,
    String? upiId,
    String? linkedBeneficiaryId,
    String? linkedPartyId,
    String? notes,
  }) async {
    final existing = await _local.getContactById(id);
    if (existing == null) {
      throw StateError('Contact not found');
    }
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    if (cleanName.isEmpty || cleanPhone.isEmpty) {
      throw ArgumentError('Contact name and phone are required');
    }

    final now = _nowUtcIso();
    await _local.updateContactById(
      id,
      ContactsTableCompanion(
        name: Value(cleanName),
        phone: Value(cleanPhone),
        altPhone: Value(altPhone?.trim()),
        organization: Value(organization?.trim()),
        upiId: Value(upiId?.trim()),
        linkedBeneficiaryId: Value(linkedBeneficiaryId),
        linkedPartyId: Value(linkedPartyId),
        notes: Value(notes?.trim()),
        updatedAt: Value(now),
        syncedAt: const Value(null),
      ),
    );

    final payload = {
      'id': id,
      'name': cleanName,
      'phone': cleanPhone,
      'altPhone': altPhone?.trim(),
      'organization': organization?.trim(),
      'upiId': upiId?.trim(),
      'linkedBeneficiaryId': linkedBeneficiaryId,
      'linkedPartyId': linkedPartyId,
      'notes': notes?.trim(),
      'isActive': existing.isActive,
      'createdAt': existing.createdAt,
      'updatedAt': now,
      'isDeleted': false,
    };

    await _pushOrQueue(
      entityType: 'contact',
      entityId: id,
      operation: 'update',
      payload: payload,
      pushAction: () => _supabaseSync.pushContact(payload),
      onSynced: (ts) => _local.updateContactById(
          id, ContactsTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<void> deleteContact(String id) async {
    await _local.softDeleteContact(id);
    await _pushOrQueue(
      entityType: 'contact',
      entityId: id,
      operation: 'delete',
      payload: {'id': id},
      pushAction: () => _supabaseSync.deleteContact(id),
      onSynced: (ts) => _local.updateContactById(
          id, ContactsTableCompanion(syncedAt: Value(ts))),
    );
  }

  Stream<List<BeneficiariesTableData>> watchBeneficiaries() =>
      _local.watchAllBeneficiaries();

  Future<List<BeneficiariesTableData>> getBeneficiaries({String? search}) =>
      _local.getAllBeneficiaries(search: search);

  Future<BeneficiariesTableData?> getBeneficiaryById(String id) =>
      _local.getBeneficiaryById(id);

  Future<BeneficiariesTableData?> getBeneficiaryByAccountNumber(
          String accountNumber) =>
      _local.getBeneficiaryByAccountNumber(accountNumber.trim());

  Future<String> createBeneficiary({
    required String beneficiaryName,
    required String nickName,
    required String accountNumber,
    String? ifscCode,
    String? bankName,
    String? upiId,
    String? phone,
    String? linkedPartyId,
    String? notes,
  }) async {
    final cleanName = beneficiaryName.trim();
    final cleanNick = nickName.trim().isEmpty ? cleanName : nickName.trim();
    final cleanAccount = accountNumber.trim();
    if (cleanName.isEmpty || cleanAccount.isEmpty) {
      throw ArgumentError('Beneficiary name and account number are required');
    }

    final id = _uuid.v4();
    final now = _nowUtcIso();

    await _local.upsertBeneficiary(
      BeneficiariesTableCompanion.insert(
        id: id,
        beneficiaryName: cleanName,
        nickName: cleanNick,
        accountNumber: cleanAccount,
        ifscCode: Value(ifscCode?.trim()),
        bankName: Value(bankName?.trim()),
        upiId: Value(upiId?.trim()),
        phone: Value(phone?.trim()),
        linkedPartyId: Value(linkedPartyId),
        notes: Value(notes?.trim()),
        isActive: const Value(true),
        createdAt: now,
        updatedAt: now,
        isDeleted: const Value(false),
      ),
    );

    final payload = {
      'id': id,
      'beneficiaryName': cleanName,
      'nickName': cleanNick,
      'accountNumber': cleanAccount,
      'ifscCode': ifscCode?.trim(),
      'bankName': bankName?.trim(),
      'upiId': upiId?.trim(),
      'phone': phone?.trim(),
      'linkedPartyId': linkedPartyId,
      'notes': notes?.trim(),
      'isActive': true,
      'createdAt': now,
      'updatedAt': now,
      'isDeleted': false,
    };

    await _pushOrQueue(
      entityType: 'beneficiary',
      entityId: id,
      operation: 'insert',
      payload: payload,
      pushAction: () => _supabaseSync.pushBeneficiary(payload),
      onSynced: (ts) => _local.updateBeneficiaryById(
          id, BeneficiariesTableCompanion(syncedAt: Value(ts))),
    );

    return id;
  }

  Future<void> updateBeneficiary(
    String id, {
    required String beneficiaryName,
    required String nickName,
    required String accountNumber,
    String? ifscCode,
    String? bankName,
    String? upiId,
    String? phone,
    String? linkedPartyId,
    String? notes,
  }) async {
    final existing = await _local.getBeneficiaryById(id);
    if (existing == null) {
      throw StateError('Beneficiary not found');
    }
    final cleanName = beneficiaryName.trim();
    final cleanNick = nickName.trim().isEmpty ? cleanName : nickName.trim();
    final cleanAccount = accountNumber.trim();
    if (cleanName.isEmpty || cleanAccount.isEmpty) {
      throw ArgumentError('Beneficiary name and account number are required');
    }

    final now = _nowUtcIso();
    await _local.updateBeneficiaryById(
      id,
      BeneficiariesTableCompanion(
        beneficiaryName: Value(cleanName),
        nickName: Value(cleanNick),
        accountNumber: Value(cleanAccount),
        ifscCode: Value(ifscCode?.trim()),
        bankName: Value(bankName?.trim()),
        upiId: Value(upiId?.trim()),
        phone: Value(phone?.trim()),
        linkedPartyId: Value(linkedPartyId),
        notes: Value(notes?.trim()),
        updatedAt: Value(now),
        syncedAt: const Value(null),
      ),
    );

    final payload = {
      'id': id,
      'beneficiaryName': cleanName,
      'nickName': cleanNick,
      'accountNumber': cleanAccount,
      'ifscCode': ifscCode?.trim(),
      'bankName': bankName?.trim(),
      'upiId': upiId?.trim(),
      'phone': phone?.trim(),
      'linkedPartyId': linkedPartyId,
      'notes': notes?.trim(),
      'isActive': existing.isActive,
      'createdAt': existing.createdAt,
      'updatedAt': now,
      'isDeleted': false,
    };

    await _pushOrQueue(
      entityType: 'beneficiary',
      entityId: id,
      operation: 'update',
      payload: payload,
      pushAction: () => _supabaseSync.pushBeneficiary(payload),
      onSynced: (ts) => _local.updateBeneficiaryById(
          id, BeneficiariesTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<void> deleteBeneficiary(String id) async {
    await _local.softDeleteBeneficiary(id);
    await _pushOrQueue(
      entityType: 'beneficiary',
      entityId: id,
      operation: 'delete',
      payload: {'id': id},
      pushAction: () => _supabaseSync.deleteBeneficiary(id),
      onSynced: (ts) => _local.updateBeneficiaryById(
          id, BeneficiariesTableCompanion(syncedAt: Value(ts))),
    );
  }

  Stream<List<BankPaymentsTableData>> watchAllBankPayments() =>
      _local.watchAllBankPayments();

  Future<List<BankPaymentsTableData>> getAllBankPayments() =>
      _local.getAllBankPayments();

  Stream<List<BankPaymentsTableData>> watchBankPaymentsForBeneficiary(
          String beneficiaryId) =>
      _local.watchBankPaymentsForBeneficiary(beneficiaryId);

  Stream<List<BankPaymentsTableData>> watchBankPaymentsForContact(
          String contactId) =>
      _local.watchBankPaymentsForContact(contactId);

  Future<BankPaymentsTableData?> getBankPaymentById(String id) =>
      _local.getBankPaymentById(id);

  Future<BankPaymentsTableData?> getBankPaymentByUtr(String utr) =>
      _local.getBankPaymentByUtr(utr.trim());

  Future<BankPaymentsTableData?> getLastBankPaymentForBeneficiary(
          String beneficiaryId) =>
      _local.getLastBankPaymentForBeneficiary(beneficiaryId);

  Future<void> _ensureBeneficiarySyncedBeforePayment(
      BeneficiariesTableData beneficiary) async {
    if (beneficiary.syncedAt != null) return;
    final benPayload = {
      'id': beneficiary.id,
      'beneficiaryName': beneficiary.beneficiaryName,
      'nickName': beneficiary.nickName,
      'accountNumber': beneficiary.accountNumber,
      'ifscCode': beneficiary.ifscCode,
      'bankName': beneficiary.bankName,
      'upiId': beneficiary.upiId,
      'phone': beneficiary.phone,
      'linkedPartyId': beneficiary.linkedPartyId,
      'notes': beneficiary.notes,
      'isActive': beneficiary.isActive,
      'createdAt': beneficiary.createdAt,
      'updatedAt': beneficiary.updatedAt,
      'isDeleted': beneficiary.isDeleted,
    };
    await _pushOrQueue(
      entityType: 'beneficiary',
      entityId: beneficiary.id,
      operation: 'insert',
      payload: benPayload,
      pushAction: () => _supabaseSync.pushBeneficiary(benPayload),
      onSynced: (ts) => _local.updateBeneficiaryById(
          beneficiary.id, BeneficiariesTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<void> _ensureContactSyncedBeforePayment(
      ContactsTableData contact) async {
    if (contact.syncedAt != null) return;
    final cPayload = {
      'id': contact.id,
      'name': contact.name,
      'phone': contact.phone,
      'altPhone': contact.altPhone,
      'organization': contact.organization,
      'upiId': contact.upiId,
      'linkedBeneficiaryId': contact.linkedBeneficiaryId,
      'linkedPartyId': contact.linkedPartyId,
      'notes': contact.notes,
      'isActive': contact.isActive,
      'createdAt': contact.createdAt,
      'updatedAt': contact.updatedAt,
      'isDeleted': contact.isDeleted,
    };
    await _pushOrQueue(
      entityType: 'contact',
      entityId: contact.id,
      operation: 'insert',
      payload: cPayload,
      pushAction: () => _supabaseSync.pushContact(cPayload),
      onSynced: (ts) => _local.updateContactById(
          contact.id, ContactsTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<String> createBankPayment({
    String? beneficiaryId,
    String? contactId,
    String? receiverName,
    String? receiverMobile,
    String? senderName,
    required double amount,
    required DateTime paymentDate,
    String? paymentTime,
    String status = 'pending',
    String paymentChannel = 'upi',
    String? sourceApp,
    String? utrReference,
    String? upiIdUsed,
    String? screenshotPath,
    String? notes,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than zero');
    }
    if ((beneficiaryId == null || beneficiaryId.isEmpty) &&
        (contactId == null || contactId.isEmpty) &&
        (receiverName == null || receiverName.trim().isEmpty)) {
      throw ArgumentError(
          'Select a beneficiary, contact, or enter receiver name');
    }

    String? cleanReceiverName =
        receiverName?.trim().isEmpty == true ? null : receiverName?.trim();
    String? cleanReceiverMobile =
        receiverMobile?.trim().isEmpty == true ? null : receiverMobile?.trim();

    if (beneficiaryId != null && beneficiaryId.isNotEmpty) {
      final beneficiary = await _local.getBeneficiaryById(beneficiaryId);
      if (beneficiary == null) {
        throw StateError('Beneficiary not found');
      }
      await _ensureBeneficiarySyncedBeforePayment(beneficiary);
      cleanReceiverName ??= beneficiary.nickName.isNotEmpty
          ? beneficiary.nickName
          : beneficiary.beneficiaryName;
      cleanReceiverMobile ??= beneficiary.phone;
    }

    if (contactId != null && contactId.isNotEmpty) {
      final contact = await _local.getContactById(contactId);
      if (contact != null) {
        await _ensureContactSyncedBeforePayment(contact);
        cleanReceiverName ??= contact.name;
        cleanReceiverMobile ??= contact.phone;
      }
    }

    final cleanSender =
        senderName?.trim().isEmpty == true ? null : senderName?.trim();
    final id = _uuid.v4();
    final now = _nowUtcIso();
    final dateStr =
        '${paymentDate.year.toString().padLeft(4, '0')}-${paymentDate.month.toString().padLeft(2, '0')}-${paymentDate.day.toString().padLeft(2, '0')}';

    await _local.upsertBankPayment(
      BankPaymentsTableCompanion.insert(
        id: id,
        beneficiaryId: Value(beneficiaryId),
        contactId: Value(contactId),
        receiverName: Value(cleanReceiverName),
        receiverMobile: Value(cleanReceiverMobile),
        senderName: Value(cleanSender),
        amount: amount,
        paymentDate: dateStr,
        paymentTime: Value(paymentTime?.trim()),
        status: Value(status),
        paymentChannel: Value(paymentChannel),
        sourceApp: Value(sourceApp?.trim()),
        utrReference: Value(utrReference?.trim()),
        upiIdUsed: Value(upiIdUsed?.trim()),
        screenshotPath: Value(screenshotPath?.trim()),
        notes: Value(notes?.trim()),
        createdAt: now,
        updatedAt: now,
        isDeleted: const Value(false),
      ),
    );

    final payload = {
      'id': id,
      'beneficiaryId': beneficiaryId,
      'contactId': contactId,
      'receiverName': cleanReceiverName,
      'receiverMobile': cleanReceiverMobile,
      'senderName': cleanSender,
      'amount': amount,
      'paymentDate': dateStr,
      'paymentTime': paymentTime?.trim(),
      'status': status,
      'paymentChannel': paymentChannel,
      'sourceApp': sourceApp?.trim(),
      'utrReference': utrReference?.trim(),
      'upiIdUsed': upiIdUsed?.trim(),
      'notes': notes?.trim(),
      'createdAt': now,
      'updatedAt': now,
      'isDeleted': false,
    };

    await _pushOrQueue(
      entityType: 'bank_payment',
      entityId: id,
      operation: 'insert',
      payload: payload,
      pushAction: () => _supabaseSync.pushBankPayment(payload),
      onSynced: (ts) => _local.updateBankPaymentById(
          id, BankPaymentsTableCompanion(syncedAt: Value(ts))),
    );

    return id;
  }

  Future<void> updateBankPayment(
    String id, {
    String? beneficiaryId,
    String? contactId,
    String? receiverName,
    String? receiverMobile,
    String? senderName,
    required double amount,
    required DateTime paymentDate,
    String? paymentTime,
    required String status,
    String paymentChannel = 'upi',
    String? sourceApp,
    String? utrReference,
    String? upiIdUsed,
    String? screenshotPath,
    String? notes,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than zero');
    }
    final existing = await _local.getBankPaymentById(id);
    if (existing == null) {
      throw StateError('Bank payment not found');
    }

    if (beneficiaryId != null && beneficiaryId.isNotEmpty) {
      final beneficiary = await _local.getBeneficiaryById(beneficiaryId);
      if (beneficiary != null) {
        await _ensureBeneficiarySyncedBeforePayment(beneficiary);
      }
    }
    if (contactId != null && contactId.isNotEmpty) {
      final contact = await _local.getContactById(contactId);
      if (contact != null) {
        await _ensureContactSyncedBeforePayment(contact);
      }
    }

    final cleanReceiverName = receiverName?.trim().isEmpty == true
        ? existing.receiverName
        : receiverName?.trim();
    final cleanReceiverMobile = receiverMobile?.trim().isEmpty == true
        ? existing.receiverMobile
        : receiverMobile?.trim();
    final cleanSender =
        senderName?.trim().isEmpty == true ? null : senderName?.trim();

    final now = _nowUtcIso();
    final dateStr =
        '${paymentDate.year.toString().padLeft(4, '0')}-${paymentDate.month.toString().padLeft(2, '0')}-${paymentDate.day.toString().padLeft(2, '0')}';

    await _local.updateBankPaymentById(
      id,
      BankPaymentsTableCompanion(
        beneficiaryId: Value(beneficiaryId),
        contactId: Value(contactId),
        receiverName: Value(cleanReceiverName),
        receiverMobile: Value(cleanReceiverMobile),
        senderName: Value(cleanSender),
        amount: Value(amount),
        paymentDate: Value(dateStr),
        paymentTime: Value(paymentTime?.trim()),
        status: Value(status),
        paymentChannel: Value(paymentChannel),
        sourceApp: Value(sourceApp?.trim()),
        utrReference: Value(utrReference?.trim()),
        upiIdUsed: Value(upiIdUsed?.trim()),
        screenshotPath: Value(screenshotPath?.trim()),
        notes: Value(notes?.trim()),
        updatedAt: Value(now),
        syncedAt: const Value(null),
      ),
    );

    final payload = {
      'id': id,
      'beneficiaryId': beneficiaryId,
      'contactId': contactId,
      'receiverName': cleanReceiverName,
      'receiverMobile': cleanReceiverMobile,
      'senderName': cleanSender,
      'amount': amount,
      'paymentDate': dateStr,
      'paymentTime': paymentTime?.trim(),
      'status': status,
      'paymentChannel': paymentChannel,
      'sourceApp': sourceApp?.trim(),
      'utrReference': utrReference?.trim(),
      'upiIdUsed': upiIdUsed?.trim(),
      'notes': notes?.trim(),
      'createdAt': existing.createdAt,
      'updatedAt': now,
      'isDeleted': false,
    };

    await _pushOrQueue(
      entityType: 'bank_payment',
      entityId: id,
      operation: 'update',
      payload: payload,
      pushAction: () => _supabaseSync.pushBankPayment(payload),
      onSynced: (ts) => _local.updateBankPaymentById(
          id, BankPaymentsTableCompanion(syncedAt: Value(ts))),
    );
  }

  Future<void> markBankPaymentDone(
    String id, {
    String? utrReference,
  }) async {
    final existing = await _local.getBankPaymentById(id);
    if (existing == null) {
      throw StateError('Bank payment not found');
    }
    final parsedDate =
        DateTime.tryParse(existing.paymentDate) ?? DateTime.now();
    await updateBankPayment(
      id,
      beneficiaryId: existing.beneficiaryId,
      contactId: existing.contactId,
      receiverName: existing.receiverName,
      receiverMobile: existing.receiverMobile,
      senderName: existing.senderName,
      amount: existing.amount,
      paymentDate: parsedDate,
      paymentTime: existing.paymentTime,
      status: 'done',
      paymentChannel: existing.paymentChannel,
      sourceApp: existing.sourceApp,
      utrReference: (utrReference != null && utrReference.trim().isNotEmpty)
          ? utrReference.trim()
          : existing.utrReference,
      upiIdUsed: existing.upiIdUsed,
      screenshotPath: existing.screenshotPath,
      notes: existing.notes,
    );
  }

  Future<void> deleteBankPayment(String id) async {
    await _local.softDeleteBankPayment(id);
    await _pushOrQueue(
      entityType: 'bank_payment',
      entityId: id,
      operation: 'delete',
      payload: {'id': id},
      pushAction: () => _supabaseSync.deleteBankPayment(id),
      onSynced: (ts) => _local.updateBankPaymentById(
          id, BankPaymentsTableCompanion(syncedAt: Value(ts))),
    );
  }

  // ──────────────────────────────────────────────────────────────
  // HELPERS
  // ──────────────────────────────────────────────────────────────

  Future<void> _pushOrQueue({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, dynamic> payload,
    required Future<bool> Function() pushAction,
    Future<void> Function(String syncedAt)? onSynced,
  }) async {
    if (await _isOnline) {
      try {
        final ok = await pushAction();
        if (ok) {
          if (onSynced != null) {
            await onSynced(DateTime.now().toUtc().toIso8601String());
          }
          return;
        }
      } catch (_) {
        // Fall through to sync queue when push fails
      }
    }
    await _queueForSync(entityType, entityId, operation, payload);
  }

  Future<void> _queueForSync(
    String entityType,
    String entityId,
    String operation,
    Map<String, dynamic> payload,
  ) =>
      _local.addToSyncQueue(
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payload: jsonEncode(payload),
      );

  String _directionForType(String txnType) => switch (txnType) {
        'purchase' || 'cash_out' => 'out',
        _ => 'in',
      };
}

class SyncResult {
  final bool success;
  final int pushed;
  final int pulled;
  final String? message;
  SyncResult(
      {required this.success, this.pushed = 0, this.pulled = 0, this.message});
}
