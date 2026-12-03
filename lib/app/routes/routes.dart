import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kudu/models/get_product_model.dart';
import 'package:kudu/models/get_store_model.dart';
import 'package:kudu/screens/about_us/screen.dart';
import 'package:kudu/screens/dashboard_layout/screens/cart/screen.dart';
import 'package:kudu/screens/edit_profile/screen.dart';
import 'package:kudu/screens/edit_profile/widgets/new_phone_number.dart';
import 'package:kudu/screens/edit_profile/widgets/update_otp_screen.dart';
import 'package:kudu/screens/security_and_privacy/screen.dart';
import 'package:kudu/screens/settings/screen.dart';
import 'package:kudu/screens/welcome/screen.dart';

import '../../models/chat/conversation_list.dart';
import '../../models/enums_and_extensions.dart';
import '../../models/home/products_list_model.dart';
import '../../models/search_filter.dart';
import '../../screens/add_product/screen.dart';
import '../../screens/bid_details/screen.dart';
import '../../screens/auction_landing/screen.dart';
import '../../screens/auction_search.dart/screen.dart';
import '../../screens/authentication/screens/forgot_password/screen.dart';
import '../../screens/authentication/screens/otp_screen/screen.dart';
import '../../screens/authentication/screens/reask_verification_code/screen.dart';
import '../../screens/authentication/screens/reset_password_screen/screen.dart';
import '../../screens/authentication/screens/sign_in_screen/screen.dart';
import '../../screens/authentication/screens/sign_up_options_screen/screen.dart';
import '../../screens/authentication/screens/sign_up_screen/screen.dart';
import '../../screens/bookmarked_products/screen.dart';
import '../../screens/categories/screen.dart';
import '../../screens/change_password/screen.dart';
import '../../screens/chat/screen.dart';
import '../../screens/checkout/screen.dart';
import '../../screens/dashboard_layout/dashboard_layout.dart';
import '../../screens/do_kyc/screen.dart';
import '../../screens/faq/screen.dart';
import '../../screens/manage_store_products/screen.dart';
import '../../screens/dashboard_layout/screens/messages/screen.dart';
import '../../screens/dashboard_layout/screens/home/screen.dart';
import '../../screens/dashboard_layout/screens/profile/screen.dart';
import '../../screens/monitor_bids/screen.dart';
import '../../screens/store_details/screen.dart';
import '../../screens/edit_kyc/screen.dart';
import '../../screens/dashboard_layout/screens/my_store/screen.dart';
import '../../screens/notifications/screen.dart';
import '../../screens/onboarding/screen.dart';
import '../../screens/privacy_policy/screen.dart';
import '../../screens/product_details/screen.dart';
import '../../screens/product_search/screen.dart';
import '../../screens/subscription/screen.dart';
import '../../screens/terms_and_conditions/screen.dart';

part 'dashboard_layout_routes.dart';
part "routes.g.dart";

/*
 After adding or removing any screen route, 
 run `dart run build_runner build` to rebuild routes.g.dart

 For more info, see https://pub.dev/go_router_builder
*/

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: "root");

final routerConfig = GoRouter(
    routes: $appRoutes,
    initialLocation: _determineInitialRoute(),
    navigatorKey: _rootNavigatorKey);

_determineInitialRoute() {
  // if (isLoggedIn) {
  //   return "/home";
  // }
  return "/welcome";
}

/// Every pushed screen uses the same page: a [MaterialPage], whose motion
/// comes from the theme's PageTransitionsTheme (Kudu parallax on Android,
/// native swipe-back on iOS). Never hand-roll transitions per route.
Page<void> _kuduPage(GoRouterState state, Widget child) =>
    MaterialPage<void>(key: state.pageKey, child: child);

@TypedGoRoute<WelcomeScreenRoute>(path: '/welcome')
class WelcomeScreenRoute extends GoRouteData {
  const WelcomeScreenRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const WelcomeScreen();
}

@TypedGoRoute<WelcomeScreen2Route>(path: '/welcome-2')
class WelcomeScreen2Route extends GoRouteData {
  const WelcomeScreen2Route();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        child: const WelcomeScreen2(),
        transitionDuration: const Duration(milliseconds: 420),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      );
}

@TypedGoRoute<OnboardingScreenRoute>(path: '/onboarding')
class OnboardingScreenRoute extends GoRouteData {
  const OnboardingScreenRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      _kuduPage(state, const OnboardingScreen());
}

@TypedGoRoute<SignUpOptionsScreenRoute>(path: '/sign-up-options')
class SignUpOptionsScreenRoute extends GoRouteData {
  const SignUpOptionsScreenRoute(this.$extra);

  final UserType $extra;

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, SignUpOptionsScreen($extra));
}

@TypedGoRoute<SignUpScreenRoute>(path: '/sign-up')
class SignUpScreenRoute extends GoRouteData {
  const SignUpScreenRoute(this.$extra);

  final UserType $extra;

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, SignUpScreen($extra));
}

@TypedGoRoute<SignInScreenRoute>(path: '/sign-in')
class SignInScreenRoute extends GoRouteData {
  const SignInScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const SignInScreen());
}

@TypedGoRoute<ResetPasswordScreenRoute>(path: '/reset-password')
class ResetPasswordScreenRoute extends GoRouteData {
  /// [otp] entered on the verify otp screen
  final String otp;
  const ResetPasswordScreenRoute({required this.otp});

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, ResetPasswordScreen(otp: otp));
}

@TypedGoRoute<ForgotPasswordScreenRoute>(path: '/forgot-password')
class ForgotPasswordScreenRoute extends GoRouteData {
  const ForgotPasswordScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const ForgotPasswordScreen());
}

@TypedGoRoute<ReAskVerificationCodeScreenRoute>(path: '/reask-verification')
class ReAskVerificationCodeScreenRoute extends GoRouteData {
  const ReAskVerificationCodeScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const ReAskVerificationCodeScreen());
}

@TypedGoRoute<VerifyOTPScreenRoute>(path: '/verify-otp')
class VerifyOTPScreenRoute extends GoRouteData {
  final bool useForgotPasswordFlow;
  const VerifyOTPScreenRoute({this.useForgotPasswordFlow = true});

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, VerifyOTPScreen(useForgotPasswordFlow: useForgotPasswordFlow));
}

@TypedGoRoute<UpdateOTPScreenRoute>(path: '/update-otp')
class UpdateOTPScreenRoute extends GoRouteData {
  final bool isPhoneNumber;
  final String data;
  const UpdateOTPScreenRoute({
    this.isPhoneNumber = true,
    required this.data,
  });

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, UpdateOTPScreen(
            isPhoneNumber: isPhoneNumber,
            data: data,
          ));
}

@TypedGoRoute<ProductDetailsScreenRoute>(path: '/product-details')
class ProductDetailsScreenRoute extends GoRouteData {
  const ProductDetailsScreenRoute(this.productID);

  final String productID;

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, ProductDetailsScreen(productID: productID));
}

@TypedGoRoute<CheckoutScreenRoute>(path: '/checkout')
class CheckoutScreenRoute extends GoRouteData {
  const CheckoutScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const CheckoutScreen());
}

@TypedGoRoute<ProductSearchScreenRoute>(path: '/search')
class ProductSearchScreenRoute extends GoRouteData {
  final SearchFilter? $extra;
  const ProductSearchScreenRoute([this.$extra]);

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, ProductSearchScreen(searchFilter: $extra));
}

@TypedGoRoute<EditProfileScreenRoute>(path: '/edit-profile')
class EditProfileScreenRoute extends GoRouteData {
  const EditProfileScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const EditProfileScreen());
}

@TypedGoRoute<ChangePasswordScreenRoute>(path: '/change-password')
class ChangePasswordScreenRoute extends GoRouteData {
  const ChangePasswordScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const ChangePasswordScreen());
}

@TypedGoRoute<SecurityAndPrivacyScreenRoute>(path: '/security-privacy')
class SecurityAndPrivacyScreenRoute extends GoRouteData {
  const SecurityAndPrivacyScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const SecurityAndPrivacyScreen());
}

@TypedGoRoute<SettingsScreenRoute>(path: '/settings')
class SettingsScreenRoute extends GoRouteData {
  const SettingsScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const SettingsScreen());
}

@TypedGoRoute<AuctionLandingScreenRoute>(path: '/auction-landing')
class AuctionLandingScreenRoute extends GoRouteData {
  const AuctionLandingScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const AuctionLandingScreen());
}

@TypedGoRoute<SubscriptionScreenRoute>(path: '/subscription')
class SubscriptionScreenRoute extends GoRouteData {
  const SubscriptionScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const SubscriptionScreen());
}

@TypedGoRoute<EditKYCScreenRoute>(path: '/edit-kyc')
class EditKYCScreenRoute extends GoRouteData {
  const EditKYCScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const EditKYCScreen());
}

@TypedGoRoute<DoKYCScreenRoute>(path: '/do-kyc')
class DoKYCScreenRoute extends GoRouteData {
  const DoKYCScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const DoKYCScreen());
}

@TypedGoRoute<NewPhoneNumberRoute>(path: '/new-phonenumber')
class NewPhoneNumberRoute extends GoRouteData {
  const NewPhoneNumberRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const NewPhoneNumber());
}

@TypedGoRoute<NewEmailScreenRoute>(path: '/new-email')
class NewEmailScreenRoute extends GoRouteData {
  const NewEmailScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const NewEmailScreen());
}

@TypedGoRoute<StoreProductsScreenRoute>(path: '/store-products')
class StoreProductsScreenRoute extends GoRouteData {
  const StoreProductsScreenRoute(this.$extra);

  final GetStoreModel $extra;

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, StoreProductsScreen($extra));
}

@TypedGoRoute<StoreDetailsScreenRoute>(path: '/store-details')
class StoreDetailsScreenRoute extends GoRouteData {
  final GetStoreModel $extra;
  const StoreDetailsScreenRoute(this.$extra);

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, StoreDetailsScreen($extra));
}

@TypedGoRoute<PrivacyPolicyScreenRoute>(path: '/privacy-policy')
class PrivacyPolicyScreenRoute extends GoRouteData {
  const PrivacyPolicyScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const PrivacyPolicyScreen());
}

@TypedGoRoute<TermsAndConditionsScreenRoute>(path: '/terms-and-conditions')
class TermsAndConditionsScreenRoute extends GoRouteData {
  const TermsAndConditionsScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const TermsAndConditionsScreen());
}

@TypedGoRoute<FAQScreenRoute>(path: '/faq')
class FAQScreenRoute extends GoRouteData {
  const FAQScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const FAQScreen());
}

@TypedGoRoute<AboutUsScreenRoute>(path: '/about-us')
class AboutUsScreenRoute extends GoRouteData {
  const AboutUsScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const AboutUsScreen());
}

@TypedGoRoute<CategoriesScreenRoute>(path: '/categories')
class CategoriesScreenRoute extends GoRouteData {
  const CategoriesScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const CategoriesScreen());
}

@TypedGoRoute<AddProductScreenRoute>(path: '/add-product')
class AddProductScreenRoute extends GoRouteData {
  final GetProductModel? $extra;
  final String? storeId;
  final bool isEditing;

  AddProductScreenRoute(
    this.$extra, {
    this.storeId,
    this.isEditing = false,
  }
      // this.storeId,
      // this.$extra,
      // this.isEditing,
      );

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, AddProductScreen(
            storeId: storeId!,
            productToEdit: $extra!,
            isEditing: isEditing,
          ));
}

@TypedGoRoute<BookmarkedProductsScreenRoute>(path: '/bookmarked-products')
class BookmarkedProductsScreenRoute extends GoRouteData {
  const BookmarkedProductsScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const BookmarkedProductsScreen());
}

@TypedGoRoute<ChatScreenRoute>(path: '/chat')
class ChatScreenRoute extends GoRouteData {
  ChatScreenRoute(this.$extra);

  final ConversationListData $extra;

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, ChatScreen($extra));
}

@TypedGoRoute<NotificationsScreenRoute>(path: '/notifications')
class NotificationsScreenRoute extends GoRouteData {
  const NotificationsScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const NotificationsScreen());
}

@TypedGoRoute<BidDetailsScreenRoute>(path: '/bid-details')
class BidDetailsScreenRoute extends GoRouteData {
  const BidDetailsScreenRoute(this.$extra);

  final ProductData $extra;

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, BidDetailsScreen($extra));
}

@TypedGoRoute<AuctionSearchScreenRoute>(path: '/auction-search')
class AuctionSearchScreenRoute extends GoRouteData {
  const AuctionSearchScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const AuctionSearchScreen());
}

@TypedGoRoute<MonitorMyBidsScreenRoute>(path: '/monitor-bids')
class MonitorMyBidsScreenRoute extends GoRouteData {
  const MonitorMyBidsScreenRoute();

  @override
  Page<void> buildPage(
          BuildContext context, GoRouterState state) =>
      _kuduPage(state, const MonitorMyBidsScreen());
}
