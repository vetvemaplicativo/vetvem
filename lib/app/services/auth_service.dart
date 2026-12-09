import 'marketing_optin.dart';
import 'dart:convert';
import 'analytics_service.dart';
import 'dart:io';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../data/models/user_model.dart';
import 'auth_exceptions.dart';
import 'notification_service.dart';

class AuthService extends GetxService {
  final _firebase = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final Rx<UserModel?> currentUser = Rx(null);

  /// Visitante: navega sem conta (login anônimo do Firebase). Não é "logado".
  final isGuestRx = false.obs;
  bool get isGuest => isGuestRx.value;

  /// Profissional que o visitante queria agendar quando foi pedida a conta;
  /// a Home retoma o agendamento depois do login/cadastro.
  String? pendingVetId;

  bool get isLoggedIn => currentUser.value != null && !isGuest;

  @override
  void onInit() {
    super.onInit();
    // Mantém o estado de login entre sessões
    _firebase.authStateChanges().listen((user) {
      isGuestRx.value = user?.isAnonymous ?? false;
      if (user != null) {
        currentUser.value = UserModel(
          id: user.uid,
          name: user.displayName ?? user.email?.split('@').first ?? 'Usuário',
          email: user.email ?? '',
          photoUrl: user.photoURL,
        );
        if (!user.isAnonymous) {
          Future.delayed(const Duration(seconds: 2), () async {
            await NotificationService.init();
            await MarketingOptIn.syncTopic();
          });
        }
      } else {
        currentUser.value = null;
        NotificationService.dispose();
      }
    });
  }

  /// Abre uma sessão de visitante (login anônimo). Devolve false se não deu
  /// (sem rede etc.) — o chamador cai no fluxo normal de login.
  Future<bool> startGuestSession() async {
    try {
      if (_firebase.currentUser != null) return true;
      await _firebase.signInAnonymously().timeout(const Duration(seconds: 8));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> signInWithEmailAndPassword(String email, String password) async {
    try {
      final credential = await _firebase.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Tutor entra normalmente. Profissional também entra (usa o app como
      // tutor, sem perder o papel): o inverso — tutor virar profissional — é
      // barrado no Pro. Qualquer outro papel segue bloqueado.
      final doc = await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .get();
      final role = doc.data()?['role'];
      if (doc.exists && role != 'tutor' && role != 'professional') {
        await _firebase.signOut();
        throw const AuthException(
            'Esta conta não pode ser usada neste app.');
      }
      if (role == 'professional') {
        await _enableTutorForProfessional(credential.user!.uid, doc.data());
      }
    } on FirebaseAuthException catch (e) {
      throw _mapError(e);
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthExceptions.networkError;
    }
  }

  Future<void> createUserWithEmailAndPassword(
    String name,
    String email,
    String password, {
    String? cpf,
    String? phone,
    Map<String, dynamic>? address,
    Map<String, dynamic>? pet,
  }) async {
    UserCredential credential;
    try {
      credential = await _firebase.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapError(e);
    } catch (_) {
      throw AuthExceptions.networkError;
    }

    try {
      await credential.user?.updateDisplayName(name.trim());
      // Salva perfil do tutor no Firestore
      await _firestore.collection('users').doc(credential.user!.uid).set({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'role': 'tutor',
        'createdAt': FieldValue.serverTimestamp(),
        'platform': Platform.isIOS ? 'ios' : 'android',
        if (cpf != null && cpf.isNotEmpty) 'cpf': cpf,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (address != null) 'addresses': [address],
        if (pet != null) 'pets': [pet],
      });
    } catch (_) {
      // O login já foi criado, mas o perfil não foi salvo — sem isso a conta
      // fica "zumbi" (a pessoa consegue logar de novo, mas com o perfil
      // vazio, sem aviso). Desfaz o login pra poder tentar de novo do zero
      // com o mesmo e-mail, em vez de ficar presa nesse estado quebrado.
      try {
        await credential.user?.delete();
      } catch (_) {}
      throw AuthExceptions.networkError;
    }
  }

  /// Marca a conta de um profissional como "também tutor". O papel continua
  /// `professional` (vitrine, repasses e site dependem dele); `tutor_enabled`
  /// só diz ao servidor que existem dois apps com tokens e caixas separados.
  Future<void> _enableTutorForProfessional(
      String uid, Map<String, dynamic>? data) async {
    if (data?['tutor_enabled'] == true) return;
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .set({'tutor_enabled': true}, SetOptions(merge: true));
    } catch (_) {
      // Sem a marca o servidor trata como conta comum; tenta de novo no
      // próximo login.
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) throw AuthExceptions.googleCancelled;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebase.signInWithCredential(credential);
      final user = userCredential.user!;

      // Profissional pode usar o app como tutor (mantém o papel e ganha a
      // marca tutor_enabled, que separa as notificações de cada app).
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.data()?['role'] == 'professional') {
        await _enableTutorForProfessional(user.uid, doc.data());
        return;
      }

      // Cria o perfil se for primeiro login. Checa 'role' (não doc.exists)
      // porque um doc parcial pode já existir sem perfil completo (ex.:
      // gate de termos gravou algo antes de o login terminar).
      if (doc.data()?['role'] == null) {
        await _firestore.collection('users').doc(user.uid).set({
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'role': 'tutor',
          'createdAt': FieldValue.serverTimestamp(),
          'platform': Platform.isIOS ? 'ios' : 'android',
        }, SetOptions(merge: true));
        Get.find<AnalyticsService>().logSignUp('google');
      }
    } on AuthException {
      rethrow;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthExceptions.googleCancelled;
    }
  }

  Future<void> signInWithApple() async {
    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
        rawNonce: rawNonce,
      );

      final userCredential = await _firebase.signInWithCredential(oauthCredential);
      final user = userCredential.user!;

      // A Apple só envia o nome no primeiro login — salva se disponível
      final appleName = [
        appleCredential.givenName,
        appleCredential.familyName,
      ].where((s) => s != null && s.isNotEmpty).join(' ');
      if (appleName.isNotEmpty && (user.displayName ?? '').isEmpty) {
        await user.updateDisplayName(appleName);
      }

      // Profissional pode usar o app como tutor (ver signInWithGoogle).
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.data()?['role'] == 'professional') {
        await _enableTutorForProfessional(user.uid, doc.data());
        return;
      }

      // Cria documento no Firestore se for primeiro login
      if (!doc.exists) {
        await _firestore.collection('users').doc(user.uid).set({
          'name': user.displayName ?? appleName,
          'email': user.email ?? '',
          'role': 'tutor',
          'createdAt': FieldValue.serverTimestamp(),
          'platform': Platform.isIOS ? 'ios' : 'android',
        });
        Get.find<AnalyticsService>().logSignUp('apple');
      }
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw AuthExceptions.appleCancelled;
      }
      throw AuthExceptions.networkError;
    } on AuthException {
      rethrow;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthExceptions.appleCancelled;
    }
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  String _sha256ofString(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebase.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw const AuthException('Nenhuma conta encontrada com este e-mail.');
      }
      throw const AuthException('Erro ao enviar e-mail. Tente novamente.');
    }
  }

  Future<void> signOut() async {
    await _firebase.signOut();
  }

  AuthException _mapError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return AuthExceptions.invalidCredentials;
      case 'email-already-in-use':
        return AuthExceptions.emailAlreadyInUse;
      case 'weak-password':
        return const AuthException('A senha deve ter pelo menos 6 caracteres.');
      case 'invalid-email':
        return const AuthException('E-mail inválido.');
      case 'network-request-failed':
        return AuthExceptions.networkError;
      case 'too-many-requests':
        return const AuthException('Muitas tentativas. Aguarde alguns minutos.');
      default:
        return AuthException('Erro: ${e.message ?? e.code}');
    }
  }
}
