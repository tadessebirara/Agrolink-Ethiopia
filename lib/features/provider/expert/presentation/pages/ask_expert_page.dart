import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/constants/app_dimensions.dart';
import 'package:mobile_app/core/widgets/primary_button.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/provider/expert/presentation/providers/expert_question_provider.dart';
import '../../models/agricultural_expert.dart';
import '../../models/expert_question.dart';
import 'package:mobile_app/features/agent/farmers/models/agent_farmer.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';

class ExpertQuestionPage extends ConsumerStatefulWidget {
  final Expert expert;
  final AgentFarmer? assistedFarmer;

  const ExpertQuestionPage({
    super.key,
    required this.expert,
    this.assistedFarmer,
  });

  @override
  ConsumerState<ExpertQuestionPage> createState() => _ExpertQuestionPageState();
}

class _ExpertQuestionPageState extends ConsumerState<ExpertQuestionPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _scrollController = ScrollController();

  String _selectedIssueType = 'Crop Production';
  bool _isLoading = false;
  bool _hasDraft = false;
  bool _farmerConsent = false;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const List<_IssueTypeData> _issueTypes = [
    _IssueTypeData(
      'Crop Production',
      Icons.agriculture_outlined,
      AppColors.primary,
    ),
    _IssueTypeData('Plant Disease', Icons.healing_outlined, Colors.red),
    _IssueTypeData('Pest Problem', Icons.bug_report_outlined, Colors.orange),
    _IssueTypeData('Soil Problem', Icons.landscape_outlined, Colors.brown),
    _IssueTypeData('Animal Health', Icons.pets_outlined, Colors.blue),
    _IssueTypeData('Irrigation', Icons.water_drop_outlined, Colors.cyan),
    _IssueTypeData('Other', Icons.help_outline, AppColors.textSecondary),
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    _subjectController.addListener(_onTextChanged);
    _descriptionController.addListener(_onTextChanged);

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _scrollController.dispose();
    _subjectController.removeListener(_onTextChanged);
    _descriptionController.removeListener(_onTextChanged);
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final hasDraft =
        _subjectController.text.isNotEmpty ||
        _descriptionController.text.isNotEmpty;
    if (hasDraft != _hasDraft) {
      setState(() => _hasDraft = hasDraft);
    }
  }

  Future<void> _submitQuestion() async {
    if (!_formKey.currentState!.validate()) {
      _scrollToFirstError();
      return;
    }

    final actor = ref.read(currentUserProvider);
    final assisted = actor?.role.isAgent == true ? widget.assistedFarmer : null;
    final canSubmit =
        actor != null &&
        (actor.role.isFarmer ||
            (actor.role.isAgent && assisted != null && _farmerConsent));
    if (!canSubmit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choose an assigned farmer and record their approval.'),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    final question = ExpertQuestion(
      id: 'question-${DateTime.now().microsecondsSinceEpoch}',
      farmerId: assisted?.id ?? actor.id,
      expertId: widget.expert.id,
      expertName: widget.expert.fullName,
      subject: _subjectController.text.trim(),
      description: _descriptionController.text.trim(),
      issueType: _selectedIssueType,
      status: ExpertQuestionStatus.pending,
      createdAt: DateTime.now(),
      assistedByAgentId: assisted == null ? null : actor.id,
      farmerApprovalAt: assisted == null ? null : DateTime.now(),
    );

    ref.read(expertQuestionsProvider.notifier).add(question);

    setState(() => _isLoading = false);

    _showSuccessBottomSheet();
  }

  void _scrollToFirstError() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _showSuccessBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SuccessBottomSheet(
        expertName: widget.expert.fullName,
        onNavigateToQuestions: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: widget.assistedFarmer == null
          ? AppColors.background
          : AgentColors.background,
      appBar: AppBar(
        title: const Text('Ask an Expert'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_hasDraft)
            Padding(
              padding: const EdgeInsets.only(right: AppDimensions.spacing12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacing8,
                    vertical: AppDimensions.spacing4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppDimensions.radius8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.save_outlined,
                        size: AppDimensions.iconSmall,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Draft',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Form(
              key: _formKey,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildExpertCard(textTheme)),
                  SliverToBoxAdapter(child: _buildSectionHeader(textTheme)),
                  SliverToBoxAdapter(child: _buildIssueTypeChips(textTheme)),
                  SliverToBoxAdapter(child: _buildSubjectField(textTheme)),
                  SliverToBoxAdapter(child: _buildDescriptionField(textTheme)),
                  SliverToBoxAdapter(child: _buildSubmitSection(textTheme)),
                  SliverPadding(
                    padding: const EdgeInsets.only(
                      bottom: AppDimensions.spacing32,
                    ),
                    sliver: const SliverToBoxAdapter(child: SizedBox()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpertCard(TextTheme textTheme) {
    return Container(
      margin: const EdgeInsets.all(AppDimensions.spacing16),
      padding: const EdgeInsets.all(AppDimensions.spacing16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.08),
            AppColors.primary.withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primaryLight,
                child: widget.expert.profileImageUrl != null
                    ? ClipOval(
                        child: Image.network(
                          widget.expert.profileImageUrl!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.person_outline,
                                size: 30,
                                color: AppColors.primary,
                              ),
                        ),
                      )
                    : const Icon(
                        Icons.person_outline,
                        size: 30,
                        color: AppColors.primary,
                      ),
              ),
              if (widget.expert.isVerified)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: const Icon(
                      Icons.verified,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppDimensions.spacing12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.expert.fullName,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (widget.expert.isVerified)
                      Tooltip(
                        message: 'Verified Expert',
                        child: Icon(
                          Icons.verified,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  widget.expert.professionalTitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.expert.location,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacing12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: widget.expert.isAvailable
                            ? AppColors.success.withValues(alpha: 0.15)
                            : AppColors.textSecondary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radius8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.circle,
                            size: 6,
                            color: widget.expert.isAvailable
                                ? AppColors.success
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.expert.isAvailable ? 'Available' : 'Busy',
                            style: textTheme.labelSmall?.copyWith(
                              color: widget.expert.isAvailable
                                  ? AppColors.success
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing16,
        AppDimensions.spacing8,
        AppDimensions.spacing16,
        AppDimensions.spacing4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Describe Your Agricultural Problem',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacing4),
          Text(
            'Provide clear details so the expert can give you the best advice.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIssueTypeChips(TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing16,
        AppDimensions.spacing8,
        AppDimensions.spacing16,
        AppDimensions.spacing16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Problem Category',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacing8),
          Wrap(
            spacing: AppDimensions.spacing8,
            runSpacing: AppDimensions.spacing8,
            children: _issueTypes.map((type) {
              final isSelected = _selectedIssueType == type.label;
              return FilterChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      type.icon,
                      size: 16,
                      color: isSelected ? Colors.white : type.color,
                    ),
                    const SizedBox(width: 6),
                    Text(type.label),
                  ],
                ),
                selected: isSelected,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedIssueType = type.label);
                },
                selectedColor: type.color,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 13,
                ),
                side: BorderSide(
                  color: isSelected ? type.color : AppColors.border,
                  width: 1.2,
                ),
                backgroundColor: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radius20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacing12,
                  vertical: AppDimensions.spacing8,
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectField(TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing16,
        0,
        AppDimensions.spacing16,
        AppDimensions.spacing16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question Subject',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacing8),
          TextFormField(
            controller: _subjectController,
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'e.g., Yellow leaves on my maize plants',
              counterText: '',
              prefixIcon: Padding(
                padding: const EdgeInsets.all(AppDimensions.spacing12),
                child: Icon(
                  Icons.subject_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a subject for your question';
              }
              if (value.trim().length < 5) {
                return 'Subject must be at least 5 characters';
              }
              return null;
            },
            onChanged: (_) => _formKey.currentState?.validate(),
          ),
          const SizedBox(height: AppDimensions.spacing4),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${_subjectController.text.length}/100',
              style: textTheme.bodySmall?.copyWith(
                color: _subjectController.text.length > 90
                    ? AppColors.warning
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionField(TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing16,
        0,
        AppDimensions.spacing16,
        AppDimensions.spacing16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Problem Description',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacing8),
          TextFormField(
            controller: _descriptionController,
            maxLines: 6,
            minLines: 4,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText:
                  'Describe what happened, when it started, affected crops/animals, '
                  'weather conditions, and what you\'ve tried so far...',
              counterText: '',
              alignLabelWithHint: true,
              prefixIcon: Padding(
                padding: const EdgeInsets.only(
                  top: AppDimensions.spacing12,
                  left: AppDimensions.spacing12,
                  right: AppDimensions.spacing8,
                  bottom: AppDimensions.spacing12,
                ),
                child: Icon(
                  Icons.description_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please describe your problem';
              }
              if (value.trim().length < 20) {
                return 'Please provide at least 20 characters for better assistance';
              }
              return null;
            },
            onChanged: (_) => _formKey.currentState?.validate(),
          ),
          const SizedBox(height: AppDimensions.spacing4),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${_descriptionController.text.length}/1000',
              style: textTheme.bodySmall?.copyWith(
                color: _descriptionController.text.length > 900
                    ? AppColors.warning
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitSection(TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing16,
        AppDimensions.spacing8,
        AppDimensions.spacing16,
        AppDimensions.spacing24,
      ),
      child: Column(
        children: [
          if (widget.assistedFarmer != null)
            Card(
              child: CheckboxListTile(
                value: _farmerConsent,
                onChanged: _isLoading
                    ? null
                    : (value) =>
                          setState(() => _farmerConsent = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  '${widget.assistedFarmer!.fullName} approved this question',
                ),
                subtitle: const Text(
                  'You are submitting this question as the assigned agent.',
                ),
              ),
            ),
          PrimaryButton(
            label: 'Submit Question',
            icon: Icons.send_outlined,
            isExpanded: true,
            isLoading: _isLoading,
            onPressed:
                _isLoading || (widget.assistedFarmer != null && !_farmerConsent)
                ? null
                : _submitQuestion,
          ),
          const SizedBox(height: AppDimensions.spacing16),
          Container(
            padding: const EdgeInsets.all(AppDimensions.spacing12),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppDimensions.radius12),
              border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 18, color: AppColors.info),
                const SizedBox(width: AppDimensions.spacing8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How it works',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.info,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Your question will be sent to ${widget.expert.fullName}. '
                        'You\'ll receive a notification when they respond. '
                        'Response time varies by expert availability.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IssueTypeData {
  final String label;
  final IconData icon;
  final Color color;

  const _IssueTypeData(this.label, this.icon, this.color);
}

class _SuccessBottomSheet extends StatefulWidget {
  final String expertName;
  final VoidCallback onNavigateToQuestions;

  const _SuccessBottomSheet({
    required this.expertName,
    required this.onNavigateToQuestions,
  });

  @override
  State<_SuccessBottomSheet> createState() => _SuccessBottomSheetState();
}

class _SuccessBottomSheetState extends State<_SuccessBottomSheet>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _checkController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _checkAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _checkController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );
    _checkAnimation = CurvedAnimation(
      parent: _checkController,
      curve: Curves.easeOutCubic,
    );

    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _checkController.forward();
    });

    HapticFeedback.lightImpact();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.all(AppDimensions.spacing16),
      padding: const EdgeInsets.all(AppDimensions.spacing24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.success,
                    AppColors.success.withValues(alpha: 0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: AnimatedBuilder(
                animation: _checkAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _CheckPainter(_checkAnimation.value),
                    size: const Size(80, 80),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spacing20),
          Text(
            'Question Submitted!',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spacing8),
          Text(
            'Your question has been sent to ${widget.expertName}. '
            'You\'ll get a notification when they respond.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spacing24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.spacing12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius12,
                      ),
                    ),
                  ),
                  child: const Text('Continue Asking'),
                ),
              ),
              const SizedBox(width: AppDimensions.spacing12),
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.onNavigateToQuestions,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.spacing12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius12,
                      ),
                    ),
                  ),
                  child: const Text('View My Questions'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double progress;

  _CheckPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    const radius = 28.0;

    if (progress <= 0.5) {
      final circleProgress = progress * 2;
      final sweepAngle = 2 * 3.14159 * circleProgress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -3.14159 / 2,
        sweepAngle,
        false,
        paint,
      );
    } else {
      canvas.drawCircle(center, radius, paint);

      final checkProgress = (progress - 0.5) * 2;
      final path = Path();
      path.moveTo(size.width * 0.28, size.height * 0.5);
      path.lineTo(size.width * 0.45, size.height * 0.68);
      path.lineTo(size.width * 0.72, size.height * 0.35);

      final checkPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final metrics = path.computeMetrics().first;
      final length = metrics.length * checkProgress;
      final extractPath = metrics.extractPath(0, length);
      canvas.drawPath(extractPath, checkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
