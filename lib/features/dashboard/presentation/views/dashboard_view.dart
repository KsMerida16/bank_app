import 'package:bank_app/core/accounts/domain/entities/account.dart';
import 'package:bank_app/core/accounts/domain/entities/bank_card.dart';
import 'package:bank_app/core/navigation/router.dart';
import 'package:bank_app/features/auth/presentation/state/sign_in_notifier.dart';
import 'package:bank_app/features/dashboard/domain/entities/movement.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_notifier.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_state.dart';
import 'package:bank_app/features/dashboard/presentation/state/sign_out_notifier.dart';
import 'package:bank_app/features/dashboard/presentation/widgets/cards_carousel.dart';
import 'package:bank_app/features/dashboard/presentation/widgets/color_utils.dart';
import 'package:bank_app/features/dashboard/presentation/widgets/quick_actions.dart';
import 'package:bank_app/features/dashboard/presentation/widgets/round_icon_button.dart';
import 'package:bank_app/features/dashboard/presentation/widgets/transaction_tile.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/colors_scope.dart';
import 'package:bank_app/widgets/bottom_nav.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeDashboardPage extends ConsumerStatefulWidget {
  const HomeDashboardPage({
    super.key,
    this.userName,
    this.userGender,
    this.userImage,
  });

  final String? userName;
  final String? userGender;
  final String? userImage;

  @override
  ConsumerState<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends ConsumerState<HomeDashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = _resolveDashboardUserId();
      if (userId == null || userId.isEmpty) return;
      ref.read(dashboardNotifierProvider.notifier).loadDashboard(userId);
    });
  }

  String? _resolveDashboardUserId() {
    // El identificador del cliente es el UID de Firebase Auth: es inmutable y
    // no expone datos personales (el correo puede cambiar y es PII).
    final uid = firebase_auth.FirebaseAuth.instance.currentUser?.uid.trim();
    if (uid != null && uid.isNotEmpty) return uid;

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardNotifierProvider);
    final c = AppColorsScope.of(context);
    final t = AppLocalizations.of(context)!;
    final bottom = MediaQuery.of(context).padding.bottom;

    final loadedData = dashboardState.maybeWhen(
      loaded:
          (
            user,
            accounts,
            cards,
            movements,
            hasMoreMovements,
            isLoadingMoreMovements,
            lastMovementTimestamp,
          ) => (
            user: user,
            accounts: accounts,
            cards: cards,
            movements: movements,
            hasMoreMovements: hasMoreMovements,
            isLoadingMoreMovements: isLoadingMoreMovements,
          ),
      orElse: () => null,
    );

    final currentUser = loadedData?.user.fullName.trim().isNotEmpty == true
        ? loadedData!.user.fullName
        : widget.userName?.trim().isNotEmpty == true
        ? widget.userName!
        : 'Usuario';

    final gender = loadedData?.user.gender ?? widget.userGender;
    final isMale = (gender ?? '').toLowerCase() == 'male';
    final userImage = loadedData?.user.image?.isNotEmpty == true
        ? loadedData!.user.image
        : widget.userImage?.isNotEmpty == true
        ? widget.userImage
        : null;

    final isLoading = dashboardState.maybeWhen(
      loading: () => true,
      orElse: () => false,
    );

    final errorMessage = dashboardState.maybeWhen(
      error: (message) => message,
      orElse: () => null,
    );

    final movements = loadedData?.movements ?? <Movement>[];
    final accounts = loadedData?.accounts ?? <Account>[];
    final cards = loadedData?.cards ?? <BankCard>[];
    final hasMoreMovements = loadedData?.hasMoreMovements ?? false;
    final isLoadingMoreMovements = loadedData?.isLoadingMoreMovements ?? false;

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.background,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 18,
              backgroundColor: c.divider,
              backgroundImage: userImage != null && userImage.isNotEmpty
                  ? NetworkImage(userImage)
                  : null,
              child: userImage == null || userImage.isEmpty
                  ? const Icon(Icons.person, size: 20)
                  : null,
            ),
            const SizedBox(width: 12),
            // Bienvenida
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMale
                        ? t.welcomeUserMale(currentUser)
                        : t.welcomeUserFemale(currentUser),
                    style: TextStyle(color: c.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    currentUser,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            RoundIconButton(
              icon: Icons.notifications_none_rounded,
              bg: blendColors(c.surface, Colors.white.withValues(alpha: 0.04)),
              fg: c.textPrimary,
              onTap: () {
                context.goNamed(Routes.notifications);
              },
            ),

            const SizedBox(width: 8),
            // Botón de cierre de sesión
            RoundIconButton(
              icon: Icons.logout,
              bg: blendColors(c.surface, Colors.white.withValues(alpha: 0.04)),
              fg: c.textPrimary,
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: Text(t.logout),
                      content: Text(t.sure),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                          child: Text(t.cancel),
                        ),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                          child: Text(t.exit),
                        ),
                      ],
                    );
                  },
                );

                if (confirm != true) return;
                if (!mounted) return;

                final success = await ref
                    .read(signOutRiverpodProvider.notifier)
                    .signOut();

                if (!mounted) return;

                if (success) {
                  ref.read(signInRiverpodProvider.notifier).signOut();
                  // ignore: use_build_context_synchronously
                  final currentContext = context;
                  // ignore: use_build_context_synchronously
                  ScaffoldMessenger.of(
                    // ignore: use_build_context_synchronously
                    currentContext,
                  ).showSnackBar(SnackBar(content: Text(t.closed)));
                  // ignore: use_build_context_synchronously
                  currentContext.go(Routes.startLocation);
                } else if (mounted) {
                  // ignore: use_build_context_synchronously
                  final currentContext = context;
                  // ignore: use_build_context_synchronously
                  ScaffoldMessenger.of(currentContext).showSnackBar(
                    SnackBar(
                      content: Text(t.logout),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: isLoading
            ? Center(child: CircularProgressIndicator(color: c.primary))
            : errorMessage != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          final userId = _resolveDashboardUserId();
                          if (userId == null || userId.isEmpty) return;
                          ref
                              .read(dashboardNotifierProvider.notifier)
                              .loadDashboard(userId);
                        },
                        child: Text(t.tryAgain),
                      ),
                    ],
                  ),
                ),
              )
            : NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (!hasMoreMovements || isLoadingMoreMovements) {
                    return false;
                  }

                  final shouldLoadMore =
                      notification.metrics.pixels >=
                      notification.metrics.maxScrollExtent - 180;

                  if (shouldLoadMore) {
                    ref
                        .read(dashboardNotifierProvider.notifier)
                        .loadMoreMovements();
                  }

                  return false;
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tarjeta principal
                      CardsCarousel(
                        c: c,
                        userName: currentUser,
                        accounts: accounts,
                        cards: cards,
                        onProductChanged: (productId) => ref
                            .read(dashboardNotifierProvider.notifier)
                            .selectProduct(productId),
                      ),
                      const SizedBox(height: 20),

                      // Acciones rápidas
                      QuickActionsRow(
                        c: c,
                        holderName: currentUser,
                        accounts: accounts,
                      ),
                      const SizedBox(height: 24),

                      // Encabezado de sección
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t.transactions,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: Text(
                              t.seeAll,
                              style: TextStyle(
                                color: c.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (movements.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            t.noResults,
                            style: TextStyle(color: c.textSecondary),
                          ),
                        )
                      else
                        ...movements.map((movement) {
                          final isNegative =
                              movement.sign.trim().startsWith('-') ||
                              movement.amount < 0;
                          final amountValue = movement.amount
                              .abs()
                              .toStringAsFixed(2);
                          final amountText = isNegative
                              ? '- \$ $amountValue'
                              : '\$ $amountValue';

                          return Column(
                            children: [
                              TransactionTile(
                                c: c,
                                leading: CircleBrand(
                                  c: c,
                                  child: Icon(
                                    _iconForCategory(movement.category),
                                    size: 18,
                                  ),
                                ),
                                title: movement.description,
                                subtitle: movement.category,
                                amountText: amountText,
                                amountColor: isNegative
                                    ? c.textPrimary
                                    : c.primary,
                              ),
                              DividerLine(c: c),
                            ],
                          );
                        }),

                      if (isLoadingMoreMovements)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: c.primary,
                              ),
                            ),
                          ),
                        ),

                      SizedBox(
                        height: kBottomNavigationBarHeight + 16 + bottom,
                      ),
                    ],
                  ),
                ),
              ),
      ),

      bottomNavigationBar: const BottomNav(currentIndex: 0),
    );
  }

  IconData _iconForCategory(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('music')) return Icons.music_note_rounded;
    if (normalized.contains('entertainment')) return CupertinoIcons.ant_circle;
    if (normalized.contains('grocery')) return Icons.shopping_bag_outlined;
    if (normalized.contains('transfer') || normalized.contains('transaction')) {
      return Icons.sync_alt_rounded;
    }
    return Icons.receipt_long_outlined;
  }
}

// =============== Sección: widgets internos de la pantalla ===============
