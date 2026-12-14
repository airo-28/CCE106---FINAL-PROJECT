import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../providers/order_draft_provider.dart';
import '../../providers/services_provider.dart';
import '../shared/shared.dart';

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
      appBar: const WashNowAppBar(title: 'Select Service'),
      body: SafeArea(
        child: Column(
          children: [
            const BookingStepHeader(currentStep: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.page,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Choose Laundry Service'),
                      const SizedBox(height: AppSpacing.md),

                      ...services.map((svc) {
                        final isSelected = draft.selectedService?.id == svc.id;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: AppCard(
                            selected: isSelected,
                            onTap: () => draft.setService(svc),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.cobalt
                                        : AppColors.cobaltTint,
                                    borderRadius: AppRadius.controlAll,
                                  ),
                                  child: Center(
                                    child: AppSvgIcon(
                                      AppSvgIcon.forService(svc.iconKey),
                                      size: 20,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.cobalt,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        svc.name,
                                        style: AppTextStyles.titleMedium,
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        svc.description,
                                        style: AppTextStyles.caption,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        '${Formatters.peso(svc.rate)} / ${svc.unitLabel}',
                                        style: AppTextStyles.figure.copyWith(
                                          fontSize: 14,
                                          color: AppColors.cobalt,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Radio<String>(
                                  value: svc.id,
                                  groupValue: draft.selectedService?.id,
                                  onChanged: (_) => draft.setService(svc),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: AppSpacing.sm),
                      SectionHeader(
                        title: 'Estimated Quantity',
                        subtitle:
                            draft.selectedService?.unit == ServiceUnit.piece
                            ? 'Specify number of pieces (confirmed at shop)'
                            : 'Specify estimated kilograms (re-weighed at shop)',
                      ),
                      const SizedBox(height: AppSpacing.md),

                      AppCard(
                        child: Row(
                          children: [
                            IconButton.filledTonal(
                              onPressed: () => _updateQuantity(
                                draft.selectedService?.unit == ServiceUnit.piece
                                    ? -1.0
                                    : -0.5,
                              ),
                              icon: const Icon(Icons.remove),
                            ),
                            const SizedBox(width: AppSpacing.base),
                            Expanded(
                              child: TextFormField(
                                controller: _qtyController,
                                textAlign: TextAlign.center,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  labelText: 'Quantity',
                                  suffixText:
                                      draft.selectedService?.unitLabel ?? 'kg',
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
                            const SizedBox(width: AppSpacing.base),
                            IconButton.filled(
                              onPressed: () => _updateQuantity(
                                draft.selectedService?.unit == ServiceUnit.piece
                                    ? 1.0
                                    : 0.5,
                              ),
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.lg),
                      const SectionHeader(
                        title: 'Special Instructions (Optional)',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _instructionsController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Separate white clothes, delicate fabric, extra conditioner',
                        ),
                        onChanged: draft.setSpecialInstructions,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Subtotal Bar
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Estimated Subtotal',
                            style: AppTextStyles.label,
                          ),
                          CountUpNumber(
                            value: draft.subtotal,
                            builder: Formatters.peso,
                            style: AppTextStyles.figureLarge.copyWith(
                              color: AppColors.cobalt,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PrimaryButton(
                      label: 'Next',
                      icon: Icons.arrow_forward,
                      isFullWidth: false,
                      onPressed: draft.isStep1Valid
                          ? () {
                              if (_formKey.currentState!.validate()) {
                                Navigator.of(context)
                                    .pushNamed(Routes.pickupDelivery);
                              }
                            }
                          : null,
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
}
