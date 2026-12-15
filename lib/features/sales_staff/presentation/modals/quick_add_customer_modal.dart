import 'package:material_ui/material_ui.dart';

import '../../../../core/services/firebase/firestore_repositories.dart';
import '../../../../core/services/firebase/session_service.dart';
import '../../../../core/widgets/widgets.dart';

Future<void> showQuickAddCustomerModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _QuickAddCustomerModalBody(),
  );
}

class _QuickAddCustomerModalBody extends StatefulWidget {
  const _QuickAddCustomerModalBody();

  @override
  State<_QuickAddCustomerModalBody> createState() =>
      _QuickAddCustomerModalBodyState();
}

class _QuickAddCustomerModalBodyState
    extends State<_QuickAddCustomerModalBody> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('បន្ថែមអតិថិជនថ្មី', style: theme.textTheme.titleLarge),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppInputField(
              label: 'ឈ្មោះអតិថិជន',
              hintText: 'ឧ. សុភ័ក្រ្ត',
              controller: _nameController,
            ),
            const SizedBox(height: 12),
            AppInputField(
              label: 'លេខទូរស័ព្ទ',
              hintText: '+855 12 778 990',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            AppInputField(
              label: 'អាសយដ្ឋានដឹកជញ្ជូន',
              hintText: 'ខណ្ឌទួលគោក, ភ្នំពេញ',
              controller: _addressController,
              maxLines: 2,
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'រក្សាទុកអតិថិជន',
              icon: Icons.person_add_alt_1_outlined,
              onPressed: () async {
                final session = SessionService();
                final storeId = await session.getStoreId();
                if (storeId != null && session.isFirebaseReady) {
                  final id = 'C-${DateTime.now().millisecondsSinceEpoch}';
                  await CustomerRepository().upsertCustomer(
                    storeId: storeId,
                    customerId: id,
                    name: _nameController.text.trim(),
                    phone: _phoneController.text.trim(),
                    address: _addressController.text.trim(),
                  );
                }
                if (!context.mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('បានបន្ថែមអតិថិជនថ្មី')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
