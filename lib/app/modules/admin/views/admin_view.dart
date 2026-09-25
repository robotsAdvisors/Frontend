import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/redemption_code_model.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_pages.dart';
import '../controllers/admin_controller.dart';
import '../../../../config/theme/app_tokens.dart';

class AdminView extends StatefulWidget {
  const AdminView({Key? key}) : super(key: key);

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  static const Color _purple = Violeta.c600;
  static const Color _purpleLight = Violeta.c100;
  static const Color _bg = Color(0xFFF6F7FB);

  late final AdminController _ctrl;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<AdminController>();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Row(
        children: [
          _sidebar(context),
          Expanded(child: _mainArea(context)),
        ],
      ),
    );
  }

  // ─── SIDEBAR ─────────────────────────────────────────────────────────────────

  Widget _sidebar(BuildContext context) {
    return Container(
      width: 220,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _purple,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.store, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // storeId.value observed so Obx rebuilds when store loads
                      Obx(() {
                        _ctrl.storeId.value;
                        return Text(
                          _ctrl.currentStore.name,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        );
                      }),
                      Obx(() {
                        _ctrl.storeId.value;
                        final sub = _ctrl.currentStore.subtitle;
                        return Text(
                          sub.isNotEmpty ? sub : 'Gestión de Tienda',
                          style: const TextStyle(
                              fontSize: 10, color: Gris.c500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 8),
          _navItem(icon: Icons.home_outlined, label: 'Inicio', selected: true),
          _navItem(
            icon: Icons.star_outline,
            label: 'Reseñas',
            onTap: () => Get.toNamed(Routes.REVIEWS),
          ),
          _navItem(
            icon: Icons.swap_horiz_rounded,
            label: 'Canjes',
            onTap: () => Get.toNamed(Routes.REDEMPTION_CODE_HISTORY),
          ),
          _navItem(
            icon: Icons.card_giftcard_outlined,
            label: 'Premios',
            onTap: () => Get.toNamed(Routes.PREMIOS),
          ),
          _navItem(
            icon: Icons.grid_view_rounded,
            label: 'Material',
            onTap: () => Get.toNamed(Routes.INVENTARIO),
          ),
          _navItem(
            icon: Icons.bar_chart_outlined,
            label: 'Estadísticas',
            onTap: () => Get.toNamed(Routes.ANALYTICS),
          ),
          const Spacer(),
          const Divider(height: 1),
          _navItem(
            icon: Icons.lock_outline,
            label: 'PIN',
            onTap: () => Get.toNamed(Routes.ADMIN_SETTINGS),
          ),
          _navItem(
            icon: Icons.shield_outlined,
            label: 'Seguridad',
            onTap: () => Get.toNamed(Routes.ADMIN_SETTINGS),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showValidateRedemptionCodeDialog(context),
                icon: const Icon(Icons.add, size: 16, color: Colors.white),
                label: const Text('Nuevo Canje',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E1B4B),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
          ListTile(
            dense: true,
            leading:
                const Icon(Icons.logout, size: 18, color: Gris.c500),
            title: const Text('Cerrar Sesión',
                style: TextStyle(fontSize: 13, color: Gris.c500)),
            onTap: () => _confirmLogout(context),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    bool selected = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? _purpleLight : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 18,
                color: selected ? _purple : Gris.c500),
            const SizedBox(width: 10),
            Text(label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected ? _purple : Gris.c700,
                )),
          ],
        ),
      ),
    );
  }

  // ─── MAIN AREA ───────────────────────────────────────────────────────────────

  Widget _mainArea(BuildContext context) {
    return Column(
      children: [
        _topBar(context),
        Expanded(
          child: Obx(() {
            if (_ctrl.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Si la carga fallo, se dice. Lo que hay debajo son ceros, y
                  // sin este aviso el tendero ve su tienda vacia y se cree que
                  // no ha vendido nada.
                  if (_ctrl.errorDeCarga.isNotEmpty) ...[
                    _AvisoDeCarga(controlador: _ctrl),
                    const SizedBox(height: 20),
                  ],
                  Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _statsRow(),
                        const SizedBox(height: 20),
                        _recentCanjesPanel(context),
                        const SizedBox(height: 16),
                        _monthlyGoalBanner(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 260,
                    child: Column(
                      children: [
                        _storeVirtualCard(),
                        const SizedBox(height: 16),
                        _activityPanel(),
                      ],
                    ),
                  ),
                ],
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  // ─── TOP BAR ─────────────────────────────────────────────────────────────────

  Widget _topBar(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        children: [
          const Text(
            'Resumen Operativo',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: SizedBox(
              height: 38,
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Buscar canje por ID o cliente...',
                  hintStyle:
                      TextStyle(fontSize: 13, color: Gris.c400),
                  prefixIcon: Icon(Icons.search,
                      size: 18, color: Gris.c400),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (v) {
                  if (v.trim().isNotEmpty) {
                    Get.toNamed(Routes.REDEMPTION_CODE_HISTORY);
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 20),
          Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_outlined,
                  size: 22, color: Color(0xFF374151)),
              Positioned(
                top: -2,
                right: -2,
                child: Obx(() => _ctrl.pendingCount > 0
                    ? Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle),
                      )
                    : const SizedBox.shrink()),
              ),
            ],
          ),
          const SizedBox(width: 20),
          GestureDetector(
            onTap: () => _showStoreDetailsSheet(context),
            child: const Icon(Icons.settings_outlined,
                size: 22, color: Color(0xFF374151)),
          ),
          const SizedBox(width: 20),
          const Icon(Icons.help_outline,
              size: 22, color: Color(0xFF374151)),
          const SizedBox(width: 20),
          Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: _purpleLight,
                    child: _ctrl.currentStore.logoUrl.startsWith('http')
                        ? ClipOval(
                            child: Image.network(
                              _ctrl.currentStore.logoUrl,
                              width: 32,
                              height: 32,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                  Icons.person,
                                  size: 16,
                                  color: _purple),
                            ),
                          )
                        : const Icon(Icons.person,
                            size: 16, color: _purple),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AuthService.isStoreAdmin
                            ? 'Admin LetDem'
                            : _ctrl.currentStore.name,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700),
                      ),
                      Text(
                        _ctrl.currentStore.name,
                        style: const TextStyle(
                            fontSize: 10, color: Gris.c500),
                      ),
                    ],
                  ),
                ],
              ),
        ],
      ),
    );
  }

  // ─── STATS ROW ────────────────────────────────────────────────────────────────

  Widget _statsRow() {
    return Row(
      children: [
        Expanded(
          child: Obx(() => _statCard(
                bgColor: const Color(0xFF6B7280),
                icon: Icons.access_time_outlined,
                label: 'Pendientes',
                value: '${_ctrl.pendingCount}',
                sublabel: 'Canjes sin validar',
              )),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Obx(() => _statCard(
                bgColor: const Color(0xFF14532D),
                icon: Icons.check_circle_outline,
                label: 'Completados',
                value: _fmtNum(_ctrl.completedTodayCount),
                sublabel: 'Órdenes finalizadas hoy',
              )),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Obx(() => _statCard(
                bgColor: const Color(0xFF7F1D1D),
                icon: Icons.timer_off_outlined,
                label: 'Expirados',
                value: '${_ctrl.expiredCount}',
                sublabel: 'Canjes no retirados',
              )),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Obx(() => _statCard(
                bgColor: const Color(0xFFFFF7ED),
                icon: Icons.view_list_outlined,
                label: 'Premios activos',
                value: '${_ctrl.activePrizesCount}',
                sublabel: 'Catálogo total activo',
                darkText: false,
              )),
        ),
      ],
    );
  }

  Widget _statCard({
    required Color bgColor,
    required IconData icon,
    required String label,
    required String value,
    required String sublabel,
    bool darkText = true,
  }) {
    final textColor = darkText ? Colors.white : const Color(0xFF92400E);
    final iconColor = darkText ? Colors.white70 : const Color(0xFFD97706);
    final badgeBg = darkText
        ? Colors.black.withValues(alpha: 0.2)
        : Colors.orange.withValues(alpha: 0.15);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 6),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: textColor)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(value,
              style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  height: 1)),
          const SizedBox(height: 4),
          Text(sublabel,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 11,
                  color: textColor.withValues(alpha: 0.7))),
        ],
      ),
    );
  }

  // ─── STORE VIRTUAL CARD ───────────────────────────────────────────────────────

  Widget _storeVirtualCard() {
    return Obx(() {
      final cardId = _ctrl.storeCardId;
      final pts = _ctrl.accumulatedPoints;
      final available = _ctrl.availablePoints;
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF7C3AED), Color(0xFF9F5FFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star_rounded,
                    color: Colors.white70, size: 16),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text('LETDEM TIENDA',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white70,
                          letterSpacing: 0.8)),
                ),
                const Icon(Icons.bar_chart_rounded,
                    color: Colors.white38, size: 24),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Flexible(
                  child: Text('Tarjeta actual de puntos: ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Colors.white60)),
                ),
                Text('${_fmtNumLong(available)} Pts',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ],
            ),
            const SizedBox(height: 6),
            Text('ID: $cardId',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.5)),
            const SizedBox(height: 16),
            const Text('FONDO ACUMULADO',
                style: TextStyle(
                    fontSize: 10,
                    color: Colors.white60,
                    letterSpacing: 0.5)),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text('${_fmtNumLong(pts)} Pts',
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.qr_code,
                      color: Colors.white, size: 22),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // ─── CANJES RECIENTES ─────────────────────────────────────────────────────────

  Widget _recentCanjesPanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Canjes recientes',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827))),
                  SizedBox(height: 2),
                  Text('Últimas transacciones realizadas hoy',
                      style: TextStyle(fontSize: 12, color: Gris.c500)),
                ],
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showValidateRedemptionCodeDialog(context),
                icon: const Icon(Icons.qr_code_scanner,
                    size: 16, color: Colors.white),
                label: const Text('Validar canje',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _purple,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _canjesTableHeader(),
          const Divider(height: 1),
          Obx(() {
            final recent = _ctrl.recentCanjes;
            if (recent.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text('No hay canjes recientes.',
                      style: TextStyle(color: Gris.c500)),
                ),
              );
            }
            return Column(
              children: recent.map((v) => _canjeRow(v)).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _canjesTableHeader() {
    const style = TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Gris.c500,
        letterSpacing: 0.3);
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text('Usuario', style: style)),
          Expanded(flex: 2, child: Text('Premio', style: style)),
          Expanded(child: Text('Fecha/Hora', style: style)),
          SizedBox(width: 80, child: Text('Valor', style: style)),
          SizedBox(width: 110, child: Text('Estado', style: style)),
        ],
      ),
    );
  }

  Widget _canjeRow(RedemptionCodeModel v) {
    final customerName = _ctrl.customerNameFor(v);
    final initials = customerName
        .split(' ')
        .map((s) => s.isNotEmpty ? s[0] : '')
        .take(2)
        .join()
        .toUpperCase();
    final productName = _ctrl.productNameFor(v);
    final timeStr = _fmtTime(v.issuedAt.toLocal());
    final dateStr = _fmtRelativeDate(v.issuedAt.toLocal());
    final pts = v.pointsUsed;
    final statusLabel = _statusLabel(v);
    final statusColor = _statusColor(v);
    final statusBg = _statusBg(v);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: _purpleLight,
                      child: Text(
                          initials.isEmpty ? '?' : initials,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _purple)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(customerName,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(productName,
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(timeStr,
                        style: const TextStyle(fontSize: 13)),
                    Text(dateStr,
                        style: const TextStyle(
                            fontSize: 11, color: Gris.c500)),
                  ],
                ),
              ),
              SizedBox(
                width: 80,
                child: Text('$pts\nPts',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _purple)),
              ),
              SizedBox(
                width: 110,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(statusLabel,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: statusColor),
                      textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  String _statusLabel(RedemptionCodeModel v) {
    if (v.isRedeemed) return 'COMPLETADO';
    if (v.isIncident) return 'INCIDENCIA';
    if (v.isExpired) return 'EXPIRADO';
    if (v.isInProgress) return 'EN PROCESO';
    return 'PENDIENTE';
  }

  Color _statusColor(RedemptionCodeModel v) {
    if (v.isRedeemed) return const Color(0xFF166534);
    if (v.isIncident) return const Color(0xFF991B1B);
    if (v.isExpired) return const Color(0xFF991B1B);
    if (v.isInProgress) return const Color(0xFF1D4ED8);
    return const Color(0xFF92400E);
  }

  Color _statusBg(RedemptionCodeModel v) {
    if (v.isRedeemed) return const Color(0xFFDCFCE7);
    if (v.isIncident) return const Color(0xFFFEE2E2);
    if (v.isExpired) return const Color(0xFFFEE2E2);
    if (v.isInProgress) return const Color(0xFFDBEAFE);
    return const Color(0xFFFEF3C7);
  }

  // ─── ACTIVITY PANEL ───────────────────────────────────────────────────────────

  Widget _activityPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Actividad de Tienda',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827))),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.bolt,
                    size: 14, color: Color(0xFFD97706)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() {
            final feed = _ctrl.activityFeed;
            if (feed.isEmpty) {
              return const Text('Sin actividad reciente.',
                  style: TextStyle(fontSize: 12, color: Gris.c500));
            }
            return Column(
              children: feed.map(_activityItem).toList(),
            );
          }),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => Get.toNamed(Routes.REDEMPTION_CODE_HISTORY),
            child: const Center(
              child: Text(
                'Ver todo el historial',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _purple,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityItem(Map<String, dynamic> item) {
    final color = _dotColor(item['color'] as String? ?? 'purple');
    final actionLabel = (item['action_label'] as String? ?? '').trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 3),
            decoration:
                BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['title'] as String? ?? '',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827))),
                const SizedBox(height: 2),
                Text(item['body'] as String? ?? '',
                    style: const TextStyle(
                        fontSize: 12, color: Gris.c500)),
                if (actionLabel.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => Get.toNamed(Routes.INVENTARIO),
                    child: Text(
                      actionLabel,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _purple),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(item['time'] as String? ?? '',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _purple)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _dotColor(String c) {
    switch (c) {
      case 'green':
        return Colors.green;
      case 'red':
        return const Color(0xFFDC2626);
      case 'orange':
        return Colors.orange;
      case 'grey':
        return Gris.c500;
      default:
        return _purple;
    }
  }

  // ─── DIALOGS ──────────────────────────────────────────────────────────────────

  void _showValidateRedemptionCodeDialog(BuildContext context) {
    final codeCtrl = TextEditingController();
    final pinCtrl = TextEditingController();
    final errorText = ValueNotifier<String?>(null);
    final pidePin = _ctrl.currentStore.requiresPin;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Validar canje'),
            const SizedBox(height: 6),
            Text(
              'Introduce el código que el cliente enseña en su app. El canje '
              'queda en proceso; los puntos se descuentan al entregar.',
              style: TextStyle(
                  fontSize: 13, height: 1.4, fontWeight: FontWeight.w400,
                  color: Gris.c600),
            ),
          ],
        ),
        // Ancho comodo: sin el, el dialogo se encogia al contenido y los
        // botones quedaban apretados contra el borde.
        content: SizedBox(
          width: 380,
          child: ValueListenableBuilder<String?>(
            valueListenable: errorText,
            builder: (ctx, error, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('CÓDIGO DE CANJE',
                    style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700,
                        letterSpacing: 0.8, color: Gris.c600)),
                const SizedBox(height: 6),
                TextField(
                  controller: codeCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600,
                      letterSpacing: 1),
                  // El ejemplo decia "VCH-123456", un prefijo que ya no se usa:
                  // los codigos son LETDEM-xxxxx.
                  decoration: const InputDecoration(hintText: 'LETDEM-12345'),
                  onSubmitted: (_) => _validarDesdeDialogo(
                      ctx, codeCtrl, pinCtrl, pidePin, errorText),
                ),
                if (pidePin) ...[
                  const SizedBox(height: 16),
                  Text('PIN DE LA TIENDA',
                      style: TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700,
                          letterSpacing: 0.8, color: Gris.c600)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: pinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600,
                        letterSpacing: 4),
                    decoration: const InputDecoration(hintText: '••••'),
                    onSubmitted: (_) => _validarDesdeDialogo(
                        ctx, codeCtrl, pinCtrl, pidePin, errorText),
                  ),
                  const SizedBox(height: 6),
                  Text('Tu tienda exige PIN para validar en el mostrador.',
                      style: TextStyle(
                          fontSize: 11, color: Gris.c600)),
                ],
                if (error != null) ...[
                  const SizedBox(height: 14),
                  Row(children: [
                    const Icon(Icons.error_outline,
                        size: 16, color: Color(0xFFDC2626)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(error,
                          style: const TextStyle(
                              fontSize: 13, color: Color(0xFFDC2626))),
                    ),
                  ]),
                ],
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar')),
          const SizedBox(width: 4),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _purple, foregroundColor: Colors.white),
            onPressed: () => _validarDesdeDialogo(
                ctx, codeCtrl, pinCtrl, pidePin, errorText),
            child: const Text('Validar'),
          ),
        ],
      ),
    );
  }

  Future<void> _validarDesdeDialogo(
    BuildContext ctx,
    TextEditingController codeCtrl,
    TextEditingController pinCtrl,
    bool pidePin,
    ValueNotifier<String?> errorText,
  ) async {
    final code = codeCtrl.text.trim();
    // Antes, con el campo vacio el boton no hacia absolutamente nada: ni
    // validaba ni decia por que.
    if (code.isEmpty) {
      errorText.value = 'Escribe el código que enseña el cliente.';
      return;
    }
    // Y validaba SIN PIN, asi que en una tienda con PIN siempre respondia
    // "PIN de tienda incorrecto" sin que hubiera donde escribirlo.
    if (pidePin && pinCtrl.text.trim().isEmpty) {
      errorText.value = 'Tu tienda exige PIN para validar.';
      return;
    }
    Navigator.of(ctx).pop();
    await _ctrl.validateRedemptionCodeCode(code, pin: pinCtrl.text.trim());
  }

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que quieres cerrar sesión?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _purple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await AuthService.signOut();
              Get.offAllNamed(Routes.LOGIN);
            },
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }

  void _showStoreDetailsSheet(BuildContext context) {
    final store = _ctrl.currentStore;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: store.logoUrl.startsWith('http')
                      ? Image.network(store.logoUrl,
                          width: 80, height: 80, fit: BoxFit.cover)
                      : Container(
                          width: 80,
                          height: 80,
                          color: _purpleLight,
                          child: const Icon(Icons.store,
                              size: 40, color: _purple),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                  child: Text(store.name,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700))),
              const SizedBox(height: 8),
              Center(
                  child: Text(store.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 13, color: Gris.c500))),
              const SizedBox(height: 24),
              _sheetRow('ID fiscal', store.fiscalId),
              _sheetRow('Email facturación', store.billingEmail),
              _sheetRow('Teléfono', store.billingPhone),
              _sheetRow('Dirección', store.address),
              _sheetRow('Email dueño', store.ownerEmail),
              _sheetRow('ID tarjeta', _ctrl.storeCardId),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _sheetRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
              width: 130,
              child: Text('$label:',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontSize: 13, color: Gris.c500))),
        ],
      ),
    );
  }

  // ─── HELPERS ──────────────────────────────────────────────────────────────────

  String _fmtNum(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  String _fmtNumLong(int n) {
    if (n >= 1000000) {
      return '${(n / 1000000).toStringAsFixed(1)}M';
    }
    if (n >= 1000) {
      final s = n.toString();
      final buf = StringBuffer();
      for (int i = 0; i < s.length; i++) {
        if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
        buf.write(s[i]);
      }
      return buf.toString();
    }
    return '$n';
  }

  String _fmtTime(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final suffix = d.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $suffix';
  }

  String _fmtRelativeDate(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final date = DateTime(d.year, d.month, d.day);
    if (date == today) return 'Hoy';
    if (date == yesterday) return 'Ayer';
    return '${d.day}/${d.month}/${d.year}';
  }

  // ─── MONTHLY GOAL BANNER ──────────────────────────────────────────────────

  Widget _monthlyGoalBanner() {
    return Obx(() {
      final current = _ctrl.monthlyGoalCurrentPts;
      final target = _ctrl.monthlyGoalTargetPts;
      final days = _ctrl.monthlyGoalDaysRemaining;
      final prize = _ctrl.monthlyGoalPrizeName;
      final percent = _ctrl.monthlyGoalPercent;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEEEEEE)),
        ),
        child: Row(
          children: [
            const Icon(Icons.emoji_events_outlined, color: _purple, size: 20),
            const SizedBox(width: 10),
            Flexible(
              flex: 2,
              child: Text(
                'Meta Mensual de Fidelización',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percent,
                  backgroundColor: const Color(0xFFE5E7EB),
                  valueColor: const AlwaysStoppedAnimation<Color>(_purple),
                  minHeight: 8,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              flex: 2,
              child: Text(
                '${(percent * 100).toStringAsFixed(0)}% · ${_fmtNumLong(current)}/${_fmtNumLong(target)} Pts',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Gris.c500),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              flex: 2,
              child: Text(
                '$days días',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            if (prize.isNotEmpty) ...[
              const SizedBox(width: 10),
              Flexible(
                flex: 2,
                child: Text(
                  prize,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, color: _purple, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

/// El aviso de que los datos de la tienda no se han podido cargar.
///
/// Va arriba del todo y en ambar, no en rojo: no es que la tienda este mal, es
/// que no hemos podido preguntar. Lo que hay debajo son ceros, y sin decirlo
/// el tendero se cree que no ha vendido nada.
class _AvisoDeCarga extends StatelessWidget {
  const _AvisoDeCarga({required this.controlador});

  final AdminController controlador;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final claro = tema.brightness == Brightness.light;
    final color = claro ? Estado.aviso : Estado.avisoOscuro;

    return Container(
      padding: EdgeInsets.all(Hueco.sm),
      decoration: BoxDecoration(
        color: claro ? Estado.avisoSuave : Estado.avisoSuaveOscuro,
        borderRadius: BorderRadius.circular(Curva.sm),
        border: Border.all(
            color: claro ? Estado.avisoBorde : color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, size: 18, color: color),
          SizedBox(width: Hueco.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'No se han podido cargar los datos de la tienda',
                  style: tema.textTheme.labelLarge
                      ?.copyWith(fontSize: 13, color: color),
                ),
                Obx(() => Text(
                      controlador.errorDeCarga.value,
                      style: tema.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    )),
              ],
            ),
          ),
          SizedBox(width: Hueco.sm),
          OutlinedButton.icon(
            onPressed: controlador.recargar,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}
