import 'package:emychat/features/auth/providers/auth_provider.dart';
import 'package:emychat/features/pricing/providers/pricing_provider.dart';
import 'package:emychat/features/workspace/providers/workspace_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../app/routes/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/asset_constants.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/onboarding_stepper.dart';

import '../../../../core/network/api_client.dart';
import '../providers/workspace_creation_provider.dart';
import '../repositories/onboarding_repository.dart';
import '../services/onboarding_service.dart';

class WorkspaceCreationScreen extends StatelessWidget {
  const WorkspaceCreationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WorkspaceCreationProvider>(
      create: (ctx) => WorkspaceCreationProvider(
        onboardingRepository: OnboardingRepository(
          onboardingService: OnboardingService(
            apiClient: ctx.read<ApiClient>(),
          ),
        ),
      ),
      child: const _WorkspaceCreationView(),
    );
  }
}

class _WorkspaceCreationView extends StatelessWidget {
  const _WorkspaceCreationView();

  Future<void> _handleCreateWorkspace(BuildContext context) async {
    final provider = context.read<WorkspaceCreationProvider>();
    final wsController = context.read<WorkspaceController>();
    final auth = context.read<AuthController?>();
    final workspace = await provider.submitWorkspace(
      wsController,
      userId: auth?.userId,
    );

    if (!context.mounted) return;

    if (workspace != null) {
      Navigator.of(context).pushReplacementNamed(AppRouter.checkout);
    } else if (wsController.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(wsController.errorMessage!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkspaceCreationProvider>();
    final formKey = provider.formKey;
    final wsNameCtrl = provider.wsNameCtrl;
    final businessNameCtrl = provider.businessNameCtrl;
    final slugCtrl = provider.slugCtrl;
    final selectedCategory = provider.selectedCategory;
    final selectedTimezone = provider.selectedTimezone;
    final selectedCountry = provider.selectedCountry;
    final categories = provider.categories;
    final timezones = provider.timezones;
    final countries = provider.countries;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 680;
    final wsController = context.watch<WorkspaceController>();
    final pricing = context.watch<PricingController>();
    final selectedPlan = pricing.selectedPlan;

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 18 : 36,
            vertical: 36,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
                  // Logo
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: AppColors.cardOf(context),
                          border: Border.all(color: AppColors.borderOf(context)),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: Image.asset(
                          AssetConstants.aLogo,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              Icon(
                                RemixIcons.apps_2_fill,
                                color: AppColors.primaryOf(context),
                                size: 18,
                              ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'emy',
                              style: AppTextStyles.t(
                                20,
                                w: FontWeight.w700,
                                c: AppColors.textOf(context),
                              ),
                            ),
                            TextSpan(
                              text: 'chat',
                              style: AppTextStyles.t(
                                20,
                                w: FontWeight.w700,
                                c: AppColors.primaryOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Stepper (Step 1 of 3)
                  const OnboardingStepper(currentStep: 1),

                  const SizedBox(height: 28),

                  // Main Container Card
                  Container(
                    padding: EdgeInsets.all(isMobile ? 20 : 32),
                    decoration: BoxDecoration(
                      color: AppColors.cardOf(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderOf(context)),
                    ),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryOf(context).withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  RemixIcons.building_4_line,
                                  color: AppColors.primaryOf(context),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Create your Workspace',
                                      style: AppTextStyles.t(
                                        20,
                                        w: FontWeight.w700,
                                        c: AppColors.textOf(context),
                                      ),
                                    ),
                                    Text(
                                      'A dedicated multi-tenant container for your team and automations.',
                                      style: AppTextStyles.t(
                                        12,
                                        c: AppColors.textSecondaryOf(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),
                          Divider(color: AppColors.dividerOf(context)),
                          const SizedBox(height: 20),

                          // Workspace Name
                          Text(
                            'WORKSPACE NAME',
                            style: AppTextStyles.t(
                              11,
                              w: FontWeight.w700,
                              c: AppColors.textSecondaryOf(context),
                              ls: 0.8,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: wsNameCtrl,
                            cursorColor: AppColors.primaryOf(context),
                            style: TextStyle(
                              color: AppColors.textOf(context),
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              hintText: 'e.g. Acme Growth Fleet',
                              prefixIcon: Icon(
                                RemixIcons.community_line,
                                size: 18,
                                color: AppColors.textMutedOf(context),
                              ),
                              filled: true,
                              fillColor: AppColors.cardMutedOf(context),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColors.borderOf(context),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColors.primaryOf(context),
                                  width: 1.5,
                                ),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Please enter a workspace name';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          // Business Legal / Trading Name
                          Text(
                            'BUSINESS NAME',
                            style: AppTextStyles.t(
                              11,
                              w: FontWeight.w700,
                              c: AppColors.textSecondaryOf(context),
                              ls: 0.8,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: businessNameCtrl,
                            cursorColor: AppColors.primaryOf(context),
                            style: TextStyle(
                              color: AppColors.textOf(context),
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              hintText: 'e.g. Acme Media Corp',
                              prefixIcon: Icon(
                                RemixIcons.store_2_line,
                                size: 18,
                                color: AppColors.textMutedOf(context),
                              ),
                              filled: true,
                              fillColor: AppColors.cardMutedOf(context),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColors.borderOf(context),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColors.primaryOf(context),
                                  width: 1.5,
                                ),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Please enter your business or brand name';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          // Workspace Slug URL
                          Text(
                            'WORKSPACE URL / SLUG',
                            style: AppTextStyles.t(
                              11,
                              w: FontWeight.w700,
                              c: AppColors.textSecondaryOf(context),
                              ls: 0.8,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: slugCtrl,
                            cursorColor: AppColors.primaryOf(context),
                            style: TextStyle(
                              color: AppColors.textOf(context),
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              prefixText: 'emychat.app/',
                              prefixStyle: TextStyle(
                                color: AppColors.primaryOf(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              hintText: 'acme-media',
                              filled: true,
                              fillColor: AppColors.cardMutedOf(context),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColors.borderOf(context),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColors.primaryOf(context),
                                  width: 1.5,
                                ),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Please enter a URL slug';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          // Business Category Dropdown
                          Text(
                            'BUSINESS CATEGORY',
                            style: AppTextStyles.t(
                              11,
                              w: FontWeight.w700,
                              c: AppColors.textSecondaryOf(context),
                              ls: 0.8,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: AppColors.cardMutedOf(context),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderOf(context)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedCategory,
                                isExpanded: true,
                                icon: Icon(
                                  RemixIcons.arrow_down_s_line,
                                  size: 18,
                                  color: AppColors.textSecondaryOf(context),
                                ),
                                dropdownColor: AppColors.cardMutedOf(context),
                                style: TextStyle(
                                  color: AppColors.textOf(context),
                                  fontSize: 14,
                                ),
                                items: categories.map((c) {
                                  return DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) provider.setCategory(val);
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Time Zone & Country
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PRIMARY TIMEZONE',
                                      style: AppTextStyles.t(
                                        11,
                                        w: FontWeight.w700,
                                        c: AppColors.textSecondaryOf(context),
                                        ls: 0.8,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardMutedOf(context),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.borderOf(context),
                                        ),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: selectedTimezone,
                                          isExpanded: true,
                                          icon: Icon(
                                            RemixIcons.arrow_down_s_line,
                                            size: 16,
                                            color: AppColors.textSecondaryOf(context),
                                          ),
                                          dropdownColor:
                                              AppColors.cardMutedOf(context),
                                          style: TextStyle(
                                            color: AppColors.textOf(context),
                                            fontSize: 13,
                                          ),
                                          items: timezones.map((tz) {
                                            return DropdownMenuItem(
                                              value: tz,
                                              child: Text(
                                                tz,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (val) {
                                            if (val != null) {
                                              provider.setTimezone(val);
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'COUNTRY',
                                      style: AppTextStyles.t(
                                        11,
                                        w: FontWeight.w700,
                                        c: AppColors.textSecondaryOf(context),
                                        ls: 0.8,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardMutedOf(context),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.borderOf(context),
                                        ),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: selectedCountry,
                                          isExpanded: true,
                                          icon: Icon(
                                            RemixIcons.arrow_down_s_line,
                                            size: 16,
                                            color: AppColors.textSecondaryOf(context),
                                          ),
                                          dropdownColor:
                                              AppColors.cardMutedOf(context),
                                          style: TextStyle(
                                            color: AppColors.textOf(context),
                                            fontSize: 13,
                                          ),
                                          items: countries.map((c) {
                                            return DropdownMenuItem(
                                              value: c,
                                              child: Text(
                                                c,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (val) {
                                            if (val != null) {
                                              provider.setCountry(val);
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 28),

                          // Selected Plan Badge
                          if (selectedPlan != null)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.cardMutedOf(context).withValues(
                                  alpha: 0.5,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.borderOf(context)),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    RemixIcons.shield_check_line,
                                    size: 16,
                                    color: AppColors.primaryOf(context),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Plan to link: ${selectedPlan.name} (${selectedPlan.maxConnectedAccounts} accounts, ${selectedPlan.monthlyMessages} msgs/mo)',
                                      style: AppTextStyles.t(
                                        12,
                                        w: FontWeight.w500,
                                        c: AppColors.textSecondaryOf(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 24),

                          // Submit Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: wsController.isCreating
                                ? Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor: AlwaysStoppedAnimation(
                                        AppColors.primaryOf(context),
                                      ),
                                    ),
                                  )
                                : GradientButton(
                                    label: 'Create Workspace & Proceed to Checkout',
                                    icon: RemixIcons.arrow_right_line,
                                    onTap: () =>
                                        _handleCreateWorkspace(context),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
