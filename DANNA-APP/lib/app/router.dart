// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:danna_app/core/theme/app_spacing.dart';
import 'package:danna_app/core/widgets/app_buttons.dart';
import 'package:danna_app/features/auth/presentation/auth_controller.dart';
import 'package:danna_app/features/auth/presentation/auth_page.dart';
import 'package:danna_app/features/auth/presentation/locale_controller.dart';
import 'package:danna_app/features/auth/presentation/onboarding_page.dart';
import 'package:danna_app/features/auth/presentation/password_page.dart';
import 'package:danna_app/features/bookings/presentation/booking_detail_page.dart';
import 'package:danna_app/features/bookings/presentation/booking_form_page.dart';
import 'package:danna_app/features/bookings/presentation/bookings_page.dart';
import 'package:danna_app/features/bookings/presentation/documents_page.dart';
import 'package:danna_app/features/community/data/demo_community.dart';
import 'package:danna_app/features/community/presentation/community_composer_page.dart';
import 'package:danna_app/features/community/presentation/community_page.dart';
import 'package:danna_app/features/community/presentation/community_post_page.dart';
import 'package:danna_app/features/doctors/presentation/doctor_detail_page.dart';
import 'package:danna_app/features/doctors/presentation/doctors_page.dart';
import 'package:danna_app/features/hospitals/presentation/hospital_detail_page.dart';
import 'package:danna_app/features/hospitals/presentation/hospitals_page.dart';
import 'package:danna_app/features/hospitals/presentation/home_page.dart';
import 'package:danna_app/features/hospitals/presentation/nearby_page.dart';
import 'package:danna_app/features/hospitals/presentation/saved_page.dart';
import 'package:danna_app/features/hospitals/presentation/search_page.dart';
import 'package:danna_app/features/messages/presentation/messages_page.dart';
import 'package:danna_app/features/messages/presentation/thread_page.dart';
import 'package:danna_app/features/newborns/presentation/newborn_form_page.dart';
import 'package:danna_app/features/newborns/presentation/newborns_page.dart';
import 'package:danna_app/features/notifications/presentation/notifications_page.dart';
import 'package:danna_app/features/profile/presentation/legal_page.dart';
import 'package:danna_app/features/profile/presentation/patient_profile_page.dart';
import 'package:danna_app/features/profile/presentation/profile_page.dart';
import 'package:danna_app/features/profile/presentation/settings_page.dart';
import 'package:danna_app/features/store/presentation/cart_page.dart';
import 'package:danna_app/features/store/presentation/checkout_page.dart';
import 'package:danna_app/features/store/presentation/orders_page.dart';
import 'package:danna_app/features/store/presentation/product_detail_page.dart';
import 'package:danna_app/features/store/presentation/store_page.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'shell.dart';
import '../features/showcase/presentation/showcase_pages.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen<AuthState>(authProvider, (_, _) => refresh.bump());
  ref.listen<bool>(onboardingCompleteProvider, (_, _) => refresh.bump());
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      if (auth.initializing) return null;

      final onboarded = ref.read(onboardingCompleteProvider);
      final location = state.matchedLocation;
      if (!onboarded) {
        return location == '/onboarding' ? null : '/onboarding';
      }
      if (location == '/onboarding') return '/';

      // Browsing is public. Ask visitors to create an account only when they
      // enter a booking flow.
      final protected = const <String>[
        '/bookings',
        '/booking',
      ].any((prefix) => location == prefix || location.startsWith('$prefix/'));

      if (!auth.authenticated && protected) {
        return '/auth?from=${Uri.encodeComponent(state.uri.toString())}';
      }
      if (auth.authenticated && location == '/auth') return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
      GoRoute(path: '/auth', builder: (_, _) => const AuthPage()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, _) => const ResetPasswordPage(),
      ),
      GoRoute(
        path: '/legal/:kind',
        builder: (_, state) =>
            LegalPage(kind: state.pathParameters['kind'] ?? 'privacy'),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/hospital/:id',
        builder: (_, state) => HospitalDetailPage(
          hospitalId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(path: '/bookings', builder: (_, _) => const BookingsPage()),
      GoRoute(path: '/booking/new', builder: (_, _) => const BookingFormPage()),
      GoRoute(
        path: '/booking/:id',
        builder: (_, state) => BookingDetailPage(
          bookingId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/booking/:id/documents',
        builder: (_, state) => DocumentsPage(
          bookingId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(path: '/messages', builder: (_, _) => const MessagesPage()),
      GoRoute(
        path: '/messages/:id',
        builder: (_, state) => ThreadPage(
          threadId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/patient-profile',
        builder: (_, _) => const PatientProfilePage(),
      ),
      GoRoute(path: '/newborns', builder: (_, _) => const NewbornsPage()),
      GoRoute(
        path: '/newborn/new',
        builder: (_, _) => const NewbornFormPage(newbornId: 0),
      ),
      GoRoute(
        path: '/newborn/:id',
        builder: (_, state) => NewbornFormPage(
          newbornId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
      GoRoute(
        path: '/settings/password',
        builder: (_, _) => const ChangePasswordPage(),
      ),
      GoRoute(
        path: '/nearby',
        builder: (_, state) =>
            NearbyPage(selectMode: state.uri.queryParameters['select'] == '1'),
      ),
      GoRoute(path: '/hospitals', builder: (_, _) => const HospitalsPage()),
      GoRoute(path: '/saved', builder: (_, _) => const SavedPage()),
      GoRoute(path: '/doctors', builder: (_, _) => const DoctorsPage()),
      GoRoute(
        path: '/doctors/:id',
        builder: (_, state) => DoctorDetailPage(
          doctorId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(path: '/store', builder: (_, _) => const StorePage()),
      GoRoute(
        path: '/store/product/:id',
        builder: (_, state) => ProductDetailPage(
          productId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(path: '/store/cart', builder: (_, _) => const CartPage()),
      GoRoute(path: '/store/checkout', builder: (_, _) => const CheckoutPage()),
      GoRoute(path: '/store/orders', builder: (_, _) => const OrdersPage()),
      GoRoute(
        path: '/community/new',
        builder: (_, state) => CommunityComposerPage(
          initialTopic: CommunityTopic.values
              .asNameMap()[state.uri.queryParameters['topic']],
        ),
      ),
      GoRoute(
        path: '/community/post/:id',
        builder: (_, state) => CommunityPostPage(
          postId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/health-library',
        builder: (_, _) => const HealthLibraryPage(),
      ),
      GoRoute(path: '/search', redirect: (_, _) => '/explore'),
      GoRoute(path: '/map', redirect: (_, _) => '/nearby'),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomePage())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/community',
                builder: (_, _) => const CommunityPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/explore', builder: (_, _) => const SearchPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (_, state) => _RouteErrorPage(location: state.uri.toString()),
  );
});

class _RouterRefresh extends ChangeNotifier {
  void bump() => notifyListeners();
}

class _RouteErrorPage extends StatelessWidget {
  const _RouteErrorPage({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.errorNotFound)),
      body: Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                l10n.errorNotFound,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(location, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: l10n.navHome,
                onPressed: () => context.go('/'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
