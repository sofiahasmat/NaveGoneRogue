class Enemigo {
  int tipo;
  int vida;
  float x, y;
  float xInicial;              // centro del zigzag
  float velocidad;             // qué tan rápido baja
  float angulo;                // se usa para el movimiento en zigzag
  float esperaDisparo;         // segundos que faltan para su próximo disparo
  float ancho, alto;           // tamaño en pantalla
  PImage img;                  // su sprite
  color colorEnemigo;          // color de sus explosiones

  Enemigo(int tempTipo, float tempX) {
    tipo = tempTipo;
    x = tempX;
    y = -30;                   // empieza justo arriba de la pantalla
    angulo = random(TWO_PI);
    esperaDisparo = random(1.0, 2.5);

    if (tipo == 0) {
      vida = 1;
      velocidad = 70 + 6 * dificultad;
      ancho = 36;
      alto = 30;
      img = imgBasico;
      colorEnemigo = color(80, 225, 100);
    } else if (tipo == 1) {
      vida = 2;
      velocidad = 80 + 6 * dificultad;
      ancho = 44;
      alto = 44;
      img = imgZigzag;
      colorEnemigo = color(190, 90, 255);
      x = constrain(x, 100, width - 100);      // que el zigzag no se salga
    } else {
      vida = 4 + dificultad / 6;               // el tanque tiene más vida en rondas altas
      velocidad = 45 + 3 * dificultad;
      ancho = 45;
      alto = 42;
      img = imgTanque;
      colorEnemigo = color(255, 145, 50);
    }

    velocidad = min(velocidad, 220);           // tope de velocidad
    xInicial = x;
  }

  void mover(float dt) {
    y = y + velocidad * dt;
    angulo = angulo + 3 * dt;
    if (tipo == 1) {
      x = xInicial + sin(angulo) * 70;
    }

    // Los zigzag y los tanques disparan, pero solo en la parte de arriba
    if (tipo > 0 && y > 0 && y < height * 0.6) {
      esperaDisparo = esperaDisparo - dt;
      if (esperaDisparo <= 0) {
        disparar();
        if (tipo == 1) {
          esperaDisparo = random(2.0, 3.5);
        } else {
          esperaDisparo = random(1.4, 2.4);
        }
      }
    }
  }

  void disparar() {
    float velocidadBala = min(220 + 5 * dificultad, 400);
    balas.add(new Bala(x, y + alto / 2, velocidadBala, true, false));
  }

  void dibujar() {
    dibujarSprite(img, x, y, ancho, alto);
  }
}
