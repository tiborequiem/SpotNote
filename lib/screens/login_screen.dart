import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/cozy_feedback_service.dart';
import '../widgets/pixel_art.dart';

enum _AuthAction { none, signIn, createAccount, google }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isObsecure = true;
  bool _isCreatingAccount = false;
  _AuthAction _activeAction = _AuthAction.none;

  bool get _isBusy => _activeAction != _AuthAction.none;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _key = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
      case 'wrong-password':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'account-exists-with-different-credential':
        return 'This email is already linked to a different sign-in method.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled in Firebase Console.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  void _goToNav(User? user, {String? fallbackName, String? fallbackEmail}) {
    final String displayName = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!.trim()
        : ((fallbackName?.trim().isNotEmpty ?? false)
            ? fallbackName!.trim()
            : (user?.email?.split('@').first ?? 'Student'));

    if (!mounted) return;
    CozyFeedbackService.instance.playChime();
    Navigator.pushReplacementNamed(
      context,
      "/nav",
      arguments: {
        "name": displayName,
        "email": user?.email ?? fallbackEmail ?? '',
      },
    );
  }

  Future<void> _signIn() async {
    setState(() => _isCreatingAccount = false);
    if (!_key.currentState!.validate()) return;

    setState(() => _activeAction = _AuthAction.signIn);
    try {
      final UserCredential cred =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      _goToNav(
        cred.user,
        fallbackName: _nameController.text.trim(),
        fallbackEmail: _emailController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      _showMessage(_friendlyAuthError(e));
    } catch (_) {
      _showMessage('Could not sign in. Please try again.');
    } finally {
      if (mounted) setState(() => _activeAction = _AuthAction.none);
    }
  }

  Future<void> _createAccount() async {
    setState(() => _isCreatingAccount = true);
    if (!_key.currentState!.validate()) return;

    setState(() => _activeAction = _AuthAction.createAccount);
    try {
      final String name = _nameController.text.trim();
      final String email = _emailController.text.trim();
      final UserCredential cred =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: _passwordController.text,
      );
      await cred.user?.updateDisplayName(name);

      _goToNav(cred.user, fallbackName: name, fallbackEmail: email);
    } on FirebaseAuthException catch (e) {
      _showMessage(_friendlyAuthError(e));
    } catch (_) {
      _showMessage('Could not create account. Please try again.');
    } finally {
      if (mounted) setState(() => _activeAction = _AuthAction.none);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (!kIsWeb &&
        defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      _showMessage(
        'Google sign-in is only supported on Android, iOS, and Web. Use Email/Password here.',
      );
      return;
    }

    setState(() => _activeAction = _AuthAction.google);
    try {
      if (kIsWeb) {
        final GoogleAuthProvider googleProvider = GoogleAuthProvider()
          ..setCustomParameters({'prompt': 'select_account'});
        final UserCredential cred =
            await FirebaseAuth.instance.signInWithPopup(googleProvider);
        if (cred.user == null) return;
        _goToNav(cred.user);
        return;
      }

      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      if (googleAuth.idToken == null && googleAuth.accessToken == null) {
        _showMessage('Google did not return an auth token. Try again.');
        return;
      }

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential cred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      if (cred.user == null) return;
      _goToNav(cred.user);
    } on FirebaseAuthException catch (e) {
      const Set<String> cancelledCodes = {
        'web-context-canceled',
        'popup-closed-by-user',
        'canceled',
        'user-cancelled',
      };
      if (cancelledCodes.contains(e.code)) return;
      _showMessage(_friendlyAuthError(e));
    } on PlatformException catch (e) {
      if (e.code == 'sign_in_canceled') return;
      _showMessage(
        'Google sign-in error (${e.code}):${e.message ?? 'failed'}',
      );
    } catch (_) {
      _showMessage('Could not sign in with Google. Please try again.');
    } finally {
      if (mounted) setState(() => _activeAction = _AuthAction.none);
    }
  }

  Future<void> _openForgotPasswordDialog() async {
    final String? emailToReset = await showDialog<String>(
      context: context,
      builder: (_) => _ForgotPasswordDialog(
        initialEmail: _emailController.text.trim(),
      ),
    );
    if (emailToReset == null || !mounted) return;

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: emailToReset);
      _showMessage(
        'If an account exists for $emailToReset, a reset link has been sent. Check spam too.',
      );
    } on FirebaseAuthException catch (e) {
      _showMessage(_friendlyAuthError(e));
    } catch (_) {
      _showMessage('Could not send reset email. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PixelLoginBackdrop(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 86,
                          height: 86,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius:
                                const BorderRadius.all(Radius.circular(4)),
                            border: Border.all(color: cs.primary, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: cs.primary.withAlpha(77),
                                blurRadius: 18,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const PixelCatLogo(size: 68),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "SpotNote",
                        textAlign: TextAlign.center,
                        style: tt.headlineLarge?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Log quiet study & coffee spots",
                        textAlign: TextAlign.center,
                        style: tt.bodyMedium?.copyWith(color: cs.onSurface),
                      ),
                      const SizedBox(height: 24),
                      Card(
                        color: cs.surface.withAlpha(242),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Form(
                            key: _key,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextFormField(
                                  controller: _nameController,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    hintText: "What should we call you?",
                                    labelText: "Name / Username",
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: (value) {
                                    if (_isCreatingAccount &&
                                        (value == null ||
                                            value.trim().isEmpty)) {
                                      return "Name is required to create an account";
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    hintText: "you@university.edu",
                                    labelText: "Email",
                                    prefixIcon: Icon(Icons.email_outlined),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return "Email is required";
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: isObsecure,
                                  decoration: InputDecoration(
                                    hintText: "At least 8 characters",
                                    labelText: "Password",
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          isObsecure = !isObsecure;
                                        });
                                      },
                                      icon: Icon(
                                        isObsecure
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return "Password is required";
                                    }
                                    if (value.length < 8) {
                                      return "Password must be at least 8 characters";
                                    }
                                    return null;
                                  },
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: _isBusy
                                        ? null
                                        : _openForgotPasswordDialog,
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 4,
                                      ),
                                    ),
                                    child: const Text("Forgot password?"),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _isBusy ? null : _signIn,
                                  child: _activeAction == _AuthAction.signIn
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text("Sign In"),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton(
                                  onPressed: _isBusy ? null : _createAccount,
                                  child: _activeAction ==
                                          _AuthAction.createAccount
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text("Create Account"),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    const Expanded(child: Divider()),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        "OR",
                                        style: tt.labelSmall?.copyWith(
                                          color: cs.onSurface.withAlpha(153),
                                        ),
                                      ),
                                    ),
                                    const Expanded(child: Divider()),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton.icon(
                                  onPressed: _isBusy ? null : _signInWithGoogle,
                                  icon: _activeAction == _AuthAction.google
                                      ? const SizedBox(
                                          height: 18,
                                          width: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(
                                          "G",
                                          style: tt.titleMedium?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: cs.primary,
                                          ),
                                        ),
                                  label: const Text("Continue with Google"),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({required this.initialEmail});

  final String initialEmail;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  late final TextEditingController _emailController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Reset Password"),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Enter your account email and we'll send a password reset link.",
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: "you@university.edu",
                labelText: "Email",
                prefixIcon: Icon(Icons.email_outlined),
              ),
              onFieldSubmitted: (_) => _submit(),
              validator: (value) {
                final String trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) return "Email is required";
                if (!trimmed.contains('@')) return "Enter a valid email";
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text("Send Link"),
        ),
      ],
    );
  }
}