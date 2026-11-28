import 'mock_data.dart';
import 'models.dart';

/// Capa de datos. Las vistas solo hablan con esta interfaz, así que se puede
/// conectar un backend real creando otra implementación.
abstract class GymRepository {
  List<CoachProfile> get coaches;
  CoachProfile coach(String id);
  List<Plan> planesDe(String coachId);
  Plan? plan(String id);
  List<Review> resenasDe(String coachId);
  List<InterestedStudent> get interesados;
  List<Ad> get anuncios;
  void registrarAnuncio(AdImpression evento);
  void registrarEvento(String nombre, [Map<String, Object?> datos = const {}]);
}

class MockGymRepository implements GymRepository {
  final Map<String, List<Plan>> _planes = {
    for (final c in MockData.coaches) c.id: MockData.planesPara(c),
  };
  final List<AdImpression> adLog = [];
  final List<Map<String, Object?>> eventos = [];

  @override
  List<CoachProfile> get coaches => MockData.coaches;

  @override
  CoachProfile coach(String id) => MockData.coaches.firstWhere((c) => c.id == id);

  @override
  List<Plan> planesDe(String coachId) => (_planes[coachId] ?? []).where((p) => p.activo).toList();

  @override
  Plan? plan(String id) {
    for (final l in _planes.values) {
      for (final p in l) {
        if (p.id == id) return p;
      }
    }
    return null;
  }

  @override
  List<Review> resenasDe(String coachId) => MockData.reviews;

  @override
  List<InterestedStudent> get interesados => MockData.interesados;

  @override
  List<Ad> get anuncios => MockData.ads;

  @override
  void registrarAnuncio(AdImpression evento) => adLog.add(evento);

  @override
  void registrarEvento(String nombre, [Map<String, Object?> datos = const {}]) =>
      eventos.add({'evento': nombre, 'fecha': DateTime.now().toIso8601String(), ...datos});
}

/// Puntaje de compatibilidad: objetivos vs. especialidades 40%, distancia/modalidad 25%,
/// presupuesto vs. tarifa 20%, calificación 10%, actividad reciente 5%.
Compatibilidad calcularCompatibilidad(CoachProfile c, StudentPrefs p) {
  const mapa = {
    'Bajar de peso': ['Pérdida de grasa', 'Funcional'],
    'Ganar músculo': ['Hipertrofia', 'Fuerza'],
    'Fuerza': ['Fuerza', 'Calistenia', 'Crossfit'],
    'Resistencia': ['Running', 'Crossfit', 'Funcional'],
    'Movilidad': ['Movilidad', 'Yoga', 'Pilates'],
    'Rehabilitación': ['Rehabilitación', 'Adulto mayor'],
    'Preparación para competencia': ['Deportes específicos', 'Crossfit'],
    'Salud general': ['Funcional', 'Yoga', 'Pilates', 'Adulto mayor'],
  };
  final objs = p.objetivos.isEmpty ? {'Salud general'} : p.objetivos;
  final hits = objs.where((o) => (mapa[o] ?? const []).any(c.especialidades.contains)).length / objs.length;

  double dist = 1;
  if (p.modalidad == Modalidad.presencial) {
    dist = c.modalidad == Modalidad.online ? 0 : (1 - (c.km ?? 0) / p.radioKm).clamp(0, 1).toDouble();
  } else if (p.modalidad == Modalidad.online) {
    dist = c.modalidad == Modalidad.presencial ? 0.2 : 1;
  }
  final pres = c.precioDesde <= p.presupuestoMax ? 1.0 : (1 - (c.precioDesde - p.presupuestoMax) / 40).clamp(0, 1).toDouble();
  final score = hits * 40 + dist * 25 + pres * 20 + (c.rating / 5) * 10 + c.actividad * 5;

  final razones = <String>[
    if (hits > 0) 'Entrena ${c.especialidades.first.toLowerCase()} como buscas',
    if (c.km != null && p.modalidad != Modalidad.online) 'A ${c.km} km de ti' else if (c.modalidad != Modalidad.presencial) 'Trabaja online',
    if (pres == 1) 'Dentro de tu presupuesto',
  ];
  return Compatibilidad((45 + score * 0.55).clamp(0, 99).round(), razones.take(3).toList());
}
