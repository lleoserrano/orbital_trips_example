import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/theme/app_spacing.dart';
import 'controller/auth_controller.dart';

Widget authBuild(BuildContext context, OrbitalRouteContext routeContext) {
  final redirectTo = routeContext.queryParams['redirectTo'];
  return _AuthPage(
    redirectTo: (redirectTo == null || redirectTo.isEmpty) ? null : redirectTo,
  );
}

class _AuthPage extends StatefulWidget {
  const _AuthPage({this.redirectTo});

  /// Where [AuthGuardMiddleware] was headed before redirecting here.
  final String? redirectTo;

  @override
  State<_AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<_AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _passcode = TextEditingController();
  AuthController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Resolved here (not in build) so the scope isn't queried after the
    // route is disposed while navigating away.
    _controller ??= context.getOrbital<AuthController>();
  }

  @override
  void dispose() {
    _email.dispose();
    _passcode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final controller = _controller!;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await controller.login(email: _email.text.trim(), passcode: _passcode.text);
    if (!mounted || controller.state is! AuthSuccess) {
      return;
    }
    // The shell's own path (not a tab URI) so eagerBranches applies.
    await context.pushNamedAndRemoveAll(widget.redirectTo ?? '/app');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = _controller!;

    return Scaffold(
      appBar: AppBar(
        leading: Navigator.of(context).canPop()
            ? IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.pop(),
              )
            : null,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: controller.watch(
              (state) => _buildForm(theme, state, controller),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(
    ThemeData theme,
    AuthState state,
    AuthController controller,
  ) {
    final loading = state is AuthLoading;
    final colorScheme = theme.colorScheme;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xs,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        children: [
          Semantics(
            header: true,
            child: Text('Sign in', style: theme.textTheme.headlineMedium),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Pick up your trips where you left them.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(AppSpacing.sm),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.info_outline_rounded,
                      color: colorScheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Demo sign-in: any email works with passcode 123456. '
                      'Nothing is sent anywhere.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          TextFormField(
            key: const Key('auth-email'),
            controller: _email,
            readOnly: loading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'traveler@example.com',
            ),
            validator: (value) {
              final email = value?.trim() ?? '';
              if (!email.contains('@')) {
                return 'Enter an email address, like traveler@example.com';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            key: const Key('auth-passcode'),
            controller: _passcode,
            readOnly: loading,
            obscureText: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            decoration: const InputDecoration(labelText: 'Passcode'),
            validator: (value) =>
                (value ?? '').isEmpty ? 'Enter your passcode' : null,
            onFieldSubmitted: loading ? null : (_) => _submit(),
          ),
          if (state is AuthError) ...[
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              liveRegion: true,
              child: Text(
                state.message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.error,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: loading ? null : _submit,
            child: loading
                ? Semantics(
                    label: 'Signing in',
                    child: const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : const Text('Sign in'),
          ),
        ],
      ),
    );
  }
}
