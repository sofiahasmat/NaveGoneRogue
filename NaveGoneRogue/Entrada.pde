void keyPressed() {
  // Teclas de movimiento (las flechas son teclas "CODED")
  if (key == CODED) {
    if (keyCode == LEFT) {
      izquierda = true;
    }
    if (keyCode == RIGHT) {
      derecha = true;
    }
  } else {
    if (key == 'a' || key == 'A') {
      izquierda = true;
    }
    if (key == 'd' || key == 'D') {
      derecha = true;
    }
    if (key == ' ') {
      disparoTeclado = true;
    }
  }

  // Teclas en los menús. "espera" evita apretar una tecla sin querer
  // justo después de cambiar de pantalla.
  int espera = millis() - momentoCambio;

  if (pantalla == PANTALLA_MENU && espera > 250) {
    if (key == 'p' || key == 'P') {
      cambiarPantalla(PANTALLA_PUNTAJES);
    } else if (key == 'c' || key == 'C') {
      cambiarPantalla(PANTALLA_PERFILES);
    } else {
      iniciarPartida();            // cualquier otra tecla empieza el juego
    }
  } else if (pantalla == PANTALLA_PUNTAJES && espera > 250) {
    cambiarPantalla(PANTALLA_MENU);
  } else if (pantalla == PANTALLA_PERFILES && espera > 250) {
    // Las teclas 1, 2, 3... eligen el perfil de esa posición
    int numero = key - '1';
    if (numero >= 0 && numero < perfiles.size()) {
      elegirPerfil(numero);
    } else if ((key == 'n' || key == 'N') && perfiles.size() < MAX_PERFILES) {
      abrirNuevoPerfil();
    } else if ((key == 'v' || key == 'V') && perfilActual != null) {
      cambiarPantalla(PANTALLA_MENU);
    }
  } else if (pantalla == PANTALLA_NUEVO_PERFIL && espera > 250) {
    escribirNombre();
  } else if (pantalla == PANTALLA_CAMBIO_FASE && espera > 600) {
    if (key == ENTER || key == RETURN) {
      siguienteFase();
    }
  }
}

void keyReleased() {
  if (key == CODED) {
    if (keyCode == LEFT) {
      izquierda = false;
    }
    if (keyCode == RIGHT) {
      derecha = false;
    }
  } else {
    if (key == 'a' || key == 'A') {
      izquierda = false;
    }
    if (key == 'd' || key == 'D') {
      derecha = false;
    }
    if (key == ' ') {
      disparoTeclado = false;
    }
  }
}

void mousePressed() {
  disparoMouse = true;             // mientras se mantiene el clic, la nave dispara

  float centro = width / 2;
  int espera = millis() - momentoCambio;

  if (pantalla == PANTALLA_MENU && espera > 250) {
    if (mouseSobreBoton(centro, 450)) {
      iniciarPartida();
    } else if (mouseSobreBoton(centro, 520)) {
      cambiarPantalla(PANTALLA_PUNTAJES);
    } else if (mouseSobreBoton(centro, 590)) {
      cambiarPantalla(PANTALLA_PERFILES);
    }
  } else if (pantalla == PANTALLA_PUNTAJES && espera > 250) {
    cambiarPantalla(PANTALLA_MENU);
  } else if (pantalla == PANTALLA_PERFILES && espera > 250) {
    int elegido = perfilBajoMouse();
    if (elegido >= 0) {
      elegirPerfil(elegido);
    } else if (perfiles.size() < MAX_PERFILES && mouseSobreBoton(170, 725)) {
      abrirNuevoPerfil();
    } else if (perfilActual != null && mouseSobreBoton(430, 725)) {
      cambiarPantalla(PANTALLA_MENU);
    }
  } else if (pantalla == PANTALLA_NUEVO_PERFIL && espera > 250) {
    if (mouseSobreBoton(centro, 470)) {
      confirmarNuevoPerfil();
    } else if (perfiles.size() > 0 && mouseSobreBoton(centro, 540)) {
      cambiarPantalla(PANTALLA_PERFILES);
    }
  } else if (pantalla == PANTALLA_CAMBIO_FASE && espera > 600) {
    siguienteFase();
  } else if (pantalla == PANTALLA_GAMEOVER && espera > 800) {
    volverAlMenu();
  }
}

void mouseReleased() {
  disparoMouse = false;
}
