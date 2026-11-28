import 'package:flutter/widgets.dart';

import '../data/models.dart';
import '../data/repository.dart';

/// Un ítem del feed de Descubrir: un coach o un anuncio.
class FeedItem {
  final CoachProfile? coach;
  final Compatibilidad? compat;
  final Ad? ad;
  const FeedItem.coach(this.coach, this.compat) : ad = null;
  const FeedItem.ad(this.ad)
      : coach = null,
        compat = null;
  bool get isAd => ad != null;
}

class AppState extends ChangeNotifier {
  AppState(this.repo) {
    coachPlanes = repo.planesDe('c1').map((p) => p.copy()).toList();
  }

  final GymRepository repo;

  // Sesión
  UserRole? role;
  String nombre = 'Alex Rojas';
  String email = '';
  bool adFree = false; // futuro plan "Sin anuncios"

  // Estudiante
  final StudentPrefs prefs = StudentPrefs();
  Filtros filtros = Filtros();
  final List<String> likes = [];
  final List<String> supers = [];
  final List<String> passes = [];
  final List<String> matches = ['c3'];
  final List<String> vistos = [];
  final List<({String id, SwipeTipo tipo})> _historial = [];
  int coachesVistos = 0;
  bool superUsadoHoy = false;
  bool undoUsado = false;
  bool tutorialVisto = false;
  bool avisoChatVisto = false;
  Ad? anuncioActual;
  DateTime? _anuncioInicio;

  final Map<String, List<Message>> chats = {
    'c3': [Message(false, '¡Hola! Vi que te interesa movilidad. ¿Tienes alguna lesión previa?')],
  };

  // Coach
  bool coachVisible = true;
  bool mensajesAbiertos = false;
  String verificacion = 'en revisión';
  final Set<String> interesadosOcultos = {};
  final Set<String> interesadosAceptados = {'s4'};
  late List<Plan> coachPlanes;
  final Map<String, List<Message>> chatsCoach = {
    's4': [Message(false, 'Hola, me interesa el Online Mensual para preparar una carrera de 10 km.')],
  };

  // ---------- Sesión ----------
  void login(String correo) {
    email = correo;
    role = correo.toLowerCase().startsWith('coach') ? UserRole.coach : UserRole.student;
    if (role == UserRole.coach) nombre = 'Valeria Ríos';
    notifyListeners();
  }

  void registrar({required UserRole rol, required String nombreCompleto, required String correo}) {
    role = rol;
    nombre = nombreCompleto;
    email = correo;
    repo.registrarEvento('registro', {'rol': rol.name});
    notifyListeners();
  }

  void logout() {
    role = null;
    notifyListeners();
  }

  void touch() => notifyListeners();

  // ---------- Feed ----------
  List<FeedItem> get _coachFeed {
    final f = filtros;
    final list = repo.coaches.where((c) {
      if (vistos.contains(c.id)) return false;
      if (f.modalidad != null && c.modalidad != f.modalidad && c.modalidad != Modalidad.ambas) return false;
      if (f.especialidades.isNotEmpty && !c.especialidades.any(f.especialidades.contains)) return false;
      if (c.precioDesde > f.precioMax || c.rating < f.ratingMin) return false;
      if (c.km != null && c.km! > f.distancia) return false;
      if (f.genero != null && c.genero != f.genero) return false;
      if (f.idioma != null && !c.idiomas.contains(f.idioma)) return false;
      return true;
    }).map((c) => FeedItem.coach(c, calcularCompatibilidad(c, prefs))).toList()
      ..sort((a, b) => b.compat!.pct.compareTo(a.compat!.pct));
    return list;
  }

  int cuentaConFiltros(Filtros f) {
    final old = filtros;
    filtros = f;
    final n = _coachFeed.length;
    filtros = old;
    return n;
  }

  /// La tarjeta visible y la que asoma detrás.
  (FeedItem?, FeedItem?) get pila {
    final coaches = _coachFeed;
    if (anuncioActual != null) {
      return (FeedItem.ad(anuncioActual), coaches.isEmpty ? null : coaches.first);
    }
    return (coaches.isEmpty ? null : coaches.first, coaches.length > 1 ? coaches[1] : null);
  }

  bool get puedeDeshacer => !undoUsado && _historial.isNotEmpty && anuncioActual == null;

  /// Devuelve el id del coach si se produjo un match.
  String? swipe(CoachProfile c, SwipeTipo tipo) {
    vistos.add(c.id);
    _historial.add((id: c.id, tipo: tipo));
    switch (tipo) {
      case SwipeTipo.like:
        likes.add(c.id);
      case SwipeTipo.superLike:
        supers.add(c.id);
        superUsadoHoy = true;
      case SwipeTipo.pass:
        passes.add(c.id);
    }
    repo.registrarEvento('swipe', {'coach': c.id, 'tipo': tipo.name});
    coachesVistos++;

    String? match;
    // Simulación: algunos coaches aceptan al instante para mostrar la pantalla de match.
    if (tipo != SwipeTipo.pass && (c.id == 'c2' || c.id == 'c7')) {
      matches.add(c.id);
      chats.putIfAbsent(c.id, () => []);
      match = c.id;
    }

    // Publicidad: 1 anuncio cada 7 tarjetas de coach vistas; nunca el primero ni dos seguidos.
    if (!adFree && coachesVistos % 7 == 0 && _coachFeed.isNotEmpty) {
      final pool = repo.anuncios;
      anuncioActual = pool[((coachesVistos ~/ 7) - 1) % pool.length];
      _anuncioInicio = DateTime.now();
      repo.registrarAnuncio(AdImpression(anuncioActual!.id, AdEvento.impresion, 0, coachesVistos));
    }
    notifyListeners();
    return match;
  }

  void cerrarAnuncio({bool clic = false}) {
    final ad = anuncioActual;
    if (ad == null) return;
    final seg = DateTime.now().difference(_anuncioInicio ?? DateTime.now()).inSeconds;
    repo.registrarAnuncio(AdImpression(ad.id, clic ? AdEvento.clic : AdEvento.omitido, seg, coachesVistos));
    if (!clic) {
      anuncioActual = null;
      _historial.clear();
    }
    notifyListeners();
  }

  void deshacer() {
    if (!puedeDeshacer) return;
    final h = _historial.removeLast();
    vistos.remove(h.id);
    likes.remove(h.id);
    passes.remove(h.id);
    if (h.tipo == SwipeTipo.superLike) {
      supers.remove(h.id);
      superUsadoHoy = false;
    }
    coachesVistos--;
    undoUsado = true;
    notifyListeners();
  }

  void ampliarBusqueda() {
    filtros = Filtros(distancia: 100);
    notifyListeners();
  }

  void revisarPasados() {
    vistos.removeWhere(passes.contains);
    passes.clear();
    notifyListeners();
  }

  // ---------- Favoritos ----------
  bool esFavorito(String id) => likes.contains(id) || supers.contains(id);

  void toggleFavorito(String id) {
    if (esFavorito(id)) {
      likes.remove(id);
      supers.remove(id);
    } else {
      likes.add(id);
    }
    notifyListeners();
  }

  void quitarDeLista(String id) {
    likes.remove(id);
    supers.remove(id);
    passes.remove(id);
    notifyListeners();
  }

  bool puedeEscribir(String coachId) => matches.contains(coachId) || repo.coach(coachId).mensajesAbiertos;

  // ---------- Mensajes ----------
  void enviar(String id, Message m, {bool comoCoach = false}) {
    (comoCoach ? chatsCoach : chats).putIfAbsent(id, () => []).add(m);
    notifyListeners();
  }

  // ---------- Coach ----------
  void aceptar(InterestedStudent e) {
    interesadosAceptados.add(e.id);
    chatsCoach.putIfAbsent(e.id, () => [Message(false, 'Hola, me interesa entrenar contigo para ${e.objetivo.toLowerCase()}.')]);
    repo.registrarEvento('match', {'estudiante': e.id});
    notifyListeners();
  }

  void ahoraNo(InterestedStudent e) {
    interesadosOcultos.add(e.id);
    notifyListeners();
  }

  int get planesActivos => coachPlanes.where((p) => p.activo).length;

  void guardarPlan(Plan p, {int? index}) {
    if (p.popular) {
      for (final x in coachPlanes) {
        x.popular = false;
      }
    }
    if (index != null) {
      coachPlanes[index] = p;
    } else {
      if (planesActivos >= 5) p.activo = false;
      coachPlanes.add(p);
    }
    notifyListeners();
  }

  void eliminarPlan(int index) {
    coachPlanes.removeAt(index);
    notifyListeners();
  }

  void marcarPopular(int index) {
    for (var i = 0; i < coachPlanes.length; i++) {
      coachPlanes[i].popular = i == index;
    }
    notifyListeners();
  }

  /// false si se alcanzó el máximo de 5 planes activos.
  bool togglePlanActivo(int index) {
    final p = coachPlanes[index];
    if (!p.activo && planesActivos >= 5) return false;
    p.activo = !p.activo;
    notifyListeners();
    return true;
  }
}

/// Expone [AppState] al árbol de widgets.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
