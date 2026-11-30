class Jugador {
  float x, y;
  int escudo;                  
  float multDisparo;           // velocidad de disparo (1.00 = normal)
  float multVelocidad;         // velocidad de la nave (1.00 = normal)

  // Power-ups: segundos que les quedan (0 = apagado)
  float tiempoDoble;
  float tiempoPenetra;
  float tiempoVeloz;

  float esperaDisparo;         // segundos que faltan para poder disparar otra vez
  float inmune;                // segundos de protección después de un golpe

  Jugador() {
    y = height - 70;
    reiniciarPartida();
  }

  // Al empezar una partida nueva se pierde todo (es un roguelike)
  void reiniciarPartida() {
    escudo = 3;
    multDisparo = 1;
    multVelocidad = 1;
    reiniciarRonda();
  }

  // Al empezar cada fase se apagan los power-ups, pero las mejoras se mantienen
  void reiniciarRonda() {
    x = width / 2;
    tiempoDoble = 0;
    tiempoPenetra = 0;
    tiempoVeloz = 0;
    esperaDisparo = 0;
    inmune = 0;
  }

  void actualizar(float dt) {
    // Movimiento: 300 es la velocidad base, y se multiplica por las mejoras
    float velocidad = 300 * multVelocidad;
    if (tiempoVeloz > 0) {
      velocidad = velocidad * 1.6;
    }
    if (izquierda) {
      x = x - velocidad * dt;
    }
    if (derecha) {
      x = x + velocidad * dt;
    }
    x = constrain(x, 30, width - 30);          // no se sale de la pantalla

    // Los power-ups se van gastando (max evita que baje de 0)
    tiempoDoble = max(0, tiempoDoble - dt);
    tiempoPenetra = max(0, tiempoPenetra - dt);
    tiempoVeloz = max(0, tiempoVeloz - dt);
    inmune = max(0, inmune - dt);

    // Disparo
    esperaDisparo = esperaDisparo - dt;
    if ((disparoTeclado || disparoMouse) && esperaDisparo <= 0) {
      disparar();
      esperaDisparo = 0.32 / multDisparo;       // más multDisparo = dispara más seguido
    }
  }

  void disparar() {
    boolean penetra = tiempoPenetra > 0;
    if (tiempoDoble > 0) {
      balas.add(new Bala(x - 10, y - 20, -560, false, penetra));
      balas.add(new Bala(x + 10, y - 20, -560, false, penetra));
    } else {
      balas.add(new Bala(x, y - 20, -560, false, penetra));
    }
  }

  // Un disparo o un enemigo tocó la nave
  void recibirGolpe() {
    if (pantalla != PANTALLA_JUEGO || inmune > 0) {
      return;
    }
    if (escudo > 0) {
      escudo = escudo - 1;
      inmune = 0.6;
    } else {
      perderPartida();           // sin escudo, un golpe es mortal
    }
  }

  // La nave tocó un drop que venía cayendo
  void recoger(Drop d) {
    explosion(x, y - 10, color(255, 255, 120), 10);

    if (d.tipo == DROP_DOBLE) {
      tiempoDoble = DURACION_POWERUP;
    } else if (d.tipo == DROP_PENETRA) {
      tiempoPenetra = DURACION_POWERUP;
    } else if (d.tipo == DROP_VELOZ) {
      tiempoVeloz = DURACION_POWERUP;
    } else if (d.tipo == DROP_DISPARO) {
      multDisparo = min(3.0, multDisparo + 0.15);
    } else if (d.tipo == DROP_VELOCIDAD) {
      multVelocidad = multVelocidad + AUMENTO_VELOCIDAD;
    } else if (d.tipo == DROP_ESCUDO) {
      escudo = min(9, escudo + 1);
    }
  }

  void dibujar() {
    // Mientras está inmune, la nave parpadea
    if (inmune == 0 || (millis() / 80) % 2 == 0) {
      dibujarSprite(imgNave, x, y, 48, 48);
    }

    // Círculo azul alrededor de la nave mientras tenga escudo
    if (escudo > 0) {
      noFill();
      stroke(90, 170, 255, 200);
      strokeWeight(3);
      ellipse(x, y, 70, 70);
      noStroke();
    }
  }
}
