import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final GoogleSignIn _googleSignIn;

  final TokenRecord _accessTokenRecord = TokenRecord(null, null);
  final TokenRecord _idTokenRecord = TokenRecord(null, null);

  AuthService(this._googleSignIn);

  Stream<GoogleSignInAccount?> get onUserChanged =>
      _googleSignIn.onCurrentUserChanged;

  Future<void> signIn() => _googleSignIn.signIn();
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _clearCache();
  }

  void _clearCache() {
    _accessTokenRecord.clear();
    _idTokenRecord.clear();
  }

  Future<void> silentSignIn() => _googleSignIn.signInSilently();

  Future<bool> isSignedIn() => _googleSignIn.isSignedIn();

  Future<String> getAccessToken() async {
    if (TokenRecord.isValid(_accessTokenRecord)) {
      return _accessTokenRecord.value!;
    }

    final GoogleSignInAuthentication auth =
        await _getGoogleSignInAuthentication();
    final String? accessToken = auth.accessToken;
    if (accessToken == null || accessToken.isEmpty) {
      throw Exception("Failed to retrieve access token");
    }
    _accessTokenRecord.update(
        accessToken, DateTime.now().add(const Duration(hours: 1)));
    return _accessTokenRecord.value!;
  }

  Future<String> getIDToken() async {
    if (TokenRecord.isValid(_idTokenRecord)) {
      return _idTokenRecord.value!;
    }
    final GoogleSignInAuthentication auth =
        await _getGoogleSignInAuthentication();
    final String? idToken = auth.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw Exception("Failed to retrieve ID token");
    }
    _idTokenRecord.update(
        idToken, DateTime.now().add(const Duration(hours: 1)));
    return _idTokenRecord.value!;
  }

  Future<GoogleSignInAuthentication> _getGoogleSignInAuthentication() async {
    final GoogleSignInAccount? user = _googleSignIn.currentUser;
    if (user == null) {
      throw Exception("User not signed in");
    }
    return await user.authentication;
  }
}

class TokenRecord {
  String? value;
  DateTime? expiry;

  static const Duration tokenValidityBuffer = Duration(minutes: 5);
  TokenRecord(this.value, this.expiry);

  static bool isValid(TokenRecord token) {
    if (token.value == null || token.expiry == null) return false;
    return token.expiry!.isAfter(DateTime.now().add(tokenValidityBuffer));
  }

  void clear() {
    value = null;
    expiry = null;
  }

  void update(String newValue, DateTime newExpiry) {
    value = newValue;
    expiry = newExpiry;
  }
}
