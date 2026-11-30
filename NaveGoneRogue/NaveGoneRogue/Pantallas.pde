// menú principal

void dibujarMenu() {
  float centro = ANCHO_BASE / 2;
  textAlign(CENTER, CENTER);

  textoConSombra("NAVE GONE ROGUE", centro, 190, color(90, 220, 255), 50);
  fill(180, 190, 230);
  textSize(16);
  text("Shooter vertical roguelike", centro, 245);

  // La nave grande "flota": sin() la sube y la baja suavemente
  dibujarSprite(imgNave, centro, 330 + sin(millis() / 400.0) * 8, 96, 96);

  dibujarBoton("JUGAR", centro, 450);
  dibujarBoton("PUNTAJES", centro, 520);
  dibujarBoton("PERFILES", centro, 590);

  // Con qué perfil se está jugando
  if (perfilActual != null) {
    fill(255);
    textSize(20);
    text("Perfil: " + perfilActual.nombre, centro, 40);
    fill(180, 190, 230);
    textSize(14);
    text("Récord " + nf(perfilActual.puntajeMaximo, 6) + "     Partidas " + perfilActual.partidas, centro, 68);
  }

  // Este texto parpadea: se ve la mitad del tiempo
  if ((millis() / 500) % 2 == 0) {
    fill(255, 225, 60);
    textSize(18);
    text("Presioná cualquier tecla para jugar", centro, 655);
  }
  fill(150, 160, 200);
  textSize(14);
  text("Moverse: A / D o FLECHAS     Disparar: ESPACIO o CLIC", centro, 690);
  text("P: ver puntajes     C: cambiar de perfil", centro, 715);
}

// juego

void dibujarJuego() {
  for (int i = 0; i < drops.size(); i++) {
    drops.get(i).dibujar();
  }
  for (int i = 0; i < enemigos.size(); i++) {
    enemigos.get(i).dibujar();
  }
  for (int i = 0; i < balas.size(); i++) {
    balas.get(i).dibujar();
  }
  if (pantalla != PANTALLA_GAMEOVER) {
    jugador.dibujar();
  }
  for (int i = 0; i < particulas.size(); i++) {
    particulas.get(i).dibujar();
  }

  // Cartel al empezar cada ronda (dura 1.5 segundos)
  if (pantalla == PANTALLA_JUEGO && tiempoRonda > DURACION_RONDA - 1.5) {
    textAlign(CENTER, CENTER);
    textoConSombra("FASE " + fase + " - RONDA " + ronda, width / 2, 300, color(255), 34);
  }

  dibujarHud();
}

// cambio de fase
// Es la única pantalla de pausa: entre rondas de una misma fase no hay ninguna.

void dibujarCambioFase() {
  float centro = ANCHO_BASE / 2;
  textAlign(CENTER, CENTER);

  textoConSombra("¡FASE " + fase + " COMPLETADA!", centro, 260, color(255, 170, 60), 38);
  fill(255, 225, 60);
  textSize(26);
  text("Bonus de fase +" + PUNTOS_FASE, centro, 330);

  fill(255);
  textSize(22);
  text("Puntaje: " + puntaje, centro, 420);

  fill(180, 190, 230);
  textSize(18);
  text("Siguiente: fase " + (fase + 1), centro, 480);

  // El texto aparece después de 0.6 s y parpadea
  if (millis() - momentoCambio > 600 && (millis() / 500) % 2 == 0) {
    fill(255);
    text("Click para continuar", centro, 600);
  }
}

// game over

void dibujarGameOver() {
  float centro = ANCHO_BASE / 2;
  textAlign(CENTER, CENTER);

  textoConSombra("GAME OVER", centro, 280, color(255, 80, 70), 54);
  fill(255);
  textSize(26);
  text("Puntaje: " + puntaje, centro, 360);
  fill(180, 190, 230);
  textSize(18);
  text("Llegaste a la fase " + fase + ", ronda " + ronda, centro, 400);

  text("Enemigos destruidos: " + enemigosPartida, centro, 430);

  if (nuevoRecord) {
    fill(255, 225, 60);
    textSize(22);
    text("¡NUEVO RÉCORD!", centro, 480);
  } else if (nuevoRecordPersonal) {
    fill(255, 225, 60);
    textSize(22);
    text("¡NUEVO RÉCORD PERSONAL!", centro, 480);
  }

  fill(150, 160, 200);
  textSize(16);
  text("Perfil: " + perfilActual.nombre + "     Récord: " + nf(perfilActual.puntajeMaximo, 6) + "     Partidas: " + perfilActual.partidas, centro, 525);

  if (millis() - momentoCambio > 800 && (millis() / 500) % 2 == 0) {
    fill(255);
    textSize(18);
    text("Hacé clic para volver al menú", centro, 560);
  }
}

// puntajes

void dibujarPuntajes() {
  float centro = ANCHO_BASE / 2;
  textAlign(CENTER, CENTER);

  textoConSombra("PUNTAJES", centro, 120, color(255, 225, 60), 48);

  for (int i = 0; i < mejoresPuntajes.length; i++) {
    float y = 210 + i * 46;
    String puesto = nf(i + 1, 2);              // 01, 02, 03...

    if (i == 0) {
      fill(255, 225, 60);                      // el mejor, en amarillo
    } else {
      fill(235, 240, 255);
    }
    textSize(24);

    // Puesto y nombre a la izquierda, puntaje a la derecha
    String nombre = "";
    String puntos = "------";
    if (mejoresPuntajes[i] > 0) {
      nombre = nombresRanking[i];
      puntos = nf(mejoresPuntajes[i], 6);
    }
    textAlign(LEFT, CENTER);
    text(puesto + "   " + nombre, 130, y);
    textAlign(RIGHT, CENTER);
    text(puntos, ANCHO_BASE - 130, y);
    textAlign(CENTER, CENTER);
  }

  if ((millis() / 500) % 2 == 0) {
    fill(255);
    textSize(18);
    text("Click o cualquier tecla para volver", centro, 720);
  }
}

// perfiles

// Altura del centro de la fila de cada perfil en la lista
float yPerfil(int i) {
  return 185 + i * 66;
}

// Devuelve el número del perfil que está debajo del mouse (-1 si no hay ninguno)
int perfilBajoMouse() {
  for (int i = 0; i < perfiles.size(); i++) {
    if (abs(mouseXMenu() - ANCHO_BASE / 2) < 240 && abs(mouseYMenu() - yPerfil(i)) < 29) {
      return i;
    }
  }
  return -1;
}

void dibujarPerfiles() {
  float centro = ANCHO_BASE / 2;
  textAlign(CENTER, CENTER);

  textoConSombra("PERFILES", centro, 90, color(255, 225, 60), 48);
  fill(180, 190, 230);
  textSize(16);
  text("Hacé clic en un perfil (o apretá su número) para jugar con él", centro, 135);

  int bajoMouse = perfilBajoMouse();

  for (int i = 0; i < perfiles.size(); i++) {
    Perfil p = perfiles.get(i);
    float y = yPerfil(i);

    // Caja de la fila: amarilla con el mouse encima, verde si es el perfil actual
    if (i == bajoMouse) {
      stroke(255, 225, 60);
      fill(40, 45, 90);
    } else if (p == perfilActual) {
      stroke(120, 255, 140);
      fill(18, 20, 44);
    } else {
      stroke(90, 100, 170);
      fill(18, 20, 44);
    }
    strokeWeight(3);
    rect(centro - 240, y - 29, 480, 58);
    noStroke();

    // Nombre y estadísticas del perfil
    textAlign(LEFT, CENTER);
    fill(255);
    textSize(20);
    text((i + 1) + "  " + p.nombre, centro - 225, y - 11);
    fill(180, 190, 230);
    textSize(13);
    text("Récord " + nf(p.puntajeMaximo, 6) + "   Enemigos " + p.enemigosMatados + "   Partidas " + p.partidas, centro - 225, y + 13);

    if (p == perfilActual) {
      textAlign(RIGHT, CENTER);
      fill(120, 255, 140);
      textSize(13);
      text("ACTUAL", centro + 225, y - 11);
    }
  }

  textAlign(CENTER, CENTER);
  if (perfiles.size() < MAX_PERFILES) {
    dibujarBoton("NUEVO PERFIL", 170, 725);
  }
  if (perfilActual != null) {
    dibujarBoton("VOLVER", 430, 725);
  }

  avisoSinBaseDeDatos(775);
}

// Aviso en rojo cuando el juego no pudo conectarse a la base de datos
void avisoSinBaseDeDatos(float y) {
  if (conexion == null) {
    textAlign(CENTER, CENTER);
    fill(255, 110, 100);
    textSize(14);
    text("Sin conexión con la base de datos: no se va a guardar nada", ANCHO_BASE / 2, y);
  }
}

void dibujarNuevoPerfil() {
  float centro = ANCHO_BASE / 2;
  textAlign(CENTER, CENTER);

  textoConSombra("NUEVO PERFIL", centro, 150, color(255, 225, 60), 48);
  fill(180, 190, 230);
  textSize(18);
  text("Escribí tu nombre", centro, 250);

  // Caja donde se ve lo que se va escribiendo
  stroke(255, 225, 60);
  strokeWeight(3);
  fill(18, 20, 44);
  rect(centro - 180, 300, 360, 56);
  noStroke();

  // El "_" parpadea para mostrar dónde se escribe
  String texto = nombreNuevo;
  if ((millis() / 500) % 2 == 0) {
    texto = texto + "_";
  }
  textAlign(LEFT, CENTER);
  fill(255);
  textSize(28);
  text(texto, centro - 165, 328);
  textAlign(CENTER, CENTER);

  // Avisos (nombre vacío o repetido)
  if (mensajePerfil.length() > 0) {
    fill(255, 80, 70);
    textSize(18);
    text(mensajePerfil, centro, 395);
  }

  dibujarBoton("CREAR", centro, 470);
  if (perfiles.size() > 0) {
    dibujarBoton("VOLVER", centro, 540);
  }

  fill(150, 160, 200);
  textSize(14);
  text("Letras, números, espacio, - y _  (hasta " + MAX_NOMBRE + " caracteres)", centro, 640);
  text("ENTER o clic en CREAR para confirmar", centro, 665);

  avisoSinBaseDeDatos(740);
}

// ayudas para dibujar

// Los menús están diseñados para una ventana de 600 x 800.
// Para que funcionen con cualquier size(), se dibujan agrandados o achicados
// (sin deformarse) y centrados en la ventana. Todas las coordenadas de los
// menús (botones, textos, clics) siguen siendo las de 600 x 800.
final float ANCHO_BASE = 600;
final float ALTO_BASE = 800;

float escalaMenu() {
  return min(width / ANCHO_BASE, height / ALTO_BASE);
}

float margenX() {
  return (width - ANCHO_BASE * escalaMenu()) / 2;
}

float margenY() {
  return (height - ALTO_BASE * escalaMenu()) / 2;
}

void empezarDibujoMenu() {
  pushMatrix();
  translate(margenX(), margenY());
  scale(escalaMenu());
}

void terminarDibujoMenu() {
  popMatrix();
}

// Posición del mouse convertida a las coordenadas de 600 x 800
float mouseXMenu() {
  return (mouseX - margenX()) / escalaMenu();
}

float mouseYMenu() {
  return (mouseY - margenY()) / escalaMenu();
}

// Capa oscura sobre toda la ventana (cambio de fase y game over)
void capaOscura(int transparencia) {
  noStroke();
  fill(0, transparencia);
  rect(0, 0, width, height);
}

// Texto con una sombra negra atrás, para que se lea mejor
void textoConSombra(String mensaje, float x, float y, color colorTexto, float tamano) {
  textSize(tamano);
  fill(0, 200);
  text(mensaje, x + 3, y + 3);
  fill(colorTexto);
  text(mensaje, x, y);
}

boolean mouseSobreBoton(float x, float y) {
  return abs(mouseXMenu() - x) < 110 && abs(mouseYMenu() - y) < 24;
}

void dibujarBoton(String mensaje, float x, float y) {
  // Si el mouse está encima, el botón se resalta
  if (mouseSobreBoton(x, y)) {
    stroke(255, 225, 60);
    fill(40, 45, 90);
  } else {
    stroke(90, 100, 170);
    fill(18, 20, 44);
  }
  strokeWeight(3);
  rect(x - 110, y - 24, 220, 48);

  noStroke();
  fill(255);
  textSize(22);
  text(mensaje, x, y);
}
