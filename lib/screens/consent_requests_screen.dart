import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/dashboard_provider.dart';
import '../models/consent_request.dart';
import '../utils/app_colors.dart';
import '../widgets/status_chip.dart';

class ConsentRequestsScreen extends StatelessWidget {
  const ConsentRequestsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    final requests = dashboard.consentRequests;

    if (requests.isEmpty) {
      return const Center(child: Text('No consent requests pending.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Dr. ${request.doctorName}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    StatusChip(
                      label: request.status.name,
                      color: request.status == ConsentStatus.pending
                          ? AppColors.warning
                          : request.status == ConsentStatus.approved
                          ? AppColors.success
                          : AppColors.error,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  request.clinicName,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Date: ${request.date}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                const Text(
                  'This doctor is requesting access to your medical history and past prescriptions.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 16),
                if (request.status == ConsentStatus.pending)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            dashboard.updateConsentStatus(request.id, 'denied');
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                          ),
                          child: const Text('Deny'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            dashboard.updateConsentStatus(
                              request.id,
                              'approved',
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                          ),
                          child: const Text('Approve'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
