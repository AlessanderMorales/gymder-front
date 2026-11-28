import 'models.dart';

/// Datos de prueba. Se reemplazan por un backend implementando [GymRepository].
class MockData {
  static const _nombres = [
    'Valeria Ríos', 'Mateo Salas', 'Lucía Andrade', 'Diego Paredes', 'Sofía Méndez',
    'Andrés Quiroga', 'Camila Torrico', 'Rodrigo Vargas', 'Natalia Rojas', 'Javier Montaño',
    'Paola Céspedes', 'Iván Siles', 'Gabriela Orellana', 'Marco Antezana', 'Daniela Peredo',
    'Luis Fernández', 'Carla Zurita', 'Sergio Rocha', 'Mariana Soliz', 'Tomás Arze',
  ];
  static const _esp = [
    ['Fuerza', 'Hipertrofia', 'Rehabilitación'], ['Hipertrofia', 'Fuerza'], ['Movilidad', 'Yoga', 'Rehabilitación'],
    ['Crossfit', 'Funcional'], ['Running', 'Funcional'], ['Calistenia', 'Fuerza'], ['Pilates', 'Embarazo', 'Yoga'],
    ['Pérdida de grasa', 'Funcional'], ['Yoga', 'Pilates'], ['Adulto mayor', 'Rehabilitación'],
    ['Deportes específicos', 'Fuerza'], ['Hipertrofia', 'Pérdida de grasa'], ['Funcional', 'Pérdida de grasa', 'Running'],
    ['Fuerza', 'Calistenia'], ['Pilates', 'Rehabilitación'], ['Crossfit', 'Hipertrofia'], ['Embarazo', 'Adulto mayor'],
    ['Running', 'Deportes específicos'], ['Yoga', 'Movilidad'], ['Fuerza', 'Pérdida de grasa'],
  ];
  static const _mod = [0, 0, 1, 2, 1, 0, 2, 0, 1, 0, 2, 1, 0, 2, 0, 0, 1, 2, 1, 0];
  static const _zona = [
    'Gimnasio Central', 'Box Cala Cala', 'Online', 'Parque Lincoln', 'Online', 'Calistenia Park', 'Estudio Queru Queru',
    'Gimnasio Sarco', 'Online', 'Centro Recoleta', 'Club Tunari', 'Online', 'Gimnasio Hipódromo', 'Box Norte',
    'Estudio América', 'Box Sur', 'Online', 'Pista Olímpica', 'Online', 'Gimnasio Central',
  ];
  static const _km = [3, 5, 2, 6, 4, 8, 7, 9, 3, 5, 6, 4, 2, 7, 8, 5, 6, 3, 4, 9];
  static const _exp = [8, 6, 5, 10, 4, 7, 9, 12, 3, 15, 6, 5, 7, 11, 4, 8, 9, 6, 5, 10];
  static const _precio = [45, 40, 30, 55, 25, 35, 50, 60, 20, 48, 42, 28, 38, 52, 33, 47, 36, 30, 26, 44];
  static const _rating = [4.9, 4.8, 4.9, 4.7, 4.8, 4.6, 5.0, 4.7, 4.5, 4.9, 4.6, 4.4, 4.7, 4.8, 4.6, 4.5, 4.9, 4.7, 4.6, 4.8];
  static const _resenas = [86, 54, 112, 73, 39, 28, 64, 97, 19, 141, 33, 22, 45, 58, 17, 40, 71, 26, 31, 66];
  static const _bios = [
    'Acompaño a personas que empiezan o vuelven a entrenar a ganar fuerza con técnica limpia, progresión medible y sesiones que se adaptan a su semana.',
    'Programas de hipertrofia con seguimiento semanal de cargas. Me importa que entiendas el porqué de cada ejercicio.',
    'Fisioterapeuta y profesora de yoga. Trabajo movilidad y vuelta al entrenamiento después de lesiones.',
    'Entrenamiento funcional y crossfit en grupos pequeños. Intensidad, comunidad y buena técnica.',
    'Corredora de montaña. Preparo planes de running desde tus primeros 5 km hasta media maratón.',
  ];

  static final List<CoachProfile> coaches = List.generate(_nombres.length, (i) {
    final mod = Modalidad.values[_mod[i]];
    return CoachProfile(
      id: 'c${i + 1}',
      nombre: _nombres[i],
      ciudad: 'Cochabamba',
      km: mod == Modalidad.online ? null : _km[i],
      experiencia: _exp[i],
      especialidades: _esp[i],
      modalidad: mod,
      zona: _zona[i],
      bio: _bios[i % _bios.length],
      idiomas: i % 3 == 0 ? const ['Español', 'Inglés'] : const ['Español'],
      certificaciones: [
        Certificacion('Entrenador Personal Certificado', 'Instituto del Deporte', 2016 + i % 6),
        if (i.isOdd) const Certificacion('Primeros auxilios', 'Cruz Roja', 2022),
      ],
      precioDesde: _precio[i],
      rating: _rating[i],
      nResenas: _resenas[i],
      fotos: 3 + i % 3,
      verificado: i % 4 != 3,
      actividad: 1 - (i % 5) * 0.15,
      genero: i.isEven ? 'f' : 'm',
      horarios: 'Lun a vie 6:00–21:00 · Sáb 8:00–13:00',
      mensajesAbiertos: i % 3 == 0,
    );
  });

  static List<Plan> planesPara(CoachProfile c) {
    final f = c.precioDesde / 45;
    final templates = <Plan Function(int)>[
      (k) => Plan(
            id: '${c.id}p0', coachId: c.id, nombre: 'Plan Fuerza 12 semanas', semanas: 12, precio: (45 * f).round(), mensual: true,
            modalidad: c.modalidad, sesionesSemana: 3,
            incluye: ['3 sesiones por semana', 'Seguimiento por chat', 'Ajustes de plan cada 2 semanas', 'Evaluación técnica en video'],
            dirigidoA: 'Principiantes e intermedios que quieren ganar fuerza con buena técnica.',
            requisitos: 'Acceso a un gimnasio con barra y discos.', cancelacion: 'Puedes cancelar avisando con 7 días de anticipación.',
            popular: k == 0,
            descripcion: 'Empezamos con una evaluación de técnica y marcas. Cada semana subimos la carga de forma medible.',
          ),
      (k) => Plan(
            id: '${c.id}p1', coachId: c.id, nombre: 'Online Mensual', semanas: 4, precio: (30 * f).round(), mensual: true,
            modalidad: Modalidad.online, sesionesSemana: 0,
            incluye: ['Programa personalizado', 'Seguimiento por chat', '1 videollamada al mes'],
            dirigidoA: 'Personas con horarios cambiantes que entrenan por su cuenta.', cancelacion: 'Sin permanencia: cancelas cuando quieras.',
            popular: k == 0, descripcion: 'Programa que se adapta a tu equipamiento y a tu semana.',
          ),
      (k) => Plan(
            id: '${c.id}p2', coachId: c.id, nombre: 'Inicio Express 4 semanas', semanas: 4, precio: (90 * f).round(), mensual: false,
            modalidad: c.modalidad, sesionesSemana: 2,
            incluye: ['2 sesiones por semana', 'Evaluación inicial', 'Plan para seguir solo'],
            dirigidoA: 'Quien empieza desde cero y necesita bases.', cancelacion: 'Reembolso de sesiones no usadas.',
            popular: k == 0, descripcion: 'Cuatro semanas para aprender los básicos y salir con un plan propio.',
          ),
    ];
    final orden = c.id.hashCode.isEven ? [0, 1, 2] : [1, 0, 2];
    return [for (var k = 0; k < orden.length; k++) templates[orden[k]](k)];
  }

  static const reviews = [
    Review('Ana M.', 5, 'Muy clara al explicar la técnica. En dos meses subí bastante mis marcas.', '¡Gracias Ana! Fue un gusto entrenar contigo.'),
    Review('Carlos R.', 5, 'Puntual, atento y siempre ajusta el plan si tengo una semana pesada.'),
    Review('Lucía P.', 4, 'Buen seguimiento por chat. Me hubiera gustado más variedad al inicio.'),
  ];

  static const interesados = [
    InterestedStudent(id: 's1', nombre: 'Martín Gutiérrez', edad: 27, objetivo: 'Ganar músculo', nivel: 'Intermedio', modalidad: 'Presencial', presupuesto: '\$40–60', km: 2, compat: 94, superInteres: true, planConsultado: 'Plan Fuerza 12 semanas'),
    InterestedStudent(id: 's2', nombre: 'Fernanda López', edad: 31, objetivo: 'Bajar de peso', nivel: 'Principiante', modalidad: 'Ambas', presupuesto: '\$30–50', km: 4, compat: 88, superInteres: false),
    InterestedStudent(id: 's3', nombre: 'Jorge Camacho', edad: 45, objetivo: 'Fuerza', nivel: 'Principiante', modalidad: 'Presencial', presupuesto: '\$40–70', km: 6, compat: 86, superInteres: true, planConsultado: 'Inicio Express 4 semanas'),
    InterestedStudent(id: 's4', nombre: 'Valentina Ruiz', edad: 22, objetivo: 'Resistencia', nivel: 'Avanzado', modalidad: 'Online', presupuesto: '\$20–40', km: null, compat: 81, superInteres: false, planConsultado: 'Online Mensual'),
    InterestedStudent(id: 's5', nombre: 'Pablo Aguilar', edad: 35, objetivo: 'Movilidad', nivel: 'Intermedio', modalidad: 'Presencial', presupuesto: '\$30–50', km: 3, compat: 79, superInteres: false),
    InterestedStudent(id: 's6', nombre: 'Claudia Vega', edad: 29, objetivo: 'Salud general', nivel: 'Principiante', modalidad: 'Ambas', presupuesto: '\$25–45', km: 5, compat: 77, superInteres: false),
    InterestedStudent(id: 's7', nombre: 'Ricardo Salinas', edad: 38, objetivo: 'Rehabilitación', nivel: 'Principiante', modalidad: 'Presencial', presupuesto: '\$40–60', km: 7, compat: 72, superInteres: false, planConsultado: 'Sesión suelta'),
    InterestedStudent(id: 's8', nombre: 'Andrea Molina', edad: 26, objetivo: 'Preparación para competencia', nivel: 'Avanzado', modalidad: 'Presencial', presupuesto: '\$50–80', km: 4, compat: 70, superInteres: false),
  ];

  static const ads = [
    Ad('a1', 'Andina Nutrición', 'Proteína vegetal para tu entrenamiento', 'Sabores naturales, sin azúcar añadida. Envío a todo Cochabamba.', esVideo: true),
    Ad('a2', 'Ropa Altura', 'Ropa deportiva hecha para moverse', 'Telas que respiran, para entrenar a cualquier altitud.', cta: 'Ver colección'),
    // Anuncio de relleno (house ad) cuando no hay inventario.
    Ad('house', 'Its Gymtastic', 'Invita a tu coach a la app', 'Si tu coach aún no está aquí, compártele el enlace para que arme su perfil.', cta: 'Compartir enlace'),
  ];

  static const objetivos = [
    'Bajar de peso', 'Ganar músculo', 'Fuerza', 'Resistencia', 'Movilidad', 'Rehabilitación', 'Preparación para competencia', 'Salud general',
  ];

  static const especialidades = [
    'Fuerza', 'Hipertrofia', 'Pérdida de grasa', 'Funcional', 'Crossfit', 'Running', 'Yoga', 'Pilates', 'Calistenia',
    'Rehabilitación', 'Deportes específicos', 'Adulto mayor', 'Embarazo',
  ];
}
