import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

// ============================================================
// KONSTANTE
// ============================================================

const Map<String, String> kCategories = {
  'elektricar': 'Električar',
  'vodovodar': 'Vodovodar',
  'pleskar': 'Pleskar',
  'mizar': 'Mizar',
  'gradbenik': 'Gradbenik',
  'zidar': 'Zidar',
  'keramicar': 'Keramičar',
  'parketar': 'Parketar',
  'krovec': 'Krovec / klepar',
  'ogrevanje': 'Ogrevanje in klima',
  'vrtnar': 'Vrtnar',
  'cistilec': 'Čiščenje',
  'selitve': 'Selitve',
  'kljucavnicar': 'Ključavničar',
  'servis': 'Servis aparatov',
};

// ============================================================
// MODELI
// ============================================================

DateTime _dt(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();

class UserModel {
  final String id, name, email, phone, role, city;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.city,
    required this.createdAt,
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> m) => UserModel(
        id: id,
        name: m['name'] ?? '',
        email: m['email'] ?? '',
        phone: m['phone'] ?? '',
        role: m['role'] ?? 'customer',
        city: m['city'] ?? '',
        createdAt: _dt(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'city': city,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

class ProviderModel {
  final String id, companyName, businessType, description, city;
  final List<String> categories, regions;
  final double avgRating;
  final int reviewCount;
  final bool isSponsored;
  final DateTime createdAt;

  ProviderModel({
    required this.id,
    required this.companyName,
    required this.businessType,
    required this.categories,
    this.description = '',
    required this.city,
    this.regions = const [],
    this.avgRating = 0,
    this.reviewCount = 0,
    this.isSponsored = false,
    required this.createdAt,
  });

  factory ProviderModel.fromMap(String id, Map<String, dynamic> m) =>
      ProviderModel(
        id: id,
        companyName: m['companyName'] ?? '',
        businessType: m['businessType'] ?? 'sp',
        categories: List<String>.from(m['categories'] ?? []),
        description: m['description'] ?? '',
        city: m['city'] ?? '',
        regions: List<String>.from(m['regions'] ?? []),
        avgRating: (m['avgRating'] ?? 0).toDouble(),
        reviewCount: (m['reviewCount'] ?? 0).toInt(),
        isSponsored: m['isSponsored'] ?? false,
        createdAt: _dt(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'companyName': companyName,
        'businessType': businessType,
        'categories': categories,
        'description': description,
        'city': city,
        'regions': regions,
        'avgRating': avgRating,
        'reviewCount': reviewCount,
        'isSponsored': isSponsored,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

class RequestModel {
  final String id, customerId, category, title, description, city, status;
  final double? budget;
  final String? targetProviderId, acceptedOfferId;
  final DateTime createdAt;

  RequestModel({
    required this.id,
    required this.customerId,
    required this.category,
    required this.title,
    required this.description,
    required this.city,
    this.status = 'open',
    this.budget,
    this.targetProviderId,
    this.acceptedOfferId,
    required this.createdAt,
  });

  factory RequestModel.fromMap(String id, Map<String, dynamic> m) =>
      RequestModel(
        id: id,
        customerId: m['customerId'] ?? '',
        category: m['category'] ?? '',
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        city: m['city'] ?? '',
        status: m['status'] ?? 'open',
        budget: m['budget'] == null ? null : (m['budget'] as num).toDouble(),
        targetProviderId: m['targetProviderId'],
        acceptedOfferId: m['acceptedOfferId'],
        createdAt: _dt(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'customerId': customerId,
        'category': category,
        'title': title,
        'description': description,
        'city': city,
        'status': status,
        'budget': budget,
        'targetProviderId': targetProviderId,
        'acceptedOfferId': acceptedOfferId,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

class OfferModel {
  final String id, requestId, providerId, customerId, message, status;
  final double price;
  final int estimatedDays;
  final DateTime createdAt;

  OfferModel({
    required this.id,
    required this.requestId,
    required this.providerId,
    required this.customerId,
    required this.price,
    this.message = '',
    this.estimatedDays = 1,
    this.status = 'pending',
    required this.createdAt,
  });

  factory OfferModel.fromMap(String id, Map<String, dynamic> m) => OfferModel(
        id: id,
        requestId: m['requestId'] ?? '',
        providerId: m['providerId'] ?? '',
        customerId: m['customerId'] ?? '',
        price: (m['price'] ?? 0).toDouble(),
        message: m['message'] ?? '',
        estimatedDays: (m['estimatedDays'] ?? 1).toInt(),
        status: m['status'] ?? 'pending',
        createdAt: _dt(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'requestId': requestId,
        'providerId': providerId,
        'customerId': customerId,
        'price': price,
        'message': message,
        'estimatedDays': estimatedDays,
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

class ReviewModel {
  final String id, providerId, customerId, requestId, comment;
  final int rating;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.providerId,
    required this.customerId,
    required this.requestId,
    required this.rating,
    this.comment = '',
    required this.createdAt,
  });

  factory ReviewModel.fromMap(String id, Map<String, dynamic> m) =>
      ReviewModel(
        id: id,
        providerId: m['providerId'] ?? '',
        customerId: m['customerId'] ?? '',
        requestId: m['requestId'] ?? '',
        rating: (m['rating'] ?? 5).toInt(),
        comment: m['comment'] ?? '',
        createdAt: _dt(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'providerId': providerId,
        'customerId': customerId,
        'requestId': requestId,
        'rating': rating,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

// ============================================================
// MAIN
// ============================================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await loadThemeMode();
  runApp(const MyApp());
}

// ---------- TEMA (rdeča, svetel / temen način) ----------

const Color kBrandRed = Color(0xFFC62828);

// Izbrani način teme: sistem / svetlo / temno. Shranjen na napravi.
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.system);

Future<void> loadThemeMode() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('themeMode');
    themeNotifier.value = ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  } catch (_) {
    themeNotifier.value = ThemeMode.system;
  }
}

Future<void> setThemeMode(ThemeMode mode) async {
  themeNotifier.value = mode;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', mode.name);
  } catch (_) {}
}

ThemeData buildTheme(Brightness brightness) {
  final scheme =
      ColorScheme.fromSeed(seedColor: kBrandRed, brightness: brightness);
  final isLight = brightness == Brightness.light;
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    appBarTheme: AppBarTheme(
      backgroundColor: isLight ? kBrandRed : scheme.surface,
      foregroundColor: isLight ? Colors.white : scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Rabim mojstra',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: mode,
          home: const AuthGate(),
        );
      },
    );
  }
}

// Če je uporabnik prijavljen -> domači zaslon, sicer prijava.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return HomeScreen(uid: snapshot.data!.uid);
        }
        return const AuthScreen();
      },
    );
  }
}

// ============================================================
// PRIJAVA / REGISTRACIJA
// ============================================================

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _company = TextEditingController();
  final _description = TextEditingController();

  bool _isLogin = true;
  bool _loading = false;
  bool _hidePassword = true;
  String _role = 'customer';
  String _businessType = 'sp';
  final Set<String> _selectedCategories = {};

  @override
  void dispose() {
    for (final c in [_email, _password, _name, _phone, _city, _company, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  String _authError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Neveljaven e-poštni naslov.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Napačen e-poštni naslov ali geslo.';
      case 'email-already-in-use':
        return 'Ta e-poštni naslov je že registriran.';
      case 'weak-password':
        return 'Geslo je prešibko (vsaj 6 znakov).';
      case 'network-request-failed':
        return 'Ni internetne povezave.';
      default:
        return 'Napaka: ${e.message ?? e.code}';
    }
  }

  Future<void> _forgotPassword() async {
    final controller = TextEditingController(text: _email.text.trim());
    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pozabljeno geslo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'Vnesi e-pošto svojega računa. Poslali ti bomo povezavo za nastavitev novega gesla.'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                  labelText: 'E-pošta', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Prekliči')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Pošlji povezavo'),
          ),
        ],
      ),
    );
    if (email == null || !mounted) return;

    if (email.isEmpty || !email.contains('@')) {
      _showMessage('Vnesi veljaven e-poštni naslov.');
      return;
    }

    const sentMessage =
        'Če račun s tem naslovom obstaja, smo poslali povezavo za spremembo gesla. Preveri tudi mapo z neželeno pošto.';
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) _showMessage(sentMessage);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      // Ne razkrijemo, ali račun obstaja.
      _showMessage(e.code == 'user-not-found' ? sentMessage : _authError(e));
    } catch (e) {
      if (mounted) _showMessage('Prišlo je do napake: $e');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isLogin && _role == 'provider' && _selectedCategories.isEmpty) {
      _showMessage('Izberi vsaj eno kategorijo storitev.');
      return;
    }

    setState(() => _loading = true);
    final auth = FirebaseAuth.instance;
    final db = FirebaseFirestore.instance;

    try {
      if (_isLogin) {
        await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      } else {
        final cred = await auth.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        final uid = cred.user!.uid;

        final user = UserModel(
          id: uid,
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          role: _role,
          city: _city.text.trim(),
          createdAt: DateTime.now(),
        );

        final batch = db.batch();
        batch.set(db.collection('users').doc(uid), user.toMap());

        if (_role == 'provider') {
          final provider = ProviderModel(
            id: uid,
            companyName: _company.text.trim(),
            businessType: _businessType,
            categories: _selectedCategories.toList(),
            description: _description.text.trim(),
            city: _city.text.trim(),
            createdAt: DateTime.now(),
          );
          batch.set(db.collection('providers').doc(uid), provider.toMap());
        }
        await batch.commit();
      }
      // AuthGate nas samodejno preusmeri na domači zaslon.
    } on FirebaseAuthException catch (e) {
      _showMessage(_authError(e));
    } catch (e) {
      _showMessage('Prišlo je do napake: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'To polje je obvezno' : null;

  @override
  Widget build(BuildContext context) {
    final isRegister = !_isLogin;
    final isProvider = isRegister && _role == 'provider';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.handyman,
                        size: 64, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 8),
                    Text('Rabim mojstra',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text(
                      _isLogin ? 'Prijava v račun' : 'Ustvari nov račun',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),

                    // Izbira vloge (samo pri registraciji)
                    if (isRegister) ...[
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                              value: 'customer',
                              icon: Icon(Icons.person),
                              label: Text('Stranka')),
                          ButtonSegment(
                              value: 'provider',
                              icon: Icon(Icons.business_center),
                              label: Text('Izvajalec')),
                        ],
                        selected: {_role},
                        onSelectionChanged: (s) =>
                            setState(() => _role = s.first),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                            labelText: 'Ime in priimek',
                            border: OutlineInputBorder()),
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                    ],

                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(
                          labelText: 'E-pošta', border: OutlineInputBorder()),
                      validator: (v) =>
                          (v == null || !v.contains('@')) ? 'Vnesi veljaven e-poštni naslov' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: _hidePassword,
                      decoration: InputDecoration(
                        labelText: 'Geslo',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(_hidePassword
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Geslo mora imeti vsaj 6 znakov'
                          : null,
                    ),

                    if (_isLogin)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _loading ? null : _forgotPassword,
                          child: const Text('Pozabljeno geslo?'),
                        ),
                      ),

                    if (isRegister) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                            labelText: 'Telefon',
                            border: OutlineInputBorder()),
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _city,
                        decoration: const InputDecoration(
                            labelText: 'Kraj', border: OutlineInputBorder()),
                        validator: _required,
                      ),
                    ],

                    // Dodatna polja za izvajalce
                    if (isProvider) ...[
                      const SizedBox(height: 20),
                      Text('Podatki o podjetju',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _company,
                        decoration: const InputDecoration(
                            labelText: 'Ime podjetja / s.p.',
                            border: OutlineInputBorder()),
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'sp', label: Text('s.p.')),
                          ButtonSegment(value: 'doo', label: Text('d.o.o.')),
                        ],
                        selected: {_businessType},
                        onSelectionChanged: (s) =>
                            setState(() => _businessType = s.first),
                      ),
                      const SizedBox(height: 12),
                      Text('Kategorije storitev',
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: kCategories.entries.map((e) {
                          final selected = _selectedCategories.contains(e.key);
                          return FilterChip(
                            label: Text(e.value),
                            selected: selected,
                            onSelected: (v) => setState(() {
                              v
                                  ? _selectedCategories.add(e.key)
                                  : _selectedCategories.remove(e.key);
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _description,
                        maxLines: 3,
                        decoration: const InputDecoration(
                            labelText: 'Kratek opis storitev',
                            border: OutlineInputBorder()),
                      ),
                    ],

                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : Text(_isLogin ? 'Prijava' : 'Registracija'),
                      ),
                    ),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => setState(() => _isLogin = !_isLogin),
                      child: Text(_isLogin
                          ? 'Nimaš računa? Registriraj se'
                          : 'Že imaš račun? Prijavi se'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// DOMAČI ZASLON
// ============================================================

const Map<String, IconData> kCategoryIcons = {
  'elektricar': Icons.electrical_services,
  'vodovodar': Icons.plumbing,
  'pleskar': Icons.format_paint,
  'mizar': Icons.carpenter,
  'gradbenik': Icons.construction,
  'zidar': Icons.foundation,
  'keramicar': Icons.grid_view,
  'parketar': Icons.layers,
  'krovec': Icons.roofing,
  'ogrevanje': Icons.ac_unit,
  'vrtnar': Icons.yard,
  'cistilec': Icons.cleaning_services,
  'selitve': Icons.local_shipping,
  'kljucavnicar': Icons.key,
  'servis': Icons.home_repair_service,
};

List<Widget> _logoutAction() => [
      Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.account_circle),
          tooltip: 'Moj profil',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          ),
        ),
      ),
      IconButton(
        icon: const Icon(Icons.logout),
        tooltip: 'Odjava',
        onPressed: () => FirebaseAuth.instance.signOut(),
      ),
    ];

// Glede na vlogo pokaže domači zaslon stranke ali izvajalca.
class HomeScreen extends StatelessWidget {
  final String uid;
  const HomeScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      // Stream (ne Future), da počaka na zapis dokumenta po registraciji.
      stream:
          FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final user = UserModel.fromMap(
            uid, snapshot.data!.data() as Map<String, dynamic>);
        return user.role == 'provider'
            ? ProviderHome(user: user)
            : CustomerHome(user: user);
      },
    );
  }
}

// ---------- STRANKA ----------

class CustomerHome extends StatefulWidget {
  final UserModel user;
  const CustomerHome({super.key, required this.user});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openList({String? category, String query = ''}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProviderListScreen(category: category, initialQuery: query),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstName = widget.user.name.split(' ').first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rabim mojstra'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt),
            tooltip: 'Moja povpraševanja',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyRequestsScreen()),
            ),
          ),
          ..._logoutAction(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Novo povpraševanje'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NewRequestScreen()),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Text('Pozdravljen, $firstName!',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          const Text('Kakšnega mojstra potrebuješ?'),
          const SizedBox(height: 16),
          TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: (v) => _openList(query: v),
            decoration: InputDecoration(
              hintText: 'Išči po imenu, kategoriji ali kraju',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
          ),
          const SizedBox(height: 24),
          Text('Kategorije', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.6,
            children: kCategories.entries.map((e) {
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openList(category: e.key),
                child: Ink(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(kCategoryIcons[e.key],
                          size: 36,
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer),
                      const SizedBox(height: 8),
                      Text(e.value,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text('Sponzorirani izvajalci',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('providers')
                .where('isSponsored', isEqualTo: true)
                .snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = snap.data!.docs
                  .map((d) => ProviderModel.fromMap(d.id, d.data()))
                  .toList();
              if (list.isEmpty) {
                return const Text('Trenutno ni sponzoriranih izvajalcev.');
              }
              return Column(
                children: list.map((p) => ProviderCard(provider: p)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------- IZVAJALEC ----------

class ProviderHome extends StatelessWidget {
  final UserModel user;
  const ProviderHome({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('providers')
          .doc(user.id)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (!snap.data!.exists) {
          return Scaffold(
            appBar: AppBar(
                title: const Text('Rabim mojstra'), actions: _logoutAction()),
            body: const Center(child: Text('Profil izvajalca ni najden.')),
          );
        }
        final provider = ProviderModel.fromMap(user.id, snap.data!.data()!);
        final light = Theme.of(context).brightness == Brightness.light;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text(provider.companyName),
              actions: _logoutAction(),
              bottom: TabBar(
                labelColor: light ? Colors.white : null,
                unselectedLabelColor: light ? Colors.white70 : null,
                indicatorColor: light ? Colors.white : null,
                tabs: [
                  Tab(icon: Icon(Icons.inbox), text: 'Povpraševanja'),
                  Tab(icon: Icon(Icons.request_quote), text: 'Ponudbe'),
                  Tab(icon: Icon(Icons.handyman), text: 'Dela'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                IncomingRequestsTab(provider: provider),
                MyOffersTab(providerId: provider.id),
                JobsTab(providerId: provider.id),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Povpraševanja, ki ustrezajo izvajalcu (njegove kategorije ali poslana direktno njemu).
class IncomingRequestsTab extends StatelessWidget {
  final ProviderModel provider;
  const IncomingRequestsTab({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('requests')
          .where('status', isEqualTo: 'open')
          .snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('Napaka: ${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data!.docs
            .map((d) => RequestModel.fromMap(d.id, d.data()))
            .where((r) =>
                r.targetProviderId == provider.id ||
                (r.targetProviderId == null &&
                    provider.categories.contains(r.category)))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (list.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Trenutno ni novih povpraševanj za tvoje kategorije.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final r = list[i];
            return Card(
              child: ListTile(
                leading: Icon(kCategoryIcons[r.category] ?? Icons.build),
                title: Text(r.title),
                subtitle: Text(
                    '${kCategories[r.category] ?? r.category} • ${r.city} • ${fmtDate(r.createdAt)}'
                    '${r.targetProviderId == provider.id ? "\nPoslano direktno tebi" : ""}'),
                isThreeLine: r.targetProviderId == provider.id,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        SendOfferScreen(request: r, providerId: provider.id),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class MyOffersTab extends StatelessWidget {
  final String providerId;
  const MyOffersTab({super.key, required this.providerId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('offers')
          .where('providerId', isEqualTo: providerId)
          .snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('Napaka: ${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data!.docs
            .map((d) => OfferModel.fromMap(d.id, d.data()))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (list.isEmpty) {
          return const Center(child: Text('Še nisi poslal nobene ponudbe.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final o = list[i];
            return Card(
              child: ListTile(
                title: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  future: FirebaseFirestore.instance
                      .collection('requests')
                      .doc(o.requestId)
                      .get(),
                  builder: (_, s) => Text(
                      (s.data?.data()?['title'] as String?) ?? 'Povpraševanje'),
                ),
                subtitle: Text(
                    '${o.price.toStringAsFixed(2)} € • ${o.estimatedDays} dni\n${fmtDate(o.createdAt)}'),
                isThreeLine: true,
                trailing: StatusChip(o.status),
              ),
            );
          },
        );
      },
    );
  }
}

// ============================================================
// SEZNAM IZVAJALCEV IN PODROBNOSTI
// ============================================================

class ProviderCard extends StatelessWidget {
  final ProviderModel provider;
  const ProviderCard({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final cats = provider.categories.map((c) => kCategories[c] ?? c).join(', ');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(provider.companyName.isNotEmpty
              ? provider.companyName[0].toUpperCase()
              : '?'),
        ),
        title: Row(
          children: [
            Flexible(child: Text(provider.companyName)),
            if (provider.isSponsored) ...[
              const SizedBox(width: 6),
              const Icon(Icons.star, size: 16, color: Colors.amber),
            ],
          ],
        ),
        subtitle: Text('$cats\n${provider.city}'),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.star, size: 16, color: Colors.amber),
              Text(provider.reviewCount == 0
                  ? ' /'
                  : ' ${provider.avgRating.toStringAsFixed(1)}'),
            ]),
            Text('(${provider.reviewCount})',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ProviderDetailScreen(provider: provider)),
        ),
      ),
    );
  }
}

class ProviderListScreen extends StatefulWidget {
  final String? category;
  final String initialQuery;
  const ProviderListScreen({super.key, this.category, this.initialQuery = ''});

  @override
  State<ProviderListScreen> createState() => _ProviderListScreenState();
}

class _ProviderListScreenState extends State<ProviderListScreen> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(ProviderModel p, String q) {
    if (q.isEmpty) return true;
    final haystack = [
      p.companyName,
      p.city,
      p.description,
      ...p.categories.map((c) => kCategories[c] ?? c),
    ].join(' ').toLowerCase();
    return haystack.contains(q.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    Query<Map<String, dynamic>> query =
        FirebaseFirestore.instance.collection('providers');
    if (widget.category != null) {
      query = query.where('categories', arrayContains: widget.category);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category == null
            ? 'Izvajalci'
            : kCategories[widget.category] ?? 'Izvajalci'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Išči...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: query.snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Napaka: ${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = snap.data!.docs
                    .map((d) => ProviderModel.fromMap(d.id, d.data()))
                    .where((p) => _matches(p, _search.text.trim()))
                    .toList()
                  ..sort((a, b) {
                    if (a.isSponsored != b.isSponsored) {
                      return a.isSponsored ? -1 : 1;
                    }
                    return b.avgRating.compareTo(a.avgRating);
                  });

                if (list.isEmpty) {
                  return const Center(child: Text('Ni najdenih izvajalcev.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: list.length,
                  itemBuilder: (_, i) => ProviderCard(provider: list[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ProviderDetailScreen extends StatelessWidget {
  final ProviderModel provider;
  const ProviderDetailScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(provider.companyName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(provider.companyName,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(provider.businessType == 'doo' ? 'd.o.o.' : 's.p.'),
          const SizedBox(height: 12),
          Row(children: [
            const Icon(Icons.star, color: Colors.amber),
            const SizedBox(width: 4),
            Text(provider.reviewCount == 0
                ? 'Še brez ocen'
                : '${provider.avgRating.toStringAsFixed(1)} (${provider.reviewCount} ocen)'),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.place, size: 20),
            const SizedBox(width: 4),
            Text(provider.city),
          ]),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: provider.categories
                .map((c) => Chip(label: Text(kCategories[c] ?? c)))
                .toList(),
          ),
          const SizedBox(height: 16),
          Text('O podjetju', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(provider.description.isEmpty
              ? 'Izvajalec še ni dodal opisa.'
              : provider.description),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.send),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Oddaj povpraševanje'),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NewRequestScreen(
                  initialCategory: provider.categories.isNotEmpty
                      ? provider.categories.first
                      : null,
                  targetProviderId: provider.id,
                  targetProviderName: provider.companyName,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Naši izdelki',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ImageGallery(
              refId: provider.id, emptyText: 'Izvajalec še ni dodal slik.'),
          const SizedBox(height: 24),
          Text('Ocene', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ProviderReviewsList(providerId: provider.id),
        ],
      ),
    );
  }
}

// ============================================================
// POMOŽNI WIDGETI
// ============================================================

String fmtDate(DateTime d) => '${d.day}.${d.month}.${d.year}';

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  static const Map<String, String> _labels = {
    'open': 'Odprto',
    'accepted': 'Sprejeto',
    'completed': 'Delo končano',
    'closed': 'Zaključeno',
    'pending': 'Čaka na odgovor',
    'rejected': 'Zavrnjeno',
  };
  static const Map<String, Color> _colors = {
    'open': Colors.blue,
    'accepted': Colors.green,
    'completed': Colors.teal,
    'closed': Colors.grey,
    'pending': Colors.orange,
    'rejected': Colors.red,
  };

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(_labels[status] ?? status,
          style: const TextStyle(color: Colors.white, fontSize: 12)),
      backgroundColor: _colors[status] ?? Colors.grey,
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
    );
  }
}

class ProviderName extends StatelessWidget {
  final String providerId;
  final TextStyle? style;
  const ProviderName({super.key, required this.providerId, this.style});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection('providers')
          .doc(providerId)
          .get(),
      builder: (_, s) => Text(
        (s.data?.data()?['companyName'] as String?) ?? '...',
        style: style,
      ),
    );
  }
}

// ============================================================
// ODDAJA POVPRAŠEVANJA (STRANKA)
// ============================================================

class NewRequestScreen extends StatefulWidget {
  final String? initialCategory;
  final String? targetProviderId;
  final String? targetProviderName;
  const NewRequestScreen({
    super.key,
    this.initialCategory,
    this.targetProviderId,
    this.targetProviderName,
  });

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _city = TextEditingController();
  final _budget = TextEditingController();
  String? _category;
  bool _loading = false;
  final List<String> _images = []; // slike kot base64

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    // Predizpolni kraj iz profila uporabnika.
    final uid = FirebaseAuth.instance.currentUser!.uid;
    FirebaseFirestore.instance.collection('users').doc(uid).get().then((d) {
      if (mounted && _city.text.isEmpty) {
        _city.text = (d.data()?['city'] as String?) ?? '';
      }
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _city.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _addImages() async {
    final picked = await pickImages(context, max: 4 - _images.length);
    if (picked.isNotEmpty) setState(() => _images.addAll(picked));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_category == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Izberi kategorijo storitve.')));
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _loading = true);

    try {
      final budgetText = _budget.text.trim().replaceAll(',', '.');
      final request = RequestModel(
        id: '',
        customerId: FirebaseAuth.instance.currentUser!.uid,
        category: _category!,
        title: _title.text.trim(),
        description: _description.text.trim(),
        city: _city.text.trim(),
        budget: budgetText.isEmpty ? null : double.tryParse(budgetText),
        targetProviderId: widget.targetProviderId,
        createdAt: DateTime.now(),
      );
      final db = FirebaseFirestore.instance;
      final reqRef = db.collection('requests').doc();
      final batch = db.batch();
      batch.set(reqRef, request.toMap());
      for (final img in _images) {
        batch.set(db.collection('images').doc(), {
          'ownerId': request.customerId,
          'type': 'request',
          'refId': reqRef.id,
          'data': img,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      navigator.pop();
      messenger.showSnackBar(
          const SnackBar(content: Text('Povpraševanje je bilo oddano.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Napaka: $e')));
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'To polje je obvezno' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo povpraševanje')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.targetProviderName != null)
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.send),
                    title: Text('Pošlješ: ${widget.targetProviderName}'),
                    subtitle:
                        const Text('Povpraševanje bo poslano samo temu izvajalcu.'),
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                      'Povpraševanje bodo videli vsi izvajalci izbrane kategorije.'),
                ),
              const SizedBox(height: 8),
              Text('Kategorija', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: kCategories.entries
                    .map((e) => ChoiceChip(
                          label: Text(e.value),
                          selected: _category == e.key,
                          onSelected: (_) =>
                              setState(() => _category = e.key),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                    labelText: 'Naslov (npr. Menjava električne napeljave)',
                    border: OutlineInputBorder()),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                maxLines: 5,
                decoration: const InputDecoration(
                    labelText: 'Opis dela',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder()),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _city,
                decoration: const InputDecoration(
                    labelText: 'Kraj izvedbe', border: OutlineInputBorder()),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _budget,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Okvirni proračun v € (neobvezno)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              Text('Slike in ideje (neobvezno, do 4)',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              const Text(
                  'Dodaj sliko trenutnega stanja ali primere, kako bi si želel imeti.'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _images.length; i++)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(base64Decode(_images[i]),
                              width: 90,
                              height: 90,
                              fit: BoxFit.cover,
                              cacheWidth: 270),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: InkWell(
                            onTap: () => setState(() => _images.removeAt(i)),
                            child: const CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (_images.length < 4)
                    InkWell(
                      onTap: _addImages,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: Theme.of(context).colorScheme.outline),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.add_a_photo),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Oddaj povpraševanje'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MOJA POVPRAŠEVANJA IN PREJETE PONUDBE (STRANKA)
// ============================================================

class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Moja povpraševanja')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('requests')
            .where('customerId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Napaka: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!.docs
              .map((d) => RequestModel.fromMap(d.id, d.data()))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          if (list.isEmpty) {
            return const Center(
                child: Text('Še nisi oddal nobenega povpraševanja.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final r = list[i];
              return Card(
                child: ListTile(
                  leading: Icon(kCategoryIcons[r.category] ?? Icons.build),
                  title: Text(r.title),
                  subtitle: Text(
                      '${kCategories[r.category] ?? r.category} • ${fmtDate(r.createdAt)}'),
                  trailing: StatusChip(r.status),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => RequestDetailScreen(requestId: r.id)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class RequestDetailScreen extends StatelessWidget {
  final String requestId;
  const RequestDetailScreen({super.key, required this.requestId});

  Future<void> _accept(BuildContext context, RequestModel r, OfferModel chosen,
      List<OfferModel> all) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sprejmi ponudbo?'),
        content: Text(
            'Sprejmeš ponudbo za ${chosen.price.toStringAsFixed(2)} €. Ostale ponudbe bodo zavrnjene.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Prekliči')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sprejmi')),
        ],
      ),
    );
    if (ok != true) return;

    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      batch.update(db.collection('requests').doc(r.id),
          {'status': 'accepted', 'acceptedOfferId': chosen.id});
      for (final o in all) {
        batch.update(db.collection('offers').doc(o.id),
            {'status': o.id == chosen.id ? 'accepted' : 'rejected'});
      }
      await batch.commit();
      messenger.showSnackBar(
          const SnackBar(content: Text('Ponudba je bila sprejeta.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Napaka: $e')));
    }
  }

  // Zaključi delo in shrani oceno. Povprečje izvajalca se posodobi v transakciji.
  Future<void> _finishAndReview(BuildContext context, RequestModel r) async {
    final messenger = ScaffoldMessenger.of(context);
    final input = await showDialog<ReviewInput>(
      context: context,
      builder: (_) => const ReviewDialog(),
    );
    if (input == null) return;

    try {
      final db = FirebaseFirestore.instance;
      if (r.acceptedOfferId == null) throw 'Sprejete ponudbe ni mogoče najti.';
      final offerDoc =
          await db.collection('offers').doc(r.acceptedOfferId!).get();
      final providerId = offerDoc.data()?['providerId'] as String?;
      if (providerId == null) throw 'Izvajalca ni mogoče določiti.';

      final review = ReviewModel(
        id: r.id,
        providerId: providerId,
        customerId: r.customerId,
        requestId: r.id,
        rating: input.rating,
        comment: input.comment,
        createdAt: DateTime.now(),
      );

      await db.runTransaction((tx) async {
        final providerRef = db.collection('providers').doc(providerId);
        final snap = await tx.get(providerRef); // branje pred pisanjem
        final data = snap.data() ?? {};
        final count = (data['reviewCount'] ?? 0).toInt() as int;
        final avg = (data['avgRating'] ?? 0).toDouble() as double;
        final newCount = count + 1;
        final newAvg = (avg * count + input.rating) / newCount;

        tx.update(providerRef, {'reviewCount': newCount, 'avgRating': newAvg});
        tx.set(db.collection('reviews').doc(r.id), review.toMap());
        tx.update(db.collection('requests').doc(r.id), {'status': 'closed'});
      });

      messenger.showSnackBar(
          const SnackBar(content: Text('Hvala za oceno!')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Napaka: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Povpraševanje')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: db.collection('requests').doc(requestId).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData || !snap.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }
          final r = RequestModel.fromMap(requestId, snap.data!.data()!);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(r.title,
                        style: Theme.of(context).textTheme.headlineSmall),
                  ),
                  StatusChip(r.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                  '${kCategories[r.category] ?? r.category} • ${r.city} • ${fmtDate(r.createdAt)}'),
              if (r.budget != null)
                Text('Okvirni proračun: ${r.budget!.toStringAsFixed(0)} €'),
              if (r.targetProviderId != null)
                Row(children: [
                  const Text('Poslano izvajalcu: '),
                  ProviderName(
                      providerId: r.targetProviderId!,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ]),
              const SizedBox(height: 12),
              Text(r.description),
              const SizedBox(height: 12),
              ImageGallery(refId: r.id, title: 'Slike'),
              if (r.status == 'accepted') ...[
                const SizedBox(height: 16),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.hourglass_top),
                    title: Text('Ponudba je sprejeta.'),
                    subtitle: Text(
                        'Ko izvajalec označi delo kot končano, ga boš lahko ocenil.'),
                  ),
                ),
              ],
              if (r.status == 'completed') ...[
                const SizedBox(height: 16),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.task_alt, color: Colors.green),
                    title: Text('Izvajalec je označil delo kot končano.'),
                    subtitle:
                        Text('Oceni izvajalca, da zaključiš povpraševanje.'),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  icon: const Icon(Icons.star),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Oceni izvajalca'),
                  ),
                  onPressed: () => _finishAndReview(context, r),
                ),
              ],
              if (r.status == 'closed') ...[
                const SizedBox(height: 16),
                MyReviewCard(requestId: r.id),
              ],
              const Divider(height: 32),
              Text('Prejete ponudbe',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: db
                    .collection('offers')
                    .where('requestId', isEqualTo: requestId)
                    .where('customerId',
                        isEqualTo: FirebaseAuth.instance.currentUser!.uid)
                    .snapshots(),
                builder: (context, offerSnap) {
                  if (offerSnap.hasError) {
                    return Text('Napaka: ${offerSnap.error}');
                  }
                  if (!offerSnap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final offers = offerSnap.data!.docs
                      .map((d) => OfferModel.fromMap(d.id, d.data()))
                      .toList()
                    ..sort((a, b) => a.price.compareTo(b.price));

                  if (offers.isEmpty) {
                    return const Text('Ponudb še ni. Izvajalci bodo kmalu odgovorili.');
                  }
                  return Column(
                    children: offers.map((o) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: ProviderName(
                                      providerId: o.providerId,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    ),
                                  ),
                                  StatusChip(o.status),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('${o.price.toStringAsFixed(2)} €',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall),
                              Text('Predviden čas: ${o.estimatedDays} dni'),
                              if (o.message.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(o.message),
                              ],
                              if (r.status == 'open' &&
                                  o.status == 'pending') ...[
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: FilledButton(
                                    onPressed: () =>
                                        _accept(context, r, o, offers),
                                    child: const Text('Sprejmi ponudbo'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

// ============================================================
// POŠILJANJE PONUDBE (IZVAJALEC)
// ============================================================

class SendOfferScreen extends StatefulWidget {
  final RequestModel request;
  final String providerId;
  const SendOfferScreen(
      {super.key, required this.request, required this.providerId});

  @override
  State<SendOfferScreen> createState() => _SendOfferScreenState();
}

class _SendOfferScreenState extends State<SendOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _price = TextEditingController();
  final _days = TextEditingController();
  final _message = TextEditingController();
  bool _checking = true;
  bool _alreadySent = false;
  bool _loading = false;

  // Ena ponudba na izvajalca za posamezno povpraševanje.
  String get _offerId => '${widget.request.id}_${widget.providerId}';

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance.collection('offers').doc(_offerId).get().then((d) {
      if (mounted) {
        setState(() {
          _alreadySent = d.exists;
          _checking = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _price.dispose();
    _days.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _loading = true);

    try {
      final offer = OfferModel(
        id: _offerId,
        requestId: widget.request.id,
        providerId: widget.providerId,
        customerId: widget.request.customerId,
        price: double.parse(_price.text.trim().replaceAll(',', '.')),
        message: _message.text.trim(),
        estimatedDays: int.parse(_days.text.trim()),
        createdAt: DateTime.now(),
      );
      await FirebaseFirestore.instance
          .collection('offers')
          .doc(_offerId)
          .set(offer.toMap());

      navigator.pop();
      messenger
          .showSnackBar(const SnackBar(content: Text('Ponudba je poslana.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Napaka: $e')));
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    return Scaffold(
      appBar: AppBar(title: const Text('Povpraševanje')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(r.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
              '${kCategories[r.category] ?? r.category} • ${r.city} • ${fmtDate(r.createdAt)}'),
          if (r.budget != null)
            Text('Okvirni proračun: ${r.budget!.toStringAsFixed(0)} €'),
          const SizedBox(height: 12),
          Text(r.description),
          const SizedBox(height: 12),
          ImageGallery(refId: r.id, title: 'Slike stranke'),
          const Divider(height: 32),
          if (_checking)
            const Center(child: CircularProgressIndicator())
          else if (_alreadySent)
            const Card(
              child: ListTile(
                leading: Icon(Icons.check_circle, color: Colors.green),
                title: Text('Ponudbo si že poslal.'),
                subtitle: Text('Status vidiš v zavihku "Moje ponudbe".'),
              ),
            )
          else
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Tvoja ponudba',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _price,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Cena v €', border: OutlineInputBorder()),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                      return (n == null || n <= 0) ? 'Vnesi veljavno ceno' : null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _days,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Predviden čas izvedbe (dni)',
                        border: OutlineInputBorder()),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return (n == null || n <= 0) ? 'Vnesi število dni' : null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _message,
                    maxLines: 4,
                    decoration: const InputDecoration(
                        labelText: 'Sporočilo stranki',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _loading ? null : _submit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Pošlji ponudbo'),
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

// ============================================================
// OCENE
// ============================================================

class StarRow extends StatelessWidget {
  final int rating;
  final double size;
  const StarRow(this.rating, {super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(i < rating ? Icons.star : Icons.star_border,
            color: Colors.amber, size: size),
      ),
    );
  }
}

class UserName extends StatelessWidget {
  final String userId;
  final TextStyle? style;
  const UserName({super.key, required this.userId, this.style});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
      builder: (_, s) => Text(
        (s.data?.data()?['name'] as String?) ?? '...',
        style: style,
      ),
    );
  }
}

class ReviewInput {
  final int rating;
  final String comment;
  ReviewInput(this.rating, this.comment);
}

class ReviewDialog extends StatefulWidget {
  const ReviewDialog({super.key});

  @override
  State<ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<ReviewDialog> {
  int _rating = 5;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Oceni izvajalca'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => IconButton(
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints.tightFor(width: 40, height: 40),
                  icon: Icon(i < _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber, size: 32),
                  onPressed: () => setState(() => _rating = i + 1),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _comment,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Komentar (neobvezno)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Prekliči')),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, ReviewInput(_rating, _comment.text.trim())),
          child: const Text('Oddaj oceno'),
        ),
      ],
    );
  }
}

// Ocena, ki jo je stranka že oddala za to povpraševanje.
class MyReviewCard extends StatelessWidget {
  final String requestId;
  const MyReviewCard({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('reviews')
          .doc(requestId)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData || !snap.data!.exists) {
          return const Card(
            child: ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Delo je zaključeno.'),
            ),
          );
        }
        final rv = ReviewModel.fromMap(requestId, snap.data!.data()!);
        return Card(
          child: ListTile(
            leading: const Icon(Icons.check_circle, color: Colors.green),
            title: const Text('Delo je zaključeno. Tvoja ocena:'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StarRow(rv.rating),
                if (rv.comment.isNotEmpty) Text(rv.comment),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Seznam vseh ocen izvajalca (na strani s podrobnostmi).
class ProviderReviewsList extends StatelessWidget {
  final String providerId;
  const ProviderReviewsList({super.key, required this.providerId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('reviews')
          .where('providerId', isEqualTo: providerId)
          .snapshots(),
      builder: (context, snap) {
        if (snap.hasError) return Text('Napaka: ${snap.error}');
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data!.docs
            .map((d) => ReviewModel.fromMap(d.id, d.data()))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (list.isEmpty) return const Text('Izvajalec še nima ocen.');

        return Column(
          children: list
              .map((rv) => Card(
                    child: ListTile(
                      title: Row(
                        children: [
                          Expanded(
                            child: UserName(
                              userId: rv.customerId,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text(fmtDate(rv.createdAt),
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StarRow(rv.rating),
                          if (rv.comment.isNotEmpty) Text(rv.comment),
                        ],
                      ),
                    ),
                  ))
              .toList(),
        );
      },
    );
  }
}

// ============================================================
// PROFIL (STRANKA IN IZVAJALEC)
// ============================================================

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _company = TextEditingController();
  final _description = TextEditingController();
  final _regions = TextEditingController();

  String _email = '';
  String _role = 'customer';
  String _businessType = 'sp';
  final Set<String> _categories = {};
  bool _loading = true;
  bool _saving = false;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _city, _company, _description, _regions]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final db = FirebaseFirestore.instance;
      final u = (await db.collection('users').doc(_uid).get()).data() ?? {};
      _name.text = u['name'] ?? '';
      _phone.text = u['phone'] ?? '';
      _city.text = u['city'] ?? '';
      _email = u['email'] ?? (FirebaseAuth.instance.currentUser?.email ?? '');
      _role = u['role'] ?? 'customer';

      if (_role == 'provider') {
        final p =
            (await db.collection('providers').doc(_uid).get()).data() ?? {};
        _company.text = p['companyName'] ?? '';
        _description.text = p['description'] ?? '';
        _businessType = p['businessType'] ?? 'sp';
        _categories.addAll(List<String>.from(p['categories'] ?? []));
        _regions.text = List<String>.from(p['regions'] ?? []).join(', ');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Napaka pri nalaganju: $e')));
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    if (_role == 'provider' && _categories.isEmpty) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Izberi vsaj eno kategorijo.')));
      return;
    }

    setState(() => _saving = true);
    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      batch.update(db.collection('users').doc(_uid), {
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'city': _city.text.trim(),
      });
      if (_role == 'provider') {
        batch.update(db.collection('providers').doc(_uid), {
          'companyName': _company.text.trim(),
          'businessType': _businessType,
          'categories': _categories.toList(),
          'description': _description.text.trim(),
          'city': _city.text.trim(),
          'regions': _regions.text
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList(),
        });
      }
      await batch.commit();
      messenger
          .showSnackBar(const SnackBar(content: Text('Profil je shranjen.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Napaka: $e')));
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _addPortfolio() async {
    final messenger = ScaffoldMessenger.of(context);
    final picked = await pickImages(context, max: 6);
    if (picked.isEmpty) return;
    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      for (final img in picked) {
        batch.set(db.collection('images').doc(), {
          'ownerId': _uid,
          'type': 'portfolio',
          'refId': _uid,
          'data': img,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      messenger.showSnackBar(
          const SnackBar(content: Text('Slike so dodane.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Napaka: $e')));
    }
  }

  Future<void> _resetPassword() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _email);
      messenger.showSnackBar(SnackBar(
          content: Text('Povezava za spremembo gesla je poslana na $_email.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Napaka: $e')));
    }
  }

  void _logout() {
    // Zapri profil, nato odjavi (AuthGate pokaže prijavo).
    Navigator.of(context).popUntil((r) => r.isFirst);
    FirebaseAuth.instance.signOut();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'To polje je obvezno' : null;

  @override
  Widget build(BuildContext context) {
    final isProvider = _role == 'provider';

    return Scaffold(
      appBar: AppBar(title: const Text('Moj profil')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 36,
                        child: Icon(
                            isProvider ? Icons.business_center : Icons.person,
                            size: 36),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_email,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge),
                    Text(isProvider ? 'Izvajalec' : 'Stranka',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 24),
                    Text('Osebni podatki',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(
                          labelText: 'Ime in priimek',
                          border: OutlineInputBorder()),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                          labelText: 'Telefon', border: OutlineInputBorder()),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _city,
                      decoration: const InputDecoration(
                          labelText: 'Kraj', border: OutlineInputBorder()),
                      validator: _required,
                    ),
                    if (isProvider) ...[
                      const SizedBox(height: 24),
                      Text('Podatki o podjetju',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _company,
                        decoration: const InputDecoration(
                            labelText: 'Ime podjetja / s.p.',
                            border: OutlineInputBorder()),
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'sp', label: Text('s.p.')),
                          ButtonSegment(value: 'doo', label: Text('d.o.o.')),
                        ],
                        selected: {_businessType},
                        onSelectionChanged: (s) =>
                            setState(() => _businessType = s.first),
                      ),
                      const SizedBox(height: 12),
                      Text('Kategorije storitev',
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: kCategories.entries.map((e) {
                          return FilterChip(
                            label: Text(e.value),
                            selected: _categories.contains(e.key),
                            onSelected: (v) => setState(() {
                              v
                                  ? _categories.add(e.key)
                                  : _categories.remove(e.key);
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _regions,
                        decoration: const InputDecoration(
                            labelText: 'Območja delovanja (ločeno z vejico)',
                            border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _description,
                        maxLines: 4,
                        decoration: const InputDecoration(
                            labelText: 'Opis storitev',
                            alignLabelWithHint: true,
                            border: OutlineInputBorder()),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      icon: const Icon(Icons.save),
                      onPressed: _saving ? null : _save,
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: _saving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Shrani spremembe'),
                      ),
                    ),
                    if (isProvider) ...[
                      const Divider(height: 40),
                      Row(
                        children: [
                          Expanded(
                            child: Text('Naši izdelki',
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                          TextButton.icon(
                            onPressed: _addPortfolio,
                            icon: const Icon(Icons.add_a_photo),
                            label: const Text('Dodaj'),
                          ),
                        ],
                      ),
                      const Text(
                          'Pokaži strankam, kaj si že naredil. Slike izbrišeš s križcem.'),
                      const SizedBox(height: 8),
                      ImageGallery(
                        refId: _uid,
                        editable: true,
                        emptyText: 'Še nisi dodal nobene slike.',
                      ),
                    ],
                    const Divider(height: 40),
                    Text('Videz',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: themeNotifier,
                      builder: (context, mode, _) => SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto),
                              label: Text('Sistem')),
                          ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode),
                              label: Text('Svetlo')),
                          ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode),
                              label: Text('Temno')),
                        ],
                        selected: {mode},
                        onSelectionChanged: (s) => setThemeMode(s.first),
                      ),
                    ),
                    const Divider(height: 40),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.lock_reset),
                      label: const Text('Spremeni geslo (pošlji povezavo)'),
                      onPressed: _resetPassword,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('Odjava'),
                      onPressed: _logout,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}

// ============================================================
// SLIKE (shranjene stisnjene kot base64 v kolekciji "images")
// ============================================================

final ImagePicker _picker = ImagePicker();

// Izbira slik iz galerije ali kamere. Slike se pomanjšajo in stisnejo,
// da jih lahko shranimo v Firestore dokument (omejitev 1 MB).
Future<List<String>> pickImages(BuildContext context, {int max = 4}) async {
  if (max <= 0) return [];
  final messenger = ScaffoldMessenger.of(context);

  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Izberi iz galerije'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: const Text('Poslikaj'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
        ],
      ),
    ),
  );
  if (source == null) return [];

  try {
    List<XFile> files;
    if (source == ImageSource.camera) {
      final f = await _picker.pickImage(
          source: source, maxWidth: 1024, maxHeight: 1024, imageQuality: 70);
      files = f == null ? [] : [f];
    } else {
      files = await _picker.pickMultiImage(
          maxWidth: 1024, maxHeight: 1024, imageQuality: 70);
    }

    final out = <String>[];
    var skipped = 0;
    for (final f in files.take(max)) {
      final bytes = await f.readAsBytes();
      if (bytes.length > 700 * 1024) {
        skipped++;
        continue;
      }
      out.add(base64Encode(bytes));
    }
    if (skipped > 0) {
      messenger.showSnackBar(
          SnackBar(content: Text('$skipped slik je prevelikih in jih nisem dodal.')));
    }
    return out;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Napaka pri izbiri slike: $e')));
    return [];
  }
}

void showImageViewer(BuildContext context, Uint8List bytes) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Stack(
          children: [
            Center(child: InteractiveViewer(child: Image.memory(bytes))),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// Mreža slik, ki pripadajo določenemu povpraševanju ali izvajalcu (refId).
class ImageGallery extends StatelessWidget {
  final String refId;
  final bool editable;
  final String? title;
  final String? emptyText;
  const ImageGallery({
    super.key,
    required this.refId,
    this.editable = false,
    this.title,
    this.emptyText,
  });

  Future<void> _confirmDelete(BuildContext context, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Izbrišem sliko?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Prekliči')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Izbriši')),
        ],
      ),
    );
    if (ok == true) {
      await FirebaseFirestore.instance.collection('images').doc(id).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('images')
          .where('refId', isEqualTo: refId)
          .snapshots(),
      builder: (context, snap) {
        if (snap.hasError) return Text('Napaka: ${snap.error}');
        if (!snap.hasData) return const SizedBox.shrink();

        final docs = snap.data!.docs.toList()
          ..sort((a, b) =>
              _dt(a.data()['createdAt']).compareTo(_dt(b.data()['createdAt'])));

        if (docs.isEmpty) {
          return emptyText == null ? const SizedBox.shrink() : Text(emptyText!);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title!, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
            ],
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: docs.length,
              itemBuilder: (_, i) {
                final d = docs[i];
                final bytes = base64Decode((d.data()['data'] as String?) ?? '');
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    GestureDetector(
                      onTap: () => showImageViewer(context, bytes),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(bytes,
                            fit: BoxFit.cover,
                            cacheWidth: 400,
                            gaplessPlayback: true),
                      ),
                    ),
                    if (editable)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: InkWell(
                          onTap: () => _confirmDelete(context, d.id),
                          child: const CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.close,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

// ============================================================
// SPREJETA DELA (IZVAJALEC)
// ============================================================

class JobsTab extends StatelessWidget {
  final String providerId;
  const JobsTab({super.key, required this.providerId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('offers')
          .where('providerId', isEqualTo: providerId)
          .snapshots(),
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Napaka: ${snap.error}'));
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data!.docs
            .map((d) => OfferModel.fromMap(d.id, d.data()))
            .where((o) => o.status == 'accepted')
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (list.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Še nimaš sprejetih del. Ko stranka sprejme tvojo ponudbo, se delo pojavi tukaj.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (_, i) => JobCard(offer: list[i]),
        );
      },
    );
  }
}

class JobCard extends StatelessWidget {
  final OfferModel offer;
  const JobCard({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('requests')
          .doc(offer.requestId)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData || !snap.data!.exists) {
          return const Card(child: ListTile(title: Text('Nalaganje...')));
        }
        final r = RequestModel.fromMap(offer.requestId, snap.data!.data()!);
        return Card(
          child: ListTile(
            leading: Icon(kCategoryIcons[r.category] ?? Icons.build),
            title: Text(r.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserName(userId: r.customerId),
                Text(
                    '${offer.price.toStringAsFixed(2)} € • ${offer.estimatedDays} dni'),
              ],
            ),
            isThreeLine: true,
            trailing: StatusChip(r.status),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ProviderJobScreen(requestId: r.id, offer: offer),
              ),
            ),
          ),
        );
      },
    );
  }
}

class ProviderJobScreen extends StatelessWidget {
  final String requestId;
  final OfferModel offer;
  const ProviderJobScreen(
      {super.key, required this.requestId, required this.offer});

  Future<void> _markDone(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Označim delo kot končano?'),
        content: const Text('Stranka bo nato lahko ocenila tvoje delo.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Prekliči')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Označi kot končano')),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('requests')
          .doc(requestId)
          .update({'status': 'completed'});
      messenger.showSnackBar(const SnackBar(
          content:
              Text('Delo je označeno kot končano. Stranka ga lahko zdaj oceni.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Napaka: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sprejeto delo')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('requests')
            .doc(requestId)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData || !snap.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }
          final r = RequestModel.fromMap(requestId, snap.data!.data()!);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(r.title,
                        style: Theme.of(context).textTheme.headlineSmall),
                  ),
                  StatusChip(r.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                  '${kCategories[r.category] ?? r.category} • ${r.city} • ${fmtDate(r.createdAt)}'),
              if (r.budget != null)
                Text('Okvirni proračun: ${r.budget!.toStringAsFixed(0)} €'),
              const SizedBox(height: 12),
              Text(r.description),
              const SizedBox(height: 12),
              ImageGallery(refId: r.id, title: 'Slike stranke'),
              const Divider(height: 32),
              Text('Dogovorjena ponudba',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.payments),
                  title: Text('${offer.price.toStringAsFixed(2)} €'),
                  subtitle: Text(
                      'Predviden čas: ${offer.estimatedDays} dni${offer.message.isEmpty ? "" : "\n${offer.message}"}'),
                  isThreeLine: offer.message.isNotEmpty,
                ),
              ),
              const SizedBox(height: 16),
              Text('Podatki stranke',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              CustomerContactCard(customerId: r.customerId),
              const SizedBox(height: 24),
              if (r.status == 'accepted')
                FilledButton.icon(
                  icon: const Icon(Icons.task_alt),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Označi delo kot končano'),
                  ),
                  onPressed: () => _markDone(context),
                ),
              if (r.status == 'completed')
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.hourglass_top),
                    title: Text('Delo je označeno kot končano.'),
                    subtitle: Text('Čakaš, da te stranka oceni.'),
                  ),
                ),
              if (r.status == 'closed') ReceivedReviewCard(requestId: r.id),
            ],
          );
        },
      ),
    );
  }
}

// Kontaktni podatki stranke, ki jih izvajalec vidi po sprejemu ponudbe.
class CustomerContactCard extends StatelessWidget {
  final String customerId;
  const CustomerContactCard({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future:
          FirebaseFirestore.instance.collection('users').doc(customerId).get(),
      builder: (context, snap) {
        if (snap.hasError) return Text('Napaka: ${snap.error}');
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final d = snap.data!.data() ?? {};
        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                _ContactRow(
                    icon: Icons.person,
                    label: 'Ime in priimek',
                    value: (d['name'] as String?) ?? ''),
                _ContactRow(
                    icon: Icons.phone,
                    label: 'Telefon',
                    value: (d['phone'] as String?) ?? '',
                    copyable: true),
                _ContactRow(
                    icon: Icons.email,
                    label: 'E-pošta',
                    value: (d['email'] as String?) ?? '',
                    copyable: true),
                _ContactRow(
                    icon: Icons.place,
                    label: 'Kraj',
                    value: (d['city'] as String?) ?? ''),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool copyable;
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(value.isEmpty ? '-' : value),
      subtitle: Text(label),
      trailing: copyable && value.isNotEmpty
          ? IconButton(
              icon: const Icon(Icons.copy),
              tooltip: 'Kopiraj',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Kopirano.')));
              },
            )
          : null,
    );
  }
}

// Ocena, ki jo je stranka oddala izvajalcu (prikaz pri izvajalcu).
class ReceivedReviewCard extends StatelessWidget {
  final String requestId;
  const ReceivedReviewCard({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('reviews')
          .doc(requestId)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData || !snap.data!.exists) {
          return const Card(
            child: ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Delo je zaključeno.'),
            ),
          );
        }
        final rv = ReviewModel.fromMap(requestId, snap.data!.data()!);
        return Card(
          child: ListTile(
            leading: const Icon(Icons.check_circle, color: Colors.green),
            title: const Text('Delo je zaključeno. Ocena stranke:'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StarRow(rv.rating),
                if (rv.comment.isNotEmpty) Text(rv.comment),
              ],
            ),
          ),
        );
      },
    );
  }
}