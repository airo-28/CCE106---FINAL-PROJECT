import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../providers/order_draft_provider.dart';
import '../../providers/services_provider.dart';
import '../shared/washnow_app_bar.dart';

class SelectServicePage extends StatefulWidget {
  const SelectServicePage({super.key});

  @override
  State<SelectServicePage> createState() => _SelectServicePageState();
}

class _SelectServicePageState extends State<SelectServicePage> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController();
  final _instructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final draft = context.read<OrderDraftProvider>();
    _qtyController.text = draft.estimatedQuantity.toStringAsFixed(1);
    _instructionsController.text = draft.specialInstructions;
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _updateQuantity(double delta) {
    final current = double.tryParse(_qtyController.text) ?? 1.0;
    final next = (current + delta).clamp(0.5, 50.0);
    _qtyController.text = next.toStringAsFixed(1);
    context.read<OrderDraftProvider>().setQuantity(next);
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<OrderDraftProvider>();
    final services = context.watch<ServicesProvider>().activeServices;

    return Scaffold(
      appBar: const WashNowAppBar(title: 'Select Service (1 of 3)'),
      body: SafeArea(
        child: Column(
          children: [
            // Stepper indicator banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: Colors.white,
              child: Row(
                children: [
                  _buildStepIndicator(1, 'Service', true),
                  _buildStepLine(false),
                  _buildStepIndicator(2, 'Schedule', false),
                  _buildStepLine(false),
                  _buildStepIndicator(3, 'Payment', false),
                ],
              ),
            ),
            const Divider(height: 1),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Choose Laundry Service',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),

                      // Service Cards / Radio tiles
                      ...services.map((svc) {
                        final isSelected = draft.selectedService?.id == svc.id;
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected
                                  ? WashNowTheme.primaryBlue
                                  : Colors.grey.shade200,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              draft.setService(svc);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Radio<String>(
                                    value: svc.id,
                                    groupValue: draft.selectedService?.id,
                                    onChanged: (_) => draft.setService(svc),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          svc.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          svc.description,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${Formatters.peso(svc.rate)} / ${svc.unitLabel}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: WashNowTheme.primaryBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 20),
                      const Text(
                        'Estimated Quantity',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        draft.selectedService?.unit == ServiceUnit.piece
                            ? 'Specify number of pieces (exact count confirmed at shop)'
                            : 'Specify estimated kilograms (re-weighed at DC Laundry shop)',
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      const SizedBox(height: 12),

                      // Quantity Selector with +/- buttons
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              IconButton.filledTonal(
                                onPressed: () => _updateQuantity(-0.5),
                                icon: const Icon(Icons.remove),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: _qtyController,
                                  textAlign: TextAlign.center,
                                  keyboardType: const TextInputType.numberWithOptions(
                                      decimal: true),
                                  decoration: InputDecoration(
                                    labelText: 'Quantity',
                                    suffixText: draft.selectedService?.unitLabel ?? 'kg',
                                  ),
                                  validator: (v) =>
                                      Validators.positiveNumber(v, 'Quantity'),
                                  onChanged: (val) {
                                    final d = double.tryParse(val);
                                    if (d != null && d > 0) {
                                      draft.setQuantity(d);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              IconButton.filled(
                                onPressed: () => _updateQuantity(0.5),
                                icon: const Icon(Icons.add),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Text(
                        'Special Instructions (Optional)',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _instructionsController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText:
                              'e.g. Separate white clothes, delicate fabric, extra fabric conditioner',
                        ),
                        onChanged: (text) => draft.setSpecialInstructions(text),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Live Estimated Total Bottom Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(15),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Estimated Subtotal',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            Formatters.peso(draft.subtotal),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: WashNowTheme.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: draft.isStep1Valid
                          ? () {
                              if (_formKey.currentState!.validate()) {
                                Navigator.of(context)
                                    .pushNamed(Routes.pickupDelivery);
                              }
                            }
                          : null,
                      child: const Row(
                        children: [
                          Text('Next'),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 18),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label, bool active) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor:
              active ? WashNowTheme.primaryBlue : Colors.grey.shade300,
          child: Text(
            '$step',
            style: TextStyle(
              fontSize: 12,
              color: active ? Colors.white : Colors.grey.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? WashNowTheme.primaryBlue : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool done) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: done ? WashNowTheme.primaryBlue : Colors.grey.shade300,
      ),
    );
  }
}
