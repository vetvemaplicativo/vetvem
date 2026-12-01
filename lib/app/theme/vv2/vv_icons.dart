import 'package:flutter/material.dart';
import 'vv2_icon.dart';

/// ÚNICO lugar que decide qual ícone representa cada função do Tutor.
///
/// As telas pedem `VvIcon(VvFn.xxx)` e nunca um arquivo ou `Icons.xxx`.
/// Para trocar a biblioteca (ex.: biblioteca própria da VetVem), basta mudar
/// a linha da função em [_map]: `_png('nome')` para PNG em
/// `assets/icons/phosphor/`, ou `_material(Icons.xxx)` enquanto não houver
/// substituto. Ícones de categoria de especialidade vêm de [VvIcon.specialty].
enum VvFn {
  // Navegação principal
  navHome,
  navSearch,
  navConsults,
  navProfile,
  // Ações e indicadores
  back,
  forward,
  expand,
  search,
  sort,
  check,
  location,
  notifications,
  chat,
  // Avaliação
  ratingBadge,
  ratingFilled,
  ratingEmpty,
  // Períodos de atendimento
  periodMorning,
  periodAfternoon,
  periodNight,
  // Ordenação
  sortRelevance,
  sortRating,
  sortVolume,
  sortPrice,
  // Estados vazios e substitutos
  emptySearch,
  emptyRegion,
  userFallback,
  petFallback,
  // Folhas e pop-ups (telas complementares)
  add,
  increase,
  decrease,
  edit,
  delete,
  camera,
  gallery,
  email,
  phone,
  user,
  addressHome,
  addressWork,
  calendar,
  calendarCheck,
  birthDate,
  otherVets,
  changeVet,
  relocation,
  refund,
  close,
  success,
  collapse,
  more,
  logout,
  card,
  help,
  faq,
  privacy,
  terms,
  lock,
  verified,
  weight,
  vaccine,
  medication,
  notes,
  attachment,
  addendum,
  pdf,
  // Avisos globais
  offline,
  appUpdate,
}

class _Src {
  final String? png;
  final IconData? material;
  final bool duotone;
  const _Src.png(this.png, {this.duotone = false}) : material = null;
  const _Src.material(this.material)
      : png = null,
        duotone = false;
}

_Src _png(String n) => _Src.png(n);
/// Phosphor Duotone (prefixo phd_ em assets/icons/phosphor).
_Src _duo(String n) => _Src.png(n, duotone: true);
_Src _material(IconData i) => _Src.material(i);

final Map<VvFn, _Src> _map = {
  VvFn.navHome: _png(Ph.house),
  VvFn.navSearch: _png(Ph.search),
  VvFn.navConsults: _png(Ph.calendarCheck),
  VvFn.navProfile: _png(Ph.userCircle),
  VvFn.back: _png(Ph.caretLeft),
  VvFn.forward: _png(Ph.caretRight),
  VvFn.expand: _png(Ph.caretDown),
  VvFn.search: _png(Ph.search),
  VvFn.sort: _png(Ph.sortAscending),
  VvFn.check: _png(Ph.check),
  VvFn.location: _png(Ph.mapPin),
  VvFn.notifications: _duo('bell'),
  VvFn.chat: _material(Icons.chat_outlined),
  VvFn.ratingBadge: _png(Ph.star),
  VvFn.ratingFilled: _png('star_fill'),
  VvFn.ratingEmpty: _png(Ph.star),
  VvFn.periodMorning: _material(Icons.wb_sunny_outlined),
  VvFn.periodAfternoon: _material(Icons.wb_cloudy_outlined),
  VvFn.periodNight: _material(Icons.nights_stay_outlined),
  VvFn.sortRelevance: _material(Icons.auto_awesome_rounded),
  VvFn.sortRating: _material(Icons.star_rounded),
  VvFn.sortVolume: _material(Icons.check_circle_outline_rounded),
  VvFn.sortPrice: _material(Icons.attach_money_rounded),
  VvFn.emptySearch: _material(Icons.search_off),
  VvFn.emptyRegion: _material(Icons.location_off_outlined),
  VvFn.userFallback: _png(Ph.userCircle),
  VvFn.petFallback: _duo('paw_print'),
  VvFn.add: _png('plus'),
  VvFn.increase: _duo('plus_circle'),
  VvFn.decrease: _duo('minus_circle'),
  VvFn.offline: _duo('wifi_slash'),
  VvFn.appUpdate: _duo('arrow_circle_up'),
  VvFn.edit: _duo('pencil_simple'),
  VvFn.delete: _duo('trash'),
  VvFn.camera: _duo('camera'),
  VvFn.gallery: _duo('images'),
  VvFn.email: _duo('envelope_simple'),
  VvFn.phone: _duo('phone'),
  VvFn.user: _duo('user'),
  VvFn.addressHome: _duo('house'),
  VvFn.addressWork: _duo('buildings'),
  VvFn.calendar: _duo('calendar_blank'),
  VvFn.calendarCheck: _duo('calendar_check'),
  VvFn.birthDate: _duo('cake'),
  VvFn.otherVets: _duo('users_three'),
  VvFn.changeVet: _duo('user_switch'),
  VvFn.relocation: _png('arrows_left_right'),
  VvFn.refund: _duo('arrow_counter_clockwise'),
  VvFn.close: _png(Ph.close),
  VvFn.success: _duo('check_circle'),
  VvFn.collapse: _duo('caret_up'),
  VvFn.more: _png('dots_three_vertical'),
  VvFn.logout: _duo('sign_out'),
  VvFn.card: _duo('credit_card'),
  VvFn.help: _duo('lifebuoy'),
  VvFn.faq: _duo('question'),
  VvFn.privacy: _duo('shield_check'),
  VvFn.terms: _duo('file_text'),
  VvFn.lock: _duo('lock_simple'),
  VvFn.verified: _duo('seal_check'),
  VvFn.weight: _duo('scales'),
  VvFn.vaccine: _duo('syringe'),
  VvFn.medication: _duo('pill'),
  VvFn.notes: _duo('notepad'),
  VvFn.attachment: _duo('paperclip'),
  VvFn.addendum: _duo('chat_circle_text'),
  VvFn.pdf: _duo('file_pdf'),
};

/// Ícone por função. Cor e tamanho vêm de quem usa; sem cor, segue o
/// IconTheme (ex.: ícone dentro de botão ou prefixIcon de campo).
class VvIcon extends StatelessWidget {
  final VvFn fn;
  final double size;
  final Color? color;
  final String? semanticLabel;
  const VvIcon(this.fn,
      {super.key, this.size = 24, this.color, this.semanticLabel});

  /// Ícone de uma categoria de especialidade (dado vindo do Firestore).
  static Widget specialty(IconData fallback,
          {double size = 24, required Color color}) =>
      Vv2SpecialtyIcon(fallback, size: size, color: color);

  /// Ícone de uma espécie atendida: arte aprovada (colorida) pelo identificador
  /// da taxonomia ou, na falta, pelo nome. Sem arte aprovada, patinha genérica.
  /// O nome da espécie sempre aparece ao lado, na tela.
  static Widget species(String key, String label,
      {double size = 24, required Color color}) {
    final asset = _speciesArt(key, label);
    if (asset == null) {
      return Vv2Icon('paw_print',
          size: size, color: color, duotone: true);
    }
    return Image.asset('assets/icons/species/sp_$asset.png',
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true);
  }

  static String _plain(String v) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    var r = v.toLowerCase().trim();
    for (var i = 0; i < from.length; i++) {
      r = r.replaceAll(from[i], to[i]);
    }
    return r;
  }

  static const _speciesMap = <String, List<String>>{
    'dog': ['dog', 'cao', 'caes', 'cachorro', 'canino', 'caninos'],
    'cat': ['cat', 'gato', 'gatos', 'felino', 'felinos'],
    'bird': ['bird', 'ave', 'aves', 'passaro', 'passaros'],
    'rabbit': ['rabbit', 'coelho', 'coelhos'],
    'rodent': ['rodent', 'roedor', 'roedores'],
    'reptile': ['reptile', 'reptil', 'repteis'],
    'fish': ['fish', 'peixe', 'peixes'],
    'exotic': ['exotic', 'exotico', 'exoticos'],
    'cavalo': ['cavalo', 'cavalos', 'horse', 'equino', 'equinos'],
    'bovinos': ['bovinos', 'bovino', 'cattle', 'bovine', 'cow', 'boi', 'vaca'],
    'caprinos': ['caprinos', 'caprino', 'goat', 'cabra', 'bode'],
    'ovinos': ['ovinos', 'ovino', 'sheep', 'ovelha', 'carneiro'],
  };

  static String? _speciesArt(String key, String label) {
    final k = _plain(key);
    final l = _plain(label);
    for (final e in _speciesMap.entries) {
      if (e.value.contains(k)) return e.key;
    }
    for (final e in _speciesMap.entries) {
      if (e.value.contains(l)) return e.key;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final src = _map[fn]!;
    final c = color ?? IconTheme.of(context).color ?? const Color(0xFF1A1A2E);
    if (src.png != null) {
      return Vv2Icon(src.png!,
          size: size,
          color: c,
          semanticLabel: semanticLabel,
          duotone: src.duotone);
    }
    return Icon(src.material, size: size, color: c, semanticLabel: semanticLabel);
  }
}

/// Para quem precisa do IconData (ex.: ListTile.leading com cor condicional).
IconData? vvMaterialFor(VvFn fn) => _map[fn]!.material;
