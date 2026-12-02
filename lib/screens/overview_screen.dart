import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/admin_data_models.dart';
import '../services/admin_state_service.dart';
import '../theme/admin_colors.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AdminStateService.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final activeLicenses = state.organizations
            .where((o) => o.status == OrgStatus.active)
            .fold<int>(0, (sum, o) => sum + o.employeeLimit);

        final now = DateTime.now();
        final syncIssueDevices = state.devices.where((d) {
          final hoursSinceSync = now.difference(d.lastSyncAt).inHours;
          return d.status == DeviceStatus.offline || hoursSinceSync >= 24;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page Header (Blueprint + ui-unslop)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Dashboard',
                              style: GoogleFonts.outfit(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: AdminColors.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                            /* NOT NEEDED PER CLIENT BLUEPRINT (kept commented)
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AdminColors.successSubtle,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AdminColors.success.withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: AdminColors.success,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Live Node Active',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AdminColors.success,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            */
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Overview of partners, businesses, active licenses, revenue, calls, and device sync',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: AdminColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Row(
                    children: [
                      /* NOT NEEDED PER CLIENT BLUEPRINT: Add Department (kept commented)
                      ElevatedButton.icon(
                        onPressed: () => state.setSection('organizations'),
                        icon: const Icon(Icons.add_business_rounded, size: 16),
                        label: const Text('Add Department'),
                      ),
                      */
                      ElevatedButton.icon(
                        onPressed: () => state.setSection('organizations'),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: Text(
                          'New Business',
                          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 6 Blueprint KPI Cards (Click any card -> opens relevant list)
              LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount = 1;
                  if (constraints.maxWidth > 1050) {
                    crossAxisCount = 3;
                  } else if (constraints.maxWidth > 650) {
                    crossAxisCount = 2;
                  }

                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 132,
                    children: [
                      _buildMetricCard(
                        title: 'Total Partners',
                        value: '12',
                        subtext: 'Static UI • Partners flow pending',
                        icon: Icons.handshake_outlined,
                        accentColor: AdminColors.warning,
                        badgeLabel: 'Static',
                        isStatic: true,
                        onTap: () => _showPendingFlowNotice(
                          context,
                          'White-label Partners flow (partners collection) will be connected in the next phase.',
                        ),
                      ),
                      _buildMetricCard(
                        title: 'Total Businesses',
                        value: '${state.totalOrganizations}',
                        subtext: '${state.activeOrganizations} active businesses',
                        icon: Icons.business_outlined,
                        accentColor: AdminColors.primary,
                        badgeLabel: 'Live',
                        onTap: () => state.setSection('organizations'),
                      ),
                      _buildMetricCard(
                        title: 'Active Licenses',
                        value: NumberFormat('#,##0').format(activeLicenses),
                        subtext: '${state.totalAgents} devices linked',
                        icon: Icons.badge_outlined,
                        accentColor: AdminColors.accentCyan,
                        badgeLabel: 'Live',
                        onTap: () => state.setSection('organizations'),
                      ),
                      _buildMetricCard(
                        title: "This Month's Revenue",
                        value: '₹1,48,500',
                        subtext: 'Static UI • Wallet & billing pending',
                        icon: Icons.account_balance_wallet_outlined,
                        accentColor: AdminColors.warning,
                        badgeLabel: 'Static',
                        isStatic: true,
                        onTap: () => _showPendingFlowNotice(
                          context,
                          'Wallet & Transactions flow (wallet_txns collection) will be connected in the next phase.',
                        ),
                      ),
                      _buildMetricCard(
                        title: "Today's Total Calls",
                        value: NumberFormat('#,##0').format(state.totalCallsToday),
                        subtext: '${NumberFormat('#,##0').format(state.totalCallsAllTime)} total synced',
                        icon: Icons.call_outlined,
                        accentColor: AdminColors.success,
                        badgeLabel: 'Live',
                        onTap: () => state.setSection('calls'),
                      ),
                      _buildMetricCard(
                        title: 'Sync-Issue Devices',
                        value: '${syncIssueDevices.length}',
                        subtext: '${state.totalAgents} total devices',
                        icon: Icons.sync_problem_outlined,
                        accentColor: syncIssueDevices.isNotEmpty ? AdminColors.error : AdminColors.success,
                        badgeLabel: 'Live',
                        onTap: () => state.setSection('devices'),
                      ),

                      /* NOT NEEDED PER CLIENT BLUEPRINT (kept commented)
                      _buildMetricCard(
                        title: 'System Uptime & SLA',
                        value: '${state.systemUptime}%',
                        subtext: 'Firestore cluster optimal',
                        icon: Icons.speed_rounded,
                        accentColor: AdminColors.warning,
                        growth: state.isLiveConnected ? 'Live Stream Active' : 'Connecting...',
                      ),
                      */
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // Blueprint Overview Panels: Businesses (Live) + Sync-Issue Devices (Live) + Partners (Static Preview)
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 1000;
                  return isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: _buildBusinessesPanel(state),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 4,
                              child: Column(
                                children: [
                                  _buildSyncIssuesPanel(state, syncIssueDevices),
                                  const SizedBox(height: 16),
                                  _buildStaticPartnersPreviewPanel(),
                                ],
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _buildBusinessesPanel(state),
                            const SizedBox(height: 16),
                            _buildSyncIssuesPanel(state, syncIssueDevices),
                            const SizedBox(height: 16),
                            _buildStaticPartnersPreviewPanel(),
                          ],
                        );
                },
              ),

              /* NOT NEEDED PER CLIENT BLUEPRINT: Real-Time Call Stream, Top Departments & Node Telemetry (kept commented)
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 1000;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: Live Call Stream
                      Expanded(
                        flex: isWide ? 6 : 1,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AdminColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AdminColors.border),
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.stream_rounded, color: AdminColors.primaryLight, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Real-Time Call Stream',
                                        style: GoogleFonts.outfit(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AdminColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  TextButton(
                                    onPressed: () => state.setSection('calls'),
                                    child: Row(
                                      children: [
                                        Text('View All Logs', style: GoogleFonts.inter(fontSize: 12, color: AdminColors.primaryLight)),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.arrow_forward_rounded, size: 14, color: AdminColors.primaryLight),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (state.callLogs.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 36),
                                  child: Center(
                                    child: Text(
                                      'Waiting for live SIM sync...',
                                      style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textSecondary),
                                    ),
                                  ),
                                )
                              else
                                ...state.callLogs.take(6).map((log) => _buildLiveCallItem(log)),
                            ],
                          ),
                        ),
                      ),
                      if (isWide) const SizedBox(width: 20),
                      if (isWide)
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              // Top Departments
                              Container(
                                decoration: BoxDecoration(
                                  color: AdminColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AdminColors.border),
                                ),
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Top Departments', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: AdminColors.textPrimary)),
                                    const SizedBox(height: 16),
                                    ...state.topOrganizations.take(5).map((org) => _buildOrgRankItem(org)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              // Node Telemetry
                              Container(
                                decoration: BoxDecoration(
                                  color: AdminColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AdminColors.border),
                                ),
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Node Telemetry', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: AdminColors.textPrimary)),
                                    const SizedBox(height: 14),
                                    _buildTelemetryRow('Android App Releases', 'v2.17.2 Active', AdminColors.success),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
              */
            ],
          ),
        );
      },
    );
  }

  void _showPendingFlowNotice(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AdminColors.surfaceElevated,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtext,
    required IconData icon,
    required Color accentColor,
    required String badgeLabel,
    bool isStatic = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: AdminColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AdminColors.border),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(icon, color: AdminColors.textTertiary, size: 18),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AdminColors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        subtext,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 12, color: AdminColors.textTertiary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isStatic ? AdminColors.warningSubtle : AdminColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isStatic ? AdminColors.warning.withValues(alpha: 0.35) : AdminColors.border,
                        ),
                      ),
                      child: Text(
                        badgeLabel,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isStatic ? AdminColors.warning : accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessesPanel(AdminStateService state) {
    final businesses = state.organizations.take(6).toList();
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Businesses',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${state.totalOrganizations}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AdminColors.textTertiary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => state.setSection('organizations'),
                child: Text(
                  'View all',
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AdminColors.primaryLight),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (businesses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No businesses registered yet',
                  style: GoogleFonts.inter(fontSize: 13, color: AdminColors.textTertiary),
                ),
              ),
            )
          else
            ...businesses.map((org) {
              final isActive = org.status == OrgStatus.active;
              return InkWell(
                onTap: () => state.setSection('organizations'),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isActive ? AdminColors.success : AdminColors.warning,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              org.name,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AdminColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${org.ownerName} • ${org.plan}',
                              style: GoogleFonts.inter(fontSize: 12, color: AdminColors.textTertiary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${org.activeEmployeesCount}/${org.employeeLimit} licenses',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AdminColors.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildSyncIssuesPanel(AdminStateService state, List<AdminDevice> syncIssueDevices) {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sync-Issue Devices',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () => state.setSection('devices'),
                child: Text(
                  'View all',
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AdminColors.primaryLight),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (syncIssueDevices.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, size: 16, color: AdminColors.success),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'All ${state.totalAgents} devices are syncing normally',
                      style: GoogleFonts.inter(fontSize: 13, color: AdminColors.textSecondary),
                    ),
                  ),
                ],
              ),
            )
          else
            ...syncIssueDevices.take(4).map((dev) {
              return InkWell(
                onTap: () => state.setSection('devices'),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.sync_problem_outlined, size: 16, color: AdminColors.error),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dev.agentName,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AdminColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${dev.deviceModel} • ${dev.appVersion}',
                              style: GoogleFonts.inter(fontSize: 12, color: AdminColors.textTertiary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        DateFormat('d MMM').format(dev.lastSyncAt),
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AdminColors.textTertiary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildStaticPartnersPreviewPanel() {
    const staticPartners = [
      {'name': 'RK Call', 'domain': 'crm.rkcall.in', 'businesses': '8 businesses', 'wallet': '₹42,000'},
      {'name': 'Metro Dial', 'domain': 'app.metrodial.in', 'businesses': '5 businesses', 'wallet': '₹18,500'},
      {'name': 'Apex Sales', 'domain': 'sales.apexcall.co', 'businesses': '3 businesses', 'wallet': '₹9,200'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'White-label Partners',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AdminColors.warningSubtle,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AdminColors.warning.withValues(alpha: 0.35)),
                ),
                child: Text(
                  'Static Preview',
                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: AdminColors.warning),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Sample UI — live partners collection will be wired next',
            style: GoogleFonts.inter(fontSize: 12, color: AdminColors.textTertiary),
          ),
          const SizedBox(height: 12),
          ...staticPartners.map((p) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p['name']!,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AdminColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${p['domain']} • ${p['businesses']}',
                          style: GoogleFonts.inter(fontSize: 12, color: AdminColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    p['wallet']!,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AdminColors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  /* NOT NEEDED PER CLIENT BLUEPRINT: Old Overview helper widgets (kept commented)
  Widget _buildLiveCallItem(AdminCallLog log) { ... }
  Widget _buildOrgRankItem(AdminOrganization org) { ... }
  Widget _buildTelemetryRow(String label, String value, Color color) { ... }
  */
}
