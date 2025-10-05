import 'package:flutter/material.dart';
import 'package:myapp/utils/app_spacing.dart';
import 'widgets/webhook_stat_card.dart';
import './widgets/dropdown_form.dart';
import 'widgets/webhook_card.dart';
import 'widgets/webhook_json.dart';

class MyWebhookPage extends StatelessWidget {
  const MyWebhookPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text(
              'Configuration des Webhooks',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,

            // ----------------- GridView -----------------
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1,
              children: [
                WebhookCard(
                  number: 1,
                  label: ' Total',
                  bgColor: Colors.transparent,
                  textColor: Colors.black,
                ),
                WebhookCard(
                  number: 2,
                  label: 'Actifs',
                  bgColor: Colors.transparent,
                  textColor: Colors.black,
                ),
                WebhookCard(
                  number: 3,
                  label: 'Inactifs',
                  bgColor: Colors.transparent,
                  textColor: Colors.black,
                ),
              ],
            ),
            AppSpacing.large,
            // ----------------- Fin GridView -----------------
            DropdownForm(),
            AppSpacing.large,
            // -------------- Les webhooks --------------
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(Icons.settings_outlined, color: Colors.black),
                        SizedBox(width: 8.0),
                        AppSpacing.small,
                        Text(
                          'Webhooks configurés',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.medium,
                    MyWebhookCard(
                      label: 'Webhook Label',
                      status: true,
                      endpoint: 'https://example.com/webhook',
                      operator: 'John Doe',
                      updateAt: "ldldmklmkl",
                    ),
                    AppSpacing.medium,
                    MyWebhookCard(
                      label: 'Webhook Label',
                      status: true,
                      endpoint: 'https://example.com/webhook',
                      operator: 'John Doe',
                      updateAt: "ldldmklmkl",
                    ),
                    AppSpacing.medium,
                    MyWebhookCard(
                      label: 'Webhook Label',
                      status: true,
                      endpoint: 'https://example.com/webhook',
                      operator: 'John Doe',
                      updateAt: "ldldmklmkl",
                    ),

                    // Version principale
                  ],
                ),
              ),
            ),
            AppSpacing.large,

            JsonDataFormat(),

            // // Version améliorée
            // JsonDataFormatEnhanced(),

            // // Version compacte
            // JsonDataFormatCompact(),
          ],
        ),
      ),
    );
  }
}
