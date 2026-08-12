import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../data/provinces.dart';
import '../home/main_shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  int _step = 0;

  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _nceCtrl = TextEditingController();
  final _collineCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  String? _province;
  String? _commune;
  DateTime? _dateNaissance;
  bool _obscure = true;
  bool _acceptTerms = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _emailCtrl.dispose();
    _telCtrl.dispose();
    _nceCtrl.dispose();
    _collineCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0) {
      if (_nomCtrl.text.trim().isEmpty ||
          _prenomCtrl.text.trim().isEmpty ||
          _dateNaissance == null) {
        _showError('Veuillez remplir tous les champs');
        return;
      }
      if (DateTime.now().year - _dateNaissance!.year < 18) {
        _showError('Vous devez avoir au moins 18 ans');
        return;
      }
    } else if (_step == 1) {
      if (_province == null ||
          _commune == null ||
          _collineCtrl.text.trim().isEmpty ||
          _nceCtrl.text.trim().isEmpty) {
        _showError('Veuillez remplir tous les champs');
        return;
      }
    }
    if (_step < 2) {
      setState(() => _step++);
      _pageController.animateToPage(_step,
          duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    }
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
      _pageController.animateToPage(_step,
          duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      _showError('Veuillez accepter les conditions d\'utilisation');
      return;
    }
    if (_passwordCtrl.text != _confirmCtrl.text) {
      _showError('Les mots de passe ne correspondent pas');
      return;
    }

    final provider = context.read<AppProvider>();
    final ok = await provider.register(
      nom: _nomCtrl.text.trim(),
      prenom: _prenomCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      telephone: _telCtrl.text.trim(),
      numeroCarteElecteur: _nceCtrl.text.trim(),
      province: _province!,
      commune: _commune!,
      colline: _collineCtrl.text.trim(),
      dateNaissance: _dateNaissance!,
      password: _passwordCtrl.text,
    );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (_) => false,
      );
    } else {
      _showError(provider.error ?? 'Erreur d\'inscription');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.rouge,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 1, 1),
      firstDate: DateTime(1940),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.rouge,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) setState(() => _dateNaissance = date);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AppProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        backgroundColor: AppColors.rouge,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: _back,
        ),
        title: const Text('Inscription électeur'),
      ),
      body: Column(
        children: [
          // Stepper
          Container(
            color: AppColors.rouge,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Row(
              children: List.generate(3, (i) {
                final active = i <= _step;
                final labels = ['Identité', 'Localisation', 'Compte'];
                return Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          if (i > 0)
                            Expanded(
                              child: Container(
                                height: 3,
                                color: i <= _step
                                    ? Colors.white
                                    : Colors.white24,
                              ),
                            ),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: active ? Colors.white : Colors.white24,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: active && i < _step
                                  ? const Icon(Icons.check,
                                      size: 16, color: AppColors.rouge)
                                  : Text(
                                      '${i + 1}',
                                      style: TextStyle(
                                        color: active
                                            ? AppColors.rouge
                                            : Colors.white70,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                            ),
                          ),
                          if (i < 2)
                            Expanded(
                              child: Container(
                                height: 3,
                                color: i < _step
                                    ? Colors.white
                                    : Colors.white24,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        labels[i],
                        style: TextStyle(
                          color: active ? Colors.white : Colors.white54,
                          fontSize: 11,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),

          // Pages
          Expanded(
            child: Form(
              key: _formKey,
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ],
              ),
            ),
          ),

          // Boutons
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                if (_step > 0)
                  Expanded(
                    child: NationalButton(
                      label: 'Retour',
                      onPressed: _back,
                      isOutlined: true,
                    ),
                  ),
                if (_step > 0) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: NationalButton(
                    label: _step == 2 ? 'Créer mon compte' : 'Continuer',
                    icon: _step == 2 ? Icons.how_to_reg : Icons.arrow_forward,
                    onPressed: _step == 2 ? _submit : _next,
                    isLoading: isLoading,
                    isGreen: _step == 2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Vos informations personnelles',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Telles qu\'elles figurent sur votre carte d\'électeur',
          style: TextStyle(fontSize: 13, color: AppColors.grisFonce),
        ),
        const SizedBox(height: 24),
        TextFormField(
          controller: _prenomCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Prénom *',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nomCtrl,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Nom *',
            prefixIcon: Icon(Icons.badge_outlined),
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _pickDate,
          child: AbsorbPointer(
            child: TextFormField(
              decoration: InputDecoration(
                labelText: 'Date de naissance *',
                prefixIcon: const Icon(Icons.cake_outlined),
                hintText: _dateNaissance == null
                    ? 'Sélectionner'
                    : '${_dateNaissance!.day}/${_dateNaissance!.month}/${_dateNaissance!.year}',
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _telCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Téléphone *',
            prefixIcon: Icon(Icons.phone_outlined),
            hintText: '+257 7X XXX XXX',
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    final communes =
        _province != null ? BurundiData.getCommunes(_province!) : <String>[];

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Votre localisation',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Province, commune et colline d\'inscription',
          style: TextStyle(fontSize: 13, color: AppColors.grisFonce),
        ),
        const SizedBox(height: 24),
        DropdownButtonFormField<String>(
          value: _province,
          decoration: const InputDecoration(
            labelText: 'Province *',
            prefixIcon: Icon(Icons.map_outlined),
          ),
          items: BurundiData.provinces
              .map((p) => DropdownMenuItem(value: p, child: Text(p)))
              .toList(),
          onChanged: (v) => setState(() {
            _province = v;
            _commune = null;
          }),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _commune,
          decoration: const InputDecoration(
            labelText: 'Commune *',
            prefixIcon: Icon(Icons.location_city_outlined),
          ),
          items: communes
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: _province == null
              ? null
              : (v) => setState(() => _commune = v),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _collineCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Colline / Quartier *',
            prefixIcon: Icon(Icons.home_outlined),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nceCtrl,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'N° Carte d\'Électeur (NCE) *',
            prefixIcon: Icon(Icons.credit_card),
            hintText: 'NCE-XXXX-XXXXXX',
          ),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Créer votre compte',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Ces identifiants vous permettront de voter en ligne',
          style: TextStyle(fontSize: 13, color: AppColors.grisFonce),
        ),
        const SizedBox(height: 24),
        TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Adresse email *',
            prefixIcon: Icon(Icons.email_outlined),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Requis';
            if (!v.contains('@')) return 'Email invalide';
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _passwordCtrl,
          obscureText: _obscure,
          decoration: InputDecoration(
            labelText: 'Mot de passe *',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          validator: (v) {
            if (v == null || v.length < 6) return 'Minimum 6 caractères';
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _confirmCtrl,
          obscureText: _obscure,
          decoration: const InputDecoration(
            labelText: 'Confirmer le mot de passe *',
            prefixIcon: Icon(Icons.lock_outline),
          ),
          validator: (v) {
            if (v != _passwordCtrl.text) return 'Ne correspond pas';
            return null;
          },
        ),
        const SizedBox(height: 20),
        CheckboxListTile(
          value: _acceptTerms,
          onChanged: (v) => setState(() => _acceptTerms = v ?? false),
          activeColor: AppColors.vert,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text(
            'J\'accepte les conditions d\'utilisation et la politique de confidentialité de la CENI',
            style: TextStyle(fontSize: 13),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.rougeClair,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.security, color: AppColors.rouge, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Vos données sont protégées et utilisées uniquement pour le processus électoral.',
                  style: TextStyle(fontSize: 12, color: AppColors.rougeFonce),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
