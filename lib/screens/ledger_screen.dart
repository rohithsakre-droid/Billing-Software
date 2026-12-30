import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/customer.dart';
import '../models/invoice.dart';
import '../models/party_ledger.dart';

class LedgerScreen extends StatefulWidget {
  final int refreshTick;

  const LedgerScreen({super.key, this.refreshTick = 0});

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  List<PartyAccount> _parties = [];
  List<Customer> _customers = [];
  List<Invoice> _invoices = [];
  int? _selectedPartyId;
  String _filter = 'All'; // 'All', 'Get', 'Give', 'Settled'
  bool _isLoading = true;
  final TextEditingController _searchCtrl = TextEditingController();

  final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹ ',
    decimalDigits: 2,
  );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant LedgerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) {
      _loadData(silent: true);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);
    final parties = await DBHelper.getAllParties();
    final customers = await DBHelper.getAllCustomers();
    final invoices = await DBHelper.getAllInvoices();
    if (mounted) {
      setState(() {
        _parties = parties;
        _customers = customers;
        _invoices = invoices;
        if (_selectedPartyId == null && parties.isNotEmpty) {
          _selectedPartyId = parties.first.id;
        } else if (_selectedPartyId != null &&
            !parties.any((p) => p.id == _selectedPartyId)) {
          _selectedPartyId = parties.isNotEmpty ? parties.first.id : null;
        }
        _isLoading = false;
      });
    }
  }

  List<PartyAccount> get _filteredParties {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _parties.where((p) {
      if (q.isNotEmpty &&
          !p.name.toLowerCase().contains(q) &&
          !p.phone.toLowerCase().contains(q)) {
        return false;
      }
      if (_filter == 'Get') return p.youllGet > 0;
      if (_filter == 'Give') return p.youllGive > 0;
      if (_filter == 'Settled') return p.youllGet == 0 && p.youllGive == 0;
      return true;
    }).toList();
  }

  PartyAccount? get _selectedParty {
    if (_selectedPartyId == null) return null;
    for (final p in _parties) {
      if (p.id == _selectedPartyId) return p;
    }
    return null;
  }

  Future<void> _showPartyDialog([PartyAccount? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Party' : 'Edit Party'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (existing == null && _customers.isNotEmpty) ...[
                  DropdownButtonFormField<Customer>(
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Quick Fill from Customers (Optional)',
                      border: OutlineInputBorder(),
                    ),
                    items: _customers
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.name),
                            ))
                        .toList(),
                    onChanged: (c) {
                      if (c != null) {
                        nameCtrl.text = c.name;
                        phoneCtrl.text = c.phone;
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Party / Person / Business Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final party = PartyAccount(
                  id: existing?.id,
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  notes: notesCtrl.text.trim(),
                  createdAt: existing?.createdAt,
                );
                if (existing == null) {
                  final newId = await DBHelper.insertParty(party);
                  _selectedPartyId = newId;
                } else {
                  await DBHelper.updateParty(party);
                }
                if (ctx.mounted) Navigator.of(ctx).pop(true);
              }
            },
            child: Text(existing == null ? 'Add Party' : 'Update'),
          ),
        ],
      ),
    );

    if (saved == true) _loadData();
  }

  Future<void> _showAddTransactionDialog(
    PartyAccount party,
    String type,
  ) async {
    final isReceivable = type == PartyTransaction.typeReceivable;
    final amountCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
      text: DateFormat('dd-MM-yyyy').format(DateTime.now()),
    );
    final noteCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isReceivable
              ? 'Others Pay Me (You\'ll Get) — ${party.name}'
              : 'I Pay Others (You\'ll Give) — ${party.name}',
        ),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: amountCtrl,
                  autofocus: true,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Amount (₹) *',
                    prefixText: '₹ ',
                    border: const OutlineInputBorder(),
                    helperText: isReceivable
                        ? 'Increases what they owe you (or reduces what you owe them)'
                        : 'Increases what you owe them (or reduces what they owe you)',
                    helperMaxLines: 2,
                  ),
                  validator: (v) {
                    final parsed = double.tryParse((v ?? '').trim());
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a valid amount > 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: dateCtrl,
                  decoration: InputDecoration(
                    labelText: 'Date (DD-MM-YYYY) *',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_today, size: 18),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          dateCtrl.text =
                              DateFormat('dd-MM-yyyy').format(picked);
                        }
                      },
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Note / Bill Ref (Optional)',
                    hintText: 'e.g. Invoice #512, Cash paid, Stock purchase',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isReceivable ? Colors.green.shade700 : Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final tx = PartyTransaction(
                  partyId: party.id!,
                  type: type,
                  amount: double.parse(amountCtrl.text.trim()),
                  date: dateCtrl.text.trim(),
                  note: noteCtrl.text.trim(),
                );
                await DBHelper.insertPartyTransaction(tx);
                if (ctx.mounted) Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('Save Entry'),
          ),
        ],
      ),
    );

    if (saved == true) _loadData();
  }

  Future<void> _importFromInvoice(PartyAccount party) async {
    if (_invoices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No saved invoices/estimates available.')),
      );
      return;
    }

    final selected = await showDialog<Invoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Import Bill to ${party.name}'),
        content: SizedBox(
          width: 480,
          height: 360,
          child: ListView.separated(
            itemCount: _invoices.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, idx) {
              final inv = _invoices[idx];
              return ListTile(
                title: Text('${inv.docType} #${inv.invoiceNumber} — ${inv.customerName}'),
                subtitle: Text('Date: ${inv.date}'),
                trailing: Text(
                  _inr.format(inv.grandTotal),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () => Navigator.of(ctx).pop(inv),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selected != null && party.id != null) {
      await DBHelper.insertPartyTransaction(
        PartyTransaction(
          partyId: party.id!,
          type: PartyTransaction.typeReceivable,
          amount: selected.grandTotal,
          date: selected.date,
          note: '${selected.docType} #${selected.invoiceNumber}',
        ),
      );
      _loadData();
    }
  }

  Future<void> _deleteParty(PartyAccount party) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Party'),
        content: Text(
          'Delete "${party.name}" and all its ledger entries?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && party.id != null) {
      await DBHelper.deleteParty(party.id!);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double totalGet = _parties.fold(0.0, (s, p) => s + p.youllGet);
    final double totalGive = _parties.fold(0.0, (s, p) => s + p.youllGive);
    final double net = totalGet - totalGive;
    final filtered = _filteredParties;
    final selected = _selectedParty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payables & Receivables (Khata / Ledger)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadData,
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.person_add, size: 18),
            label: const Text('Add Party'),
            onPressed: () => _showPartyDialog(),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Top Summary Cards (Vyapar style)
            Row(
              children: [
                Expanded(
                  child: Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Others Pay Me (You\'ll Get)',
                            style: TextStyle(
                              color: Colors.green.shade900,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _inr.format(totalGet),
                            style: TextStyle(
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'I Pay Others (You\'ll Give)',
                            style: TextStyle(
                              color: Colors.red.shade900,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _inr.format(totalGive),
                            style: TextStyle(
                              color: Colors.red.shade800,
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Net Position',
                            style: TextStyle(
                              color: Colors.blue.shade900,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            net >= 0
                                ? '+${_inr.format(net)} (Receivable)'
                                : '-${_inr.format(net.abs())} (Payable)',
                            style: TextStyle(
                              color: net >= 0
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Master-Detail Ledger Body
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Left: Party List
                        SizedBox(
                          width: 370,
                          child: Card(
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    children: [
                                      TextField(
                                        controller: _searchCtrl,
                                        decoration: const InputDecoration(
                                          hintText: 'Search party...',
                                          prefixIcon: Icon(Icons.search, size: 18),
                                          border: OutlineInputBorder(),
                                          isDense: true,
                                        ),
                                        onChanged: (_) => setState(() {}),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          for (final f in [
                                            ('All', 'All'),
                                            ('Get', 'You\'ll Get'),
                                            ('Give', 'You\'ll Give'),
                                            ('Settled', 'Settled'),
                                          ])
                                            Expanded(
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                                child: ChoiceChip(
                                                  label: SizedBox(
                                                    width: double.infinity,
                                                    child: Text(
                                                      f.$2,
                                                      textAlign: TextAlign.center,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: const TextStyle(fontSize: 11),
                                                    ),
                                                  ),
                                                  showCheckmark: false,
                                                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                                                  visualDensity: VisualDensity.compact,
                                                  selected: _filter == f.$1,
                                                  onSelected: (_) {
                                                    setState(() => _filter = f.$1);
                                                  },
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(height: 1),
                                Expanded(
                                  child: filtered.isEmpty
                                      ? const Center(
                                          child: Text(
                                            'No parties found.\nClick "Add Party" to start.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(color: Colors.grey),
                                          ),
                                        )
                                      : ListView.separated(
                                          itemCount: filtered.length,
                                          separatorBuilder: (_, _) =>
                                              const Divider(height: 1),
                                          itemBuilder: (_, idx) {
                                            final p = filtered[idx];
                                            final isSel = p.id == _selectedPartyId;
                                            return ListTile(
                                              selected: isSel,
                                              selectedTileColor:
                                                  Colors.blue.shade50,
                                              title: Text(
                                                p.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              subtitle: p.phone.isNotEmpty
                                                  ? Text(p.phone,
                                                      style: const TextStyle(
                                                          fontSize: 12))
                                                  : null,
                                              trailing: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  if (p.youllGet > 0) ...[
                                                    Text(
                                                      _inr.format(p.youllGet),
                                                      style: TextStyle(
                                                        color: Colors.green.shade800,
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                    Text(
                                                      'You\'ll Get',
                                                      style: TextStyle(
                                                        color: Colors.green.shade700,
                                                        fontSize: 10,
                                                      ),
                                                    ),
                                                  ] else if (p.youllGive > 0) ...[
                                                    Text(
                                                      _inr.format(p.youllGive),
                                                      style: TextStyle(
                                                        color: Colors.red.shade800,
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                    Text(
                                                      'You\'ll Give',
                                                      style: TextStyle(
                                                        color: Colors.red.shade700,
                                                        fontSize: 10,
                                                      ),
                                                    ),
                                                  ] else
                                                    const Text(
                                                      'Settled',
                                                      style: TextStyle(
                                                        color: Colors.grey,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              onTap: () {
                                                setState(() {
                                                  _selectedPartyId = p.id;
                                                });
                                              },
                                            );
                                          },
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Right: Selected Party Transactions
                        Expanded(
                          child: selected == null
                              ? const Card(
                                  child: Center(
                                    child: Text(
                                      'Select a party or click "Add Party" to track payables & receivables.',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                )
                              : Card(
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    selected.name,
                                                    style: const TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                  if (selected.phone.isNotEmpty ||
                                                      selected.notes.isNotEmpty)
                                                    Text(
                                                      [
                                                        if (selected.phone.isNotEmpty)
                                                          selected.phone,
                                                        if (selected.notes.isNotEmpty)
                                                          selected.notes,
                                                      ].join(' • '),
                                                      style: TextStyle(
                                                        color: Colors.grey.shade700,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color: selected.youllGet > 0
                                                    ? Colors.green.shade50
                                                    : (selected.youllGive > 0
                                                        ? Colors.red.shade50
                                                        : Colors.grey.shade100),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                selected.youllGet > 0
                                                    ? 'You\'ll Get: ${_inr.format(selected.youllGet)}'
                                                    : (selected.youllGive > 0
                                                        ? 'You\'ll Give: ${_inr.format(selected.youllGive)}'
                                                        : 'Settled (₹ 0.00)'),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: selected.youllGet > 0
                                                      ? Colors.green.shade800
                                                      : (selected.youllGive > 0
                                                          ? Colors.red.shade800
                                                          : Colors.grey.shade700),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            IconButton(
                                              icon: const Icon(Icons.edit),
                                              tooltip: 'Edit Party',
                                              onPressed: () =>
                                                  _showPartyDialog(selected),
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.red,
                                              ),
                                              tooltip: 'Delete Party',
                                              onPressed: () =>
                                                  _deleteParty(selected),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16.0,
                                        ),
                                        child: Wrap(
                                          spacing: 10,
                                          runSpacing: 8,
                                          children: [
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.green.shade700,
                                                foregroundColor: Colors.white,
                                              ),
                                              icon: const Icon(
                                                  Icons.arrow_downward,
                                                  size: 16),
                                              label: const Text(
                                                  'Others Pay Me (You\'ll Get)'),
                                              onPressed: () =>
                                                  _showAddTransactionDialog(
                                                selected,
                                                PartyTransaction.typeReceivable,
                                              ),
                                            ),
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.red.shade700,
                                                foregroundColor: Colors.white,
                                              ),
                                              icon: const Icon(
                                                  Icons.arrow_upward,
                                                  size: 16),
                                              label: const Text(
                                                  'I Pay Others (You\'ll Give)'),
                                              onPressed: () =>
                                                  _showAddTransactionDialog(
                                                selected,
                                                PartyTransaction.typePayable,
                                              ),
                                            ),
                                            OutlinedButton.icon(
                                              icon: const Icon(
                                                  Icons.receipt_long,
                                                  size: 16),
                                              label: const Text(
                                                  'Import from Saved Bill'),
                                              onPressed: () =>
                                                  _importFromInvoice(selected),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      const Divider(height: 1),
                                      Expanded(
                                        child: selected.transactions.isEmpty
                                            ? const Center(
                                                child: Text(
                                                  'No entries yet. Record an amount above.',
                                                  style: TextStyle(
                                                      color: Colors.grey),
                                                ),
                                              )
                                            : ListView.separated(
                                                itemCount: selected
                                                    .transactions.length,
                                                separatorBuilder: (_, _) =>
                                                    const Divider(height: 1),
                                                itemBuilder: (_, idx) {
                                                  final tx = selected
                                                      .transactions[idx];
                                                  return ListTile(
                                                    leading: CircleAvatar(
                                                      backgroundColor:
                                                          tx.isReceivable
                                                              ? Colors
                                                                  .green.shade50
                                                              : Colors
                                                                  .red.shade50,
                                                      child: Icon(
                                                        tx.isReceivable
                                                            ? Icons
                                                                .arrow_downward
                                                            : Icons
                                                                .arrow_upward,
                                                        color: tx.isReceivable
                                                            ? Colors
                                                                .green.shade800
                                                            : Colors
                                                                .red.shade800,
                                                        size: 18,
                                                      ),
                                                    ),
                                                    title: Text(
                                                      tx.isReceivable
                                                          ? 'Others Pay Me (Receivable)'
                                                          : 'I Pay Others (Payable)',
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                    subtitle: Text(
                                                      [
                                                        tx.date,
                                                        if (tx.note.isNotEmpty)
                                                          tx.note,
                                                      ].join(' • '),
                                                    ),
                                                    trailing: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Text(
                                                          '${tx.isReceivable ? '+' : '-'}${_inr.format(tx.amount)}',
                                                          style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 15,
                                                            color: tx.isReceivable
                                                                ? Colors.green
                                                                    .shade800
                                                                : Colors.red
                                                                    .shade800,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 8),
                                                        IconButton(
                                                          icon: const Icon(
                                                            Icons
                                                                .delete_outline,
                                                            size: 18,
                                                            color: Colors.grey,
                                                          ),
                                                          tooltip:
                                                              'Delete Entry',
                                                          onPressed: () async {
                                                            if (tx.id != null) {
                                                              await DBHelper
                                                                  .deletePartyTransaction(
                                                                      tx.id!);
                                                              _loadData();
                                                            }
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
