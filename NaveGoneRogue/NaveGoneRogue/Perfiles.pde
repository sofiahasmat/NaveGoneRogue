// elegir, crear y guardar perfiles
//  Los perfiles se guardan en la base de datos MySQL "navegonerogue",
//  que está aparte del juego (se crea importando navegonerogue.sql en XAMPP).
//  Esta pestaña y Puntajes son las únicas que usan SQL:
//    - para leer usan las vistas vista_perfil y vista_ranking
//    - para escribir llaman a sp_crear_perfil y sp_registrar_partida
//  Hace falta el driver .jar en la carpeta "code" del sketch.
//  Sin conexión el juego funciona igual, pero no guarda nada.

// Datos de conexión (tienen que coincidir con navegonerogue.sql)
final String BD_SERVIDOR = "localhost";
final int    BD_PUERTO = 3306;
final String BD_NOMBRE = "navegonerogue";
final String BD_USUARIO = "navegone_app";
final String BD_CLAVE = "NaveGone#2026";

Connection conexion;           // null = no hay base de datos
int ultimaLectura = 0;         // millis() de la última vez que se leyó la base

// conexión

// Se llama una vez en setup(), antes de cargar los perfiles
boolean conectarBaseDatos() {
  String url = "jdbc:mysql://" + BD_SERVIDOR + ":" + BD_PUERTO + "/" + BD_NOMBRE
             + "?useSSL=false&allowPublicKeyRetrieval=true&connectTimeout=3000";
  try {
    cargarDriver();
    conexion = DriverManager.getConnection(url, BD_USUARIO, BD_CLAVE);
    println("Conectado a la base de datos " + BD_NOMBRE);
    return true;
  } catch (Throwable e) {      // Throwable: también si falta el driver .jar
    println("No se pudo conectar con la base de datos: " + e.getMessage());
    conexion = null;
    return false;
  }
}

// Carga el driver que esté en la carpeta "code" (MySQL o MariaDB)
void cargarDriver() throws ClassNotFoundException {
  try {
    Class.forName("com.mysql.cj.jdbc.Driver");
  } catch (ClassNotFoundException e) {
    Class.forName("org.mariadb.jdbc.Driver");
  }
}

// Processing llama a exit() al cerrar la ventana
void exit() {
  try {
    if (conexion != null) {
      conexion.close();
    }
  } catch (SQLException e) {
    println("Error al cerrar la base de datos: " + e.getMessage());
  }
  super.exit();
}

// Arma un Perfil con la fila actual de una consulta a vista_perfil
Perfil leerPerfil(ResultSet fila) throws SQLException {
  Perfil p = new Perfil(fila.getString("nombre"));
  p.id = fila.getInt("id_perfil");
  p.puntajeMaximo = fila.getInt("puntaje_maximo");
  p.enemigosMatados = fila.getInt("enemigos_eliminados");
  p.partidas = fila.getInt("partidas_jugadas");
  return p;
}

// Lee los perfiles de la base (en el orden en que se crearon)
void cargarPerfiles() {
  perfiles.clear();
  if (conexion == null) {
    return;                        // sin base: se empieza sin perfiles
  }
  try {
    Statement consulta = conexion.createStatement();
    ResultSet fila = consulta.executeQuery("SELECT * FROM vista_perfil ORDER BY id_perfil");
    while (fila.next() && perfiles.size() < MAX_PERFILES) {
      perfiles.add(leerPerfil(fila));
    }
    consulta.close();
  } catch (SQLException e) {
    println("Error al leer los perfiles: " + e.getMessage());
  }
}

// Vuelve a leer perfiles y ranking, para ver los cambios hechos desde afuera
// (por ejemplo, un UPDATE en phpMyAdmin). Si borraron el perfil actual, queda en null.
void refrescarDatos() {
  ultimaLectura = millis();
  if (conexion == null) {
    return;
  }
  int idActual = -1;
  if (perfilActual != null) {
    idActual = perfilActual.id;
  }

  cargarPerfiles();
  cargarPuntajes();

  if (idActual >= 0) {
    perfilActual = null;
    for (int i = 0; i < perfiles.size(); i++) {
      if (perfiles.get(i).id == idActual) {
        perfilActual = perfiles.get(i);
      }
    }
  }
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

  Perfil nuevo;
  if (conexion != null) {
    nuevo = crearPerfilEnBase(nombre);
    if (nuevo == null) {
      return;                      // la base lo rechazó: el motivo queda en mensajePerfil
    }
  } else {
    nuevo = new Perfil(nombre);    // sin base: solo existe mientras el juego está abierto
  }

  perfiles.add(nuevo);
  perfilActual = nuevo;
  cambiarPantalla(PANTALLA_MENU);
}

// Procedimiento sp_crear_perfil: crea el perfil y lo devuelve
Perfil crearPerfilEnBase(String nombre) {
  Perfil creado = null;
  try {
    PreparedStatement consulta = conexion.prepareStatement("CALL sp_crear_perfil(?)");
    consulta.setString(1, nombre);
    ResultSet fila = consulta.executeQuery();
    if (fila.next()) {
      creado = leerPerfil(fila);
    }
    consulta.close();
  } catch (SQLException e) {
    println("Error al crear el perfil: " + e.getMessage());
    mensajePerfil = "No se pudo crear el perfil";
  }
  return creado;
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

// Se llama cuando termina la partida: la guarda en la base
// (procedimiento sp_registrar_partida) y actualiza el perfil
void registrarPartida() {
  if (perfilActual == null) {
    return;
  }

  nuevoRecordPersonal = puntaje > perfilActual.puntajeMaximo;

  // Primero se actualiza el perfil en memoria, por si no hay base de datos
  if (nuevoRecordPersonal) {
    perfilActual.puntajeMaximo = puntaje;
  }
  perfilActual.enemigosMatados = perfilActual.enemigosMatados + enemigosPartida;
  perfilActual.partidas = perfilActual.partidas + 1;

  if (conexion == null || perfilActual.id < 0) {
    return;
  }

  try {
    PreparedStatement consulta = conexion.prepareStatement("CALL sp_registrar_partida(?, ?, ?, ?, ?, ?, ?)");
    consulta.setInt(1, perfilActual.id);
    consulta.setInt(2, puntaje);
    consulta.setInt(3, fase);
    consulta.setInt(4, ronda);
    consulta.setInt(5, enemigosPorTipo[0]);   // básicos
    consulta.setInt(6, enemigosPorTipo[1]);   // zigzag
    consulta.setInt(7, enemigosPorTipo[2]);   // tanques
    ResultSet fila = consulta.executeQuery(); // devuelve el perfil ya actualizado
    if (fila.next()) {
      perfilActual.copiarDatos(leerPerfil(fila));
    }
    consulta.close();
  } catch (SQLException e) {
    println("Error al guardar la partida: " + e.getMessage());
  }
}
