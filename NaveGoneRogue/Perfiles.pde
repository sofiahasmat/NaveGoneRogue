// elegir, crear y guardar perfiles
//  Los perfiles se guardan en el archivo data/perfiles.txt, una línea
//  por perfil, con los datos separados por ";":
//  nombre;puntajeMaximo;enemigosMatados;partidas
//  el juego crea el archivo solo la primera vez que se guarda.

// Lee los perfiles al abrir el juego
void cargarPerfiles() {
  perfiles.clear();
  File archivo = new File(dataPath("perfiles.txt"));
  if (!archivo.exists()) {
    return;                        // todavía no se creó ningún perfil
  }

  String[] lineas = loadStrings(dataPath("perfiles.txt"));
  for (int i = 0; i < lineas.length && perfiles.size() < MAX_PERFILES; i++) {
    String[] datos = split(lineas[i], ';');
    if (datos.length >= 4) {       // se saltean las líneas vacías o rotas
      Perfil p = new Perfil(datos[0]);
      p.puntajeMaximo = int(datos[1]);
      p.enemigosMatados = int(datos[2]);
      p.partidas = int(datos[datos.length - 1]);   // el último dato (sirve también para archivos viejos con monedas)
      perfiles.add(p);
    }
  }
}

// Escribe todos los perfiles en el archivo
void guardarPerfiles() {
  String[] lineas = new String[perfiles.size()];
  for (int i = 0; i < perfiles.size(); i++) {
    Perfil p = perfiles.get(i);
    lineas[i] = p.nombre + ";" + p.puntajeMaximo + ";" + p.enemigosMatados + ";" + p.partidas;
  }
  saveStrings(dataPath("perfiles.txt"), lineas);
}

// elegir y crear perfiles

void elegirPerfil(int indice) {
  perfilActual = perfiles.get(indice);
  cambiarPantalla(PANTALLA_MENU);
}

void abrirNuevoPerfil() {
  nombreNuevo = "";
  mensajePerfil = "";
  cambiarPantalla(PANTALLA_NUEVO_PERFIL);
}

boolean existePerfil(String nombre) {
  for (int i = 0; i < perfiles.size(); i++) {
    if (perfiles.get(i).nombre.equalsIgnoreCase(nombre)) {
      return true;
    }
  }
  return false;
}

// Se llama con ENTER o con el botón CREAR
void confirmarNuevoPerfil() {
  String nombre = nombreNuevo.trim();
  if (nombre.length() == 0) {
    mensajePerfil = "Escribí un nombre";
    return;
  }
  if (existePerfil(nombre)) {
    mensajePerfil = "Ya existe un perfil con ese nombre";
    return;
  }

  Perfil nuevo = new Perfil(nombre);
  perfiles.add(nuevo);
  perfilActual = nuevo;
  guardarPerfiles();
  cambiarPantalla(PANTALLA_MENU);
}

// Agrega o borra una letra del nombre según la tecla apretada
void escribirNombre() {
  mensajePerfil = "";
  if (key == BACKSPACE) {
    if (nombreNuevo.length() > 0) {
      nombreNuevo = nombreNuevo.substring(0, nombreNuevo.length() - 1);
    }
  } else if (key == ENTER || key == RETURN) {
    confirmarNuevoPerfil();
  } else if (key != CODED && nombreNuevo.length() < MAX_NOMBRE && caracterValido(key)) {
    nombreNuevo = nombreNuevo + key;
  }
}

boolean caracterValido(char c) {
  return Character.isLetterOrDigit(c) || c == ' ' || c == '-' || c == '_';
}

// estadísticas

// Se llama cuando termina la partida: suma la partida al perfil y lo guarda
void registrarPartida() {
  if (perfilActual == null) {
    return;
  }

  nuevoRecordPersonal = puntaje > perfilActual.puntajeMaximo;
  if (nuevoRecordPersonal) {
    perfilActual.puntajeMaximo = puntaje;
  }
  perfilActual.enemigosMatados = perfilActual.enemigosMatados + enemigosPartida;
  perfilActual.partidas = perfilActual.partidas + 1;

  guardarPerfiles();
}
