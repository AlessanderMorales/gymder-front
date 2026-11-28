enum UserRole { student, coach }

enum Modalidad { presencial, online, ambas }

extension ModalidadLabel on Modalidad {
  String get label => switch (this) {
        Modalidad.presencial => 'Presencial',
        Modalidad.online => 'Online',
        Modalidad.ambas => 'Presencial y online',
      };
}

enum SwipeTipo { like, pass, superLike }

class Certificacion {
  final String nombre;
  final String institucion;
  final int anio;
  const Certificacion(this.nombre, this.institucion, this.anio);
}

class CoachProfile {
  final String id;
  final String nombre;
  final String ciudad;
  final int? km; // null = solo online
  final int experiencia;
  final List<String> especialidades;
  final Modalidad modalidad;
  final String zona;
  final String bio;
  final List<String> idiomas;
  final List<Certificacion> certificaciones;
  final int precioDesde;
  final double rating;
  final int nResenas;
  final int fotos;
  final bool verificado;
  final double actividad;
  final String genero; // f | m
  final String horarios;
  final bool mensajesAbiertos;

  const CoachProfile({
    required this.id,
    required this.nombre,
    required this.ciudad,
    required this.km,
    required this.experiencia,
    required this.especialidades,
    required this.modalidad,
    required this.zona,
    required this.bio,
    required this.idiomas,
    required this.certificaciones,
    required this.precioDesde,
    required this.rating,
    required this.nResenas,
    required this.fotos,
    required this.verificado,
    required this.actividad,
    required this.genero,
    required this.horarios,
    required this.mensajesAbiertos,
  });

  String get iniciales => nombre.split(' ').take(2).map((p) => p[0]).join();
  String get distancia => km == null ? 'Online' : 'a $km km';
}

class Plan {
  final String id;
  final String coachId;
  String nombre;
  String descripcion;
  int semanas;
  int precio;
  bool mensual;
  Modalidad modalidad;
  int sesionesSemana;
  List<String> incluye;
  String dirigidoA;
  String requisitos;
  String cancelacion;
  bool popular;
  bool activo;

  Plan({
    required this.id,
    required this.coachId,
    required this.nombre,
    this.descripcion = '',
    required this.semanas,
    required this.precio,
    required this.mensual,
    required this.modalidad,
    required this.sesionesSemana,
    required this.incluye,
    required this.dirigidoA,
    this.requisitos = 'Ninguno.',
    required this.cancelacion,
    this.popular = false,
    this.activo = true,
  });

  Plan copy() => Plan(
        id: id,
        coachId: coachId,
        nombre: nombre,
        descripcion: descripcion,
        semanas: semanas,
        precio: precio,
        mensual: mensual,
        modalidad: modalidad,
        sesionesSemana: sesionesSemana,
        incluye: List.of(incluye),
        dirigidoA: dirigidoA,
        requisitos: requisitos,
        cancelacion: cancelacion,
        popular: popular,
        activo: activo,
      );

  String get precioLabel => mensual ? '\$$precio / mes' : '\$$precio total';
}

class Review {
  final String autor;
  final int estrellas;
  final String texto;
  final String? respuesta;
  const Review(this.autor, this.estrellas, this.texto, [this.respuesta]);
}

class InterestedStudent {
  final String id;
  final String nombre;
  final int edad;
  final String objetivo;
  final String nivel;
  final String modalidad;
  final String presupuesto;
  final int? km;
  final int compat;
  final bool superInteres;
  final String? planConsultado;
  const InterestedStudent({
    required this.id,
    required this.nombre,
    required this.edad,
    required this.objetivo,
    required this.nivel,
    required this.modalidad,
    required this.presupuesto,
    required this.km,
    required this.compat,
    required this.superInteres,
    this.planConsultado,
  });
  String get iniciales => nombre.split(' ').take(2).map((p) => p[0]).join();
}

class Ad {
  final String id;
  final String anunciante;
  final String titulo;
  final String texto;
  final String cta;
  final bool esVideo;
  const Ad(this.id, this.anunciante, this.titulo, this.texto, {this.cta = 'Conocer más', this.esVideo = false});
}

enum AdEvento { impresion, clic, omitido }

class AdImpression {
  final String adId;
  final AdEvento evento;
  final int segundosVistos;
  final int posicionEnFeed;
  final DateTime fecha;
  AdImpression(this.adId, this.evento, this.segundosVistos, this.posicionEnFeed) : fecha = DateTime.now();
}

class Message {
  final bool mio;
  final String texto;
  final bool imagen;
  final DateTime hora;
  Message(this.mio, this.texto, {this.imagen = false, DateTime? hora}) : hora = hora ?? DateTime.now();
}

class StudentPrefs {
  Set<String> objetivos;
  String nivel;
  Modalidad modalidad;
  String ciudad;
  double radioKm;
  double presupuestoMax;
  String edad;
  String? genero;
  StudentPrefs({
    Set<String>? objetivos,
    this.nivel = 'Intermedio',
    this.modalidad = Modalidad.presencial,
    this.ciudad = 'Cochabamba',
    this.radioKm = 10,
    this.presupuestoMax = 50,
    this.edad = '',
    this.genero,
  }) : objetivos = objetivos ?? {'Ganar músculo', 'Fuerza'};
}

class Filtros {
  Modalidad? modalidad; // null = todas
  double distancia;
  Set<String> especialidades;
  double precioMax;
  double ratingMin;
  String? genero;
  String? idioma;
  Filtros({this.modalidad, this.distancia = 25, Set<String>? especialidades, this.precioMax = 80, this.ratingMin = 0, this.genero, this.idioma})
      : especialidades = especialidades ?? {};

  Filtros copy() => Filtros(
        modalidad: modalidad,
        distancia: distancia,
        especialidades: Set.of(especialidades),
        precioMax: precioMax,
        ratingMin: ratingMin,
        genero: genero,
        idioma: idioma,
      );

  bool get activos =>
      modalidad != null || especialidades.isNotEmpty || precioMax < 80 || ratingMin > 0 || distancia != 25 || genero != null || idioma != null;
}

class Compatibilidad {
  final int pct;
  final List<String> razones;
  const Compatibilidad(this.pct, this.razones);
}
