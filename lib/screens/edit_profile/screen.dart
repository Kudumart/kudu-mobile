import 'dart:convert';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/app/vendor_switch.dart';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:kudu/app/locator.dart';
import 'package:kudu/core/services/profile_service.dart';
import 'package:kudu/core/services/utility_storage_service.dart';
import 'package:kudu/data/api/model_error.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/shared_widgets/overlay/overlay.dart';
import 'package:kudu/models/user.dart';
import 'package:kudu/providers/profile_provider.dart';
import 'package:kudu/screens/edit_profile/widgets/country_data.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/images.dart';
import '../../core/shared_widgets/avatar.dart';

part 'widgets/new_email_screen.dart';

part 'widgets/form_fields.dart';
part 'widgets/phone_number_field.dart';
part 'widgets/complete_kyc_container.dart';
part 'widgets/dob_container.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late Future<UserData> _fetchUserProfile;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile = _loadUserProfile();
  }

  Future<UserData> _loadUserProfile() async {
    try {
      final UserDataService userDataService = locator<UserDataService>();

      var decodedData =
          jsonDecode('${StorageService().getString('userDetails')}');

      return userDataService.setUserData =
          UserData.fromJson(decodedData as Map<String, dynamic>);
    } catch (e) {
      throw ApiError(
        title: "Edit profile",
        message: e.toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Edit profile",
        subtitle: "Your personal details",
      ),
      body: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          UiConstant.horizontalPadding,
          8,
          UiConstant.horizontalPadding,
          0,
        ),
        child: FutureBuilder<UserData>(
          future: _fetchUserProfile,
          builder: (_, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => AppUiOverlay.showLoadingIndicator(context),
              );
              return const SizedBox(); // Placeholder while waiting
            } else {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => AppUiOverlay.dismissLoadingIndicator(),
              );
            }

            if (snapshot.hasError) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (snapshot.error is ApiError) {
                  final error = snapshot.error as ApiError;

                  AppUiOverlay().showErrorDialog(
                    context,
                    "user-profile",
                    info: error.message,
                    title: error.title,
                  );
                } else {
                  AppUiOverlay().showErrorDialog(
                    context,
                    "user-profile",
                    info: snapshot.error.toString(),
                  );
                }
              });
              return const Center(
                child: KuduIllustratedState(
                  illustration: AppUiImage.illoBag,
                  title: "Couldn't load your profile",
                  message: "Check your connection and open this page again.",
                ),
              );
            }

            if (snapshot.hasData) {
              final userProfile = snapshot.data!;
              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: KuduColors.primary,
                        ),
                        child: UserCircleAvatar(
                          userProfile.photo,
                          circleRadius: 44,
                          imageSize: const Size(88, 88),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "${userProfile.firstName ?? ''} ${userProfile.lastName ?? ''}"
                          .trim(),
                      textAlign: TextAlign.center,
                      style: KuduTypography.headlineMedium,
                    ),
                    if ((userProfile.email ?? '').isNotEmpty)
                      Text(
                        userProfile.email!,
                        textAlign: TextAlign.center,
                        style: KuduTypography.bodySmall,
                      ),
                    const SizedBox(height: 24),
                    // KYC only matters for sellers; customers get the
                    // "Become a vendor" prompt on the Profile tab instead.
                    if (userProfile.accountType?.toLowerCase() == 'vendor' &&
                        userProfile.isVerified != true) ...[
                      _CompleteKYCContainer(userProfile: userProfile),
                      const SizedBox(height: 24),
                    ],
                    _FormFields(userProfile),
                  ],
                ),
              );
            }

            return const Center(
              child: Text("No data available."),
            );
          },
        ),
      ),
    );
  }
}
