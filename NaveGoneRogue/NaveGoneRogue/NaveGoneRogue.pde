import java.sql.*;               // para conectarse a la base de datos

void setup() {
  size(600, 800);
  noSmooth();
  surface.setTitle("Nave Gone Rogue");
  fullScreen();

  cargarSprites();
  conectarBaseDatos();             // la base de datos está aparte, en MySQL (XAMPP)
  cargarPerfiles();
  cargarPuntajes();
  crearEstrellas();
  jugador = new Jugador();
  fase = 1;
  elegirColoresDeFase();
  ultimoMillis = millis();

  // Antes de jugar hay que elegir un perfil (o crear el primero)
  if (perfiles.size() == 0) {
    abrirNuevoPerfil();
  } else {
    cambiarPantalla(PANTALLA_PERFILES);
  }
}

void draw() {
  // dt = segundos que pasaron desde el cuadro anterior
  float dt = (millis() - ultimoMillis) / 1000.0;
  ultimoMillis = millis();
  dt = min(dt, 0.05);              // evita saltos grandes si el juego se traba

  // En los menús, cada 2 segundos se vuelve a leer la base de datos
  if (esPantallaDeMenu(pantalla) && millis() - ultimaLectura > 2000) {
    refrescarDatos();
    if (pantalla == PANTALLA_MENU && perfilActual == null) {
      cambiarPantalla(PANTALLA_PERFILES);
    }
  }

  moverEstrellas(dt);
  dibujarFondo();

  if (pantalla == PANTALLA_JUEGO || pantalla == PANTALLA_CAMBIO_FASE || pantalla == PANTALLA_GAMEOVER) {
    if (pantalla == PANTALLA_JUEGO) {
      actualizarJuego(dt);
    } else {
      actualizarParticulas(dt);    // en las pausas las explosiones terminan igual
    }
    dibujarJuego();
    if (pantalla == PANTALLA_CAMBIO_FASE) {
      capaOscura(160);
    } else if (pantalla == PANTALLA_GAMEOVER) {
      capaOscura(170);
    }
  }

  // Los menús se dibujan adaptados al tamaño de la ventana (ver Pantallas)
  empezarDibujoMenu();
  if (pantalla == PANTALLA_MENU) {
    dibujarMenu();
  } else if (pantalla == PANTALLA_PUNTAJES) {
    dibujarPuntajes();
  } else if (pantalla == PANTALLA_PERFILES) {
    dibujarPerfiles();
  } else if (pantalla == PANTALLA_NUEVO_PERFIL) {
    dibujarNuevoPerfil();
  } else if (pantalla == PANTALLA_CAMBIO_FASE) {
    dibujarCambioFase();
  } else if (pantalla == PANTALLA_GAMEOVER) {
    dibujarGameOver();
  }
  terminarDibujoMenu();
}

// cambios de pantalla

void cambiarPantalla(int nueva) {
  // Al entrar a un menú se vuelven a leer los datos de la base
  if (esPantallaDeMenu(nueva)) {
    refrescarDatos();
    if (nueva == PANTALLA_MENU && perfilActual == null) {
      nueva = PANTALLA_PERFILES;   // borraron el perfil actual: hay que elegir otro
    }
  }
  pantalla = nueva;
  momentoCambio = millis();
}

boolean esPantallaDeMenu(int p) {
  return p == PANTALLA_MENU || p == PANTALLA_PERFILES || p == PANTALLA_PUNTAJES;
}

void iniciarPartida() {
  puntaje = 0;
  fase = 1;
  ronda = 1;
  enemigosPartida = 0;
  enemigosPorTipo = new int[3];
  jugador.reiniciarPartida();
  empezarRonda();
}

void empezarRonda() {
  dificultad = (fase - 1) * RONDAS_POR_FASE + ronda;   // 1, 2, 3, 4...
  tiempoRonda = DURACION_RONDA;
  esperaEnemigo = 1;
  enemigos.clear();
  balas.clear();
  drops.clear();
  jugador.reiniciarRonda();
  elegirColoresDeFase();
  cambiarPantalla(PANTALLA_JUEGO);
}

// Se terminó el tiempo de la ronda. Entre rondas no hay pantalla: si queda
// otra ronda en la fase se sigue jugando; si era la última, termina la fase.
void ganarRonda() {
  puntaje = puntaje + PUNTOS_RONDA;
  if (ronda == RONDAS_POR_FASE) {
    ganarFase();
  } else {
    siguienteRonda();
  }
}

// Pasa a la ronda que sigue dentro de la misma fase, sin cortar la acción:
// los enemigos, las balas y los power-ups siguen como estaban
void siguienteRonda() {
  ronda = ronda + 1;
  dificultad = (fase - 1) * RONDAS_POR_FASE + ronda;
  tiempoRonda = DURACION_RONDA;
}

// Se terminó la última ronda: bonus y pantalla de cambio de fase
void ganarFase() {
  puntaje = puntaje + PUNTOS_FASE;
  enemigos.clear();
  balas.clear();
  drops.clear();
  cambiarPantalla(PANTALLA_CAMBIO_FASE);
}

// Se llama al salir de la pantalla de cambio de fase
void siguienteFase() {
  fase = fase + 1;
  ronda = 1;
  empezarRonda();
}

void perderPartida() {
  explosion(jugador.x, jugador.y, color(235, 240, 255), 40);
  guardarPuntaje();
  registrarPartida();              // guarda la partida en la base de datos
  cargarPuntajes();                // el ranking ya incluye esta partida
  cambiarPantalla(PANTALLA_GAMEOVER);
}

void volverAlMenu() {
  fase = 1;
  elegirColoresDeFase();
  enemigos.clear();
  balas.clear();
  drops.clear();
  particulas.clear();
  cambiarPantalla(PANTALLA_MENU);
}

// lógica del juego

void actualizarJuego(float dt) {
  tiempoRonda = tiempoRonda - dt;
  if (tiempoRonda <= 0) {
    ganarRonda();
    return;
  }

  jugador.actualizar(dt);
  crearEnemigos(dt);

  // Enemigos: se mueven, se van por abajo o chocan con la nave
  for (int i = enemigos.size() - 1; i >= 0; i--) {
    Enemigo e = enemigos.get(i);
    e.mover(dt);
    if (e.y > height + 40) {
      // se escapó por abajo sin morir: resta puntos (el puntaje no baja de 0)
      enemigos.remove(i);
      puntaje = max(0, puntaje - PENALIZACION_ENEMIGO);
    } else if (seTocan(e.x, e.y, e.ancho, e.alto, jugador.x, jugador.y, 44, 32)) {
      enemigos.remove(i);
      explosion(e.x, e.y, e.colorEnemigo, 8);
      jugador.recibirGolpe();
    }
  }

  // Balas
  for (int i = balas.size() - 1; i >= 0; i--) {
    Bala b = balas.get(i);
    b.mover(dt);
    if (b.salioDePantalla()) {
      balas.remove(i);
    } else if (b.esEnemiga) {
      if (seTocan(b.x, b.y, 8, 12, jugador.x, jugador.y, 44, 32)) {
        balas.remove(i);
        jugador.recibirGolpe();
      }
    } else if (balaGolpeaEnemigo(b)) {
      balas.remove(i);
    }
  }

  // Drops: caen y la nave los recoge al tocarlos
  for (int i = drops.size() - 1; i >= 0; i--) {
    Drop d = drops.get(i);
    d.mover(dt);
    if (seTocan(d.x, d.y, 32, 32, jugador.x, jugador.y, 44, 32)) {
      jugador.recoger(d);
      drops.remove(i);
    } else if (d.y > height + 20) {
      drops.remove(i);
    }
  }

  actualizarParticulas(dt);
}

// Cada cierto tiempo aparece un enemigo nuevo arriba
void crearEnemigos(float dt) {
  esperaEnemigo = esperaEnemigo - dt;
  if (esperaEnemigo > 0) {
    return;
  }

  // Qué enemigos aparecen depende de la ronda de la fase:
  //   ronda 1: solo débiles (tipo 0)
  //   ronda 2: débiles y medianos (tipo 0 o 1)
  //   ronda 3: todos (tipo 0, 1 o 2)
  // random(ronda) da un número entre 0 y ronda, e int() le saca los decimales
  int tipo = int(random(ronda));
  enemigos.add(new Enemigo(tipo, random(40, width - 40)));
  esperaEnemigo = max(0.35, 1.3 - dificultad * 0.06);
}

// Devuelve true si la bala se tiene que borrar
boolean balaGolpeaEnemigo(Bala b) {
  for (int j = enemigos.size() - 1; j >= 0; j--) {
    Enemigo e = enemigos.get(j);
    if (!b.yaGolpeados.contains(e) && seTocan(b.x, b.y, 6, 16, e.x, e.y, e.ancho, e.alto)) {
      e.vida = e.vida - 1;
      b.yaGolpeados.add(e);
      if (e.vida <= 0) {
        matarEnemigo(j);
      } else {
        explosion(b.x, b.y, e.colorEnemigo, 3);
      }
      if (!b.penetra) {
        return true;
      }
    }
  }
  return false;
}

void matarEnemigo(int indice) {
  Enemigo e = enemigos.get(indice);
  enemigos.remove(indice);
  explosion(e.x, e.y, e.colorEnemigo, 8);
  puntaje = puntaje + 10 * (e.tipo + 1);
  enemigosPartida = enemigosPartida + 1;
  enemigosPorTipo[e.tipo] = enemigosPorTipo[e.tipo] + 1;

  // A veces suelta un drop al azar (los más difíciles, más seguido)
  if (random(1) < 0.15 + 0.1 * e.tipo) {
    drops.add(new Drop(int(random(6)), e.x, e.y));
  }
}

// Choque entre dos rectángulos dados por su centro y su tamaño
boolean seTocan(float x1, float y1, float ancho1, float alto1, float x2, float y2, float ancho2, float alto2) {
  return abs(x1 - x2) < (ancho1 + ancho2) / 2 && abs(y1 - y2) < (alto1 + alto2) / 2;
}
