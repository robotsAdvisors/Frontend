import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:letdem/app/components/custom_snackbar.dart';

import '../../../data/models/store_model.dart';
import '../../../data/models/store_user_model.dart';
import '../../../routes/app_pages.dart';
import '../controllers/general_admin_controller.dart';
import 'backoffice_sidebar.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../components/panel_ui.dart';

class ComerciosView extends GetView<GeneralAdminController> {
  const ComerciosView({super.key});

  static const Color _purple = Violeta.c600;
  static const Color _purpleLight = Violeta.c100;

  /// Los metodos de esta pantalla no reciben `context`, asi que el tema se
  /// coge por aqui. Es lo que permite que los colores y la letra salgan del
  /// sistema sin tener que reescribir la pantalla entera.
  ThemeData get _t => Get.theme;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(children: [
        const BackofficeSidebar(current: 'tiendas'),
        _storeList(),
        VerticalDivider(width: 1, thickness: 1, color: _t.dividerColor),
        Expanded(child: _storeDetail()),
      ]),
    );
  }

  // ─── SIDEBAR ─────────────────────────────────────────────────────────────────

  void _openCreateStore() {
    Get.bottomSheet(
      _CreateStoreForm(controller: controller),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  // ─── STORE LIST ──────────────────────────────────────────────────────────────

  Widget _storeList() {
    return Container(
      width: 320,
      color: _t.cardColor,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 12),
          child: Row(children: [
            Expanded(child: Text('Tiendas', style: _t.textTheme.headlineSmall)),
            Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: _purpleLight,
                  borderRadius: BorderRadius.circular(20)),
              child: Text('${controller.stores.length}',
                  style: _t.textTheme.labelMedium?.copyWith(
                      fontSize: 11, fontWeight: FontWeight.w700, color: _purple)),
            )),
            const SizedBox(width: 8),
            InkWell(
              onTap: _openCreateStore,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                    color: _purple, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.add, size: 16, color: Colors.white),
              ),
            ),
          ]),
        ),
        // Search
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(height: 36,
            child: TextField(
              onChanged: (v) => controller.searchStores(v.trim()),
              style: _t.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Buscar tienda...',
                prefixIcon: Icon(Icons.search, size: 17, color: _t.hintColor),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
        ),
        Divider(height: 1, color: _t.dividerColor),
        // List
        Expanded(
          child: Obx(() {
            final q = controller.storeQuery.value;
            final list = q.isEmpty
                ? controller.stores.toList()
                : controller.stores.where((s) =>
                    s.name.toLowerCase().contains(q) ||
                    s.ownerEmail.toLowerCase().contains(q) ||
                    s.email.toLowerCase().contains(q)).toList();
            if (list.isEmpty) {
              return const VacioPanel(
                mensaje: 'Sin tiendas',
                detalle: 'Cuando se registre una tienda aparecerá aquí.',
                icono: Icons.store_outlined,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: list.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: _t.dividerColor),
              itemBuilder: (_, i) => _storeCard(list[i]),
            );
          }),
        ),
      ]),
    );
  }

  Widget _storeCard(StoreModel store) {
    return Obx(() {
      final selected = controller.selectedStore.value?.id == store.id;
      return GestureDetector(
        onTap: () => controller.loadStoreDetail(store.id, knownStore: store),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: selected ? _purpleLight.withValues(alpha: 0.4) : Colors.transparent,
          child: Row(children: [
            // Avatar
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                  color: _purpleLight, borderRadius: BorderRadius.circular(10),
                  border: selected ? Border.all(color: _purple, width: 1.5) : null),
              child: store.logoUrl.isNotEmpty
                  ? ClipRRect(borderRadius: BorderRadius.circular(10),
                      child: Image.network(store.logoUrl, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _storeInitial(store.name)))
                  : _storeInitial(store.name),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(store.name,
                  style: _t.textTheme.labelLarge?.copyWith(
                    fontSize: 13,
                    color: selected ? _purple : _t.textTheme.titleLarge?.color,
                  ),
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(store.ownerEmail.isNotEmpty ? store.ownerEmail : store.email,
                  style: _t.textTheme.bodySmall?.copyWith(fontSize: 11),
                  overflow: TextOverflow.ellipsis),
            ])),
            const SizedBox(width: 8),
            _kycBadge(store.kycStatus),
          ]),
        ),
      );
    });
  }

  Widget _storeInitial(String name) {
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: _t.textTheme.headlineSmall?.copyWith(color: _purple),
      ),
    );
  }

  Widget _kycBadge(String status) {
    final (texto, tono) = switch (status.toLowerCase()) {
      'approved' => ('Activo', TonoEstado.exito),
      'pending' => ('Pendiente', TonoEstado.aviso),
      'rejected' => ('Rechazado', TonoEstado.error),
      'suspended' => ('Suspendido', TonoEstado.error),
      _ => ('Sin KYC', TonoEstado.neutro),
    };
    return EtiquetaEstado(texto: texto, tono: tono);
  }

  // ─── STORE DETAIL ─────────────────────────────────────────────────────────────

  Widget _storeDetail() {
    return Obx(() {
      if (controller.isLoadingStore.value) {
        return const Center(child: CircularProgressIndicator());
      }
      final store = controller.selectedStore.value;
      if (store == null) {
        return const Center(
          child: VacioPanel(
            mensaje: 'Ninguna tienda seleccionada',
            detalle: 'Elige una de la lista para ver sus datos y sus usuarios.',
            icono: Icons.store_outlined,
          ),
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _detailHeader(store),
          const SizedBox(height: 20),
          _infoRow(store),
          const SizedBox(height: 20),
          _usersTable(store),
        ]),
      );
    });
  }

  Widget _detailHeader(StoreModel store) {
    return Row(children: [
      Container(
        width: 56, height: 56,
        decoration: BoxDecoration(color: _purpleLight,
            borderRadius: BorderRadius.circular(Curva.md),
            border: Border.all(color: _t.dividerColor)),
        child: store.logoUrl.isNotEmpty
            ? ClipRRect(borderRadius: BorderRadius.circular(14),
                child: Image.network(store.logoUrl, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _storeInitial(store.name)))
            : _storeInitial(store.name),
      ),
      const SizedBox(width: 16),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(store.name, style: _t.textTheme.displaySmall),
        const SizedBox(height: 2),
        Text(
            store.address.isNotEmpty
                ? store.address
                : 'Sin dirección registrada',
            style: _t.textTheme.bodySmall),
      ])),
      _kycBadge(store.kycStatus),
      const SizedBox(width: 12),
      OutlinedButton.icon(
        onPressed: () => Get.toNamed(Routes.STORE_CONFIG,
            arguments: {'storeId': store.id}),
        icon: const Icon(Icons.settings_outlined),
        label: const Text('Configurar'),
      ),
    ]);
  }

  Widget _infoRow(StoreModel store) {
    return Row(children: [
      Expanded(child: _infoCard(Icons.person_outline, 'Propietario',
          store.ownerName.isNotEmpty ? store.ownerName : '—')),
      const SizedBox(width: 12),
      Expanded(child: _infoCard(Icons.email_outlined, 'Email',
          store.email.isNotEmpty ? store.email : store.ownerEmail)),
      const SizedBox(width: 12),
      Expanded(child: _infoCard(Icons.group_outlined, 'Usuarios',
          '${controller.selectedStoreUsers.length}')),
    ]);
  }

  Widget _infoCard(IconData icon, String label, String value) {
    return TarjetaPanel(
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: _purpleLight,
              borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 16, color: _purple),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(), style: _t.textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(value,
              style: _t.textTheme.labelLarge?.copyWith(fontSize: 13),
              overflow: TextOverflow.ellipsis),
        ])),
      ]),
    );
  }

  // ─── USERS TABLE ─────────────────────────────────────────────────────────────

  Widget _usersTable(StoreModel store) {
    return Container(
      decoration: BoxDecoration(
        color: _t.cardColor,
        borderRadius: BorderRadius.circular(Curva.md),
        border: Border.all(color: _t.dividerColor),
        boxShadow: Sombra.sm,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
          child: Row(children: [
            Text('Usuarios del comercio', style: _t.textTheme.titleLarge),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () => _showInviteDialog(store.id),
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Invitar'),
            ),
          ]),
        ),
        Divider(height: 1, color: _t.dividerColor),
        // Table header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          color: _t.colorScheme.surfaceContainerLow,
          child: const Row(children: [
            Expanded(flex: 3, child: _HeaderCell('USUARIO')),
            Expanded(flex: 2, child: _HeaderCell('EMAIL')),
            SizedBox(width: 100,  child: _HeaderCell('ROL')),
            SizedBox(width: 90,   child: _HeaderCell('ESTADO')),
            SizedBox(width: 130,  child: _HeaderCell('ÚLTIMO ACCESO')),
          ]),
        ),
        Divider(height: 1, color: _t.dividerColor),
        // Rows
        Obx(() {
          final users = controller.selectedStoreUsers;
          if (users.isEmpty) {
            return const VacioPanel(
              mensaje: 'Sin usuarios',
              detalle: 'Invita a alguien para que pueda gestionar esta tienda.',
              icono: Icons.group_outlined,
            );
          }
          return Column(children: users.map((u) => _userRow(u, store.id)).toList());
        }),
      ]),
    );
  }

  Widget _userRow(StoreUserModel user, String storeId) {
    const months = ['','Ene','Feb','Mar','Abr','May','Jun','Jul','Ago','Sep','Oct','Nov','Dic'];
    String lastActive = '—';
    if (user.lastActiveAt != null) {
      final d = user.lastActiveAt!.toLocal();
      lastActive = '${d.day} ${months[d.month]} ${d.year}';
    }

    // El papel no es un estado: no hay un rol "bueno" y otro "malo", asi que
    // va en neutro. Antes el ADMIN salia verde y el VIEWER ambar, que en una
    // tabla donde el verde y el ambar significan aprobado y pendiente se leia
    // como si el rol dijera algo del estado de la cuenta.
    final tonoDelPapel = user.role.toUpperCase() == 'OWNER'
        ? TonoEstado.info
        : TonoEstado.neutro;

    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          // Name + avatar
          Expanded(flex: 3, child: Row(children: [
            CircleAvatar(
                radius: 16,
                backgroundColor: _purpleLight,
                child: Text(
                  user.displayName.isNotEmpty
                      ? user.displayName[0].toUpperCase()
                      : '?',
                  style: _t.textTheme.labelMedium
                      ?.copyWith(fontSize: 12, color: _purple))),
            const SizedBox(width: 10),
            Expanded(child: Text(user.displayName,
                style: _t.textTheme.labelLarge?.copyWith(fontSize: 13),
                overflow: TextOverflow.ellipsis)),
          ])),
          // Email
          Expanded(flex: 2, child: Text(user.email,
              style: _t.textTheme.bodySmall,
              overflow: TextOverflow.ellipsis)),
          // Role
          SizedBox(
            width: 100,
            child: Align(
              alignment: Alignment.centerLeft,
              child: EtiquetaEstado(
                  texto: user.roleLabel, tono: tonoDelPapel),
            ),
          ),
          // Status
          SizedBox(
            width: 90,
            child: Align(
              alignment: Alignment.centerLeft,
              child: EtiquetaEstado(
                texto: user.isActive ? 'Activo' : 'Inactivo',
                tono:
                    user.isActive ? TonoEstado.exito : TonoEstado.neutro,
              ),
            ),
          ),
          // Last active. Con cifras de ancho fijo: es una columna de fechas y
          // asi los dias caen unos sobre otros en vez de bailar.
          SizedBox(
              width: 130,
              child: Text(lastActive,
                  style: _t.textTheme.bodySmall
                      ?.copyWith(fontFeatures: Letra.numerosDeTabla))),
        ]),
      ),
      Divider(height: 1, color: _t.dividerColor),
    ]);
  }

  // ─── INVITE DIALOG ───────────────────────────────────────────────────────────

  void _showInviteDialog(String storeId) {
    final emailCtrl = TextEditingController();
    String role = StoreUserModel.roleAdmin;
    showDialog<void>(
      context: Get.context!,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Invitar usuario'),
          content: SizedBox(width: 380, child: Column(
            mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: role,
              decoration: const InputDecoration(labelText: 'Rol'),
              items: const [
                DropdownMenuItem(value: StoreUserModel.roleOwner,  child: Text('Owner')),
                DropdownMenuItem(value: StoreUserModel.roleAdmin,  child: Text('Admin')),
                DropdownMenuItem(value: StoreUserModel.roleViewer, child: Text('Viewer')),
                DropdownMenuItem(value: StoreUserModel.roleMember, child: Text('Member')),
              ],
              onChanged: (v) => setState(() => role = v ?? role),
            ),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final email = emailCtrl.text.trim();
                if (email.isEmpty) return;
                Navigator.of(ctx).pop();
                await controller.inviteUserToSelectedStore(storeId, email, role);
              },
              child: const Text('Invitar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  const _HeaderCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.labelSmall);
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Formulario de alta de tienda
// ══════════════════════════════════════════════════════════════════════════════

class _CreateStoreForm extends StatefulWidget {
  const _CreateStoreForm({required this.controller});
  final GeneralAdminController controller;

  @override
  State<_CreateStoreForm> createState() => _CreateStoreFormState();
}

class _CreateStoreFormState extends State<_CreateStoreForm> {
  static const Color _purple = Violeta.c600;
  static const Color _ink = Gris.c900;
  static const Color _muted = Gris.c500;

  final _name = TextEditingController();
  final _description = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _website = TextEditingController();
  final _cif = TextEditingController();
  final _ownerEmail = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _description, _address, _phone, _email, _website, _cif, _ownerEmail]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      CustomSnackBar.showCustomSnackBar(
      title: 'Falta el nombre',
      message: 'El nombre de la tienda es obligatorio',
    );
      return;
    }
    String? v(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final payload = <String, dynamic>{
      'name': name,
      if (v(_description) != null) 'description': v(_description),
      if (v(_address) != null) 'address': v(_address),
      if (v(_phone) != null) 'phone': v(_phone),
      if (v(_email) != null) 'email': v(_email),
      if (v(_website) != null) 'website': v(_website),
      if (v(_cif) != null) 'cif': v(_cif),
      if (v(_ownerEmail) != null) 'owner_email': v(_ownerEmail),
    };
    final ok = await widget.controller.createStore(payload);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(width: 44, height: 5,
              decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(3))),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Row(children: [
              const Text('Nueva tienda',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _ink)),
              const Spacer(),
              IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: _muted)),
            ]),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _field('Nombre comercial *', _name, hint: 'Ej. Healthy Foods'),
                _field('Descripción', _description, hint: 'Breve descripción', lines: 2),
                _field('Dirección física', _address, hint: 'Calle, número, ciudad'),
                Row(children: [
                  Expanded(child: _field('Teléfono', _phone, keyboard: TextInputType.phone)),
                  const SizedBox(width: 12),
                  Expanded(child: _field('CIF / NIF', _cif)),
                ]),
                _field('Email', _email, keyboard: TextInputType.emailAddress),
                _field('Sitio web', _website, keyboard: TextInputType.url, hint: 'https://...'),
                _field('Email del dueño', _ownerEmail,
                    keyboard: TextInputType.emailAddress, hint: 'propietario@...'),
                const SizedBox(height: 20),
              ]),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, MediaQuery.of(context).viewInsets.bottom + 16),
            child: SizedBox(
              height: 52,
              width: double.infinity,
              child: Obx(() => FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: _purple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: widget.controller.isCreatingStore.value ? null : _submit,
                    child: widget.controller.isCreatingStore.value
                        ? const SizedBox(height: 22, width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Crear tienda',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController c,
      {String? hint, TextInputType? keyboard, int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(label,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontSize: 13)),
        ),
        TextField(
          controller: c,
          keyboardType: keyboard,
          maxLines: lines,
          decoration: InputDecoration(hintText: hint),
        ),
      ]),
    );
  }
}
