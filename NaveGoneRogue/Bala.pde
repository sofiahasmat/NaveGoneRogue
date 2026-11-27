class Bala {
  float x, y;
  float velocidadY;            // negativa = sube, positiva = baja
  boolean esEnemiga;
  boolean penetra;             // si es true, atraviesa a los enemigos

  // Enemigos que esta bala ya golpeó (para no pegarles dos veces)
  ArrayList<Enemigo> yaGolpeados = new ArrayList<Enemigo>();

  Bala(float tempX, float tempY, float tempVelocidad, boolean tempEnemiga, boolean tempPenetra) {
    x = tempX;
    y = tempY;
    velocidadY = tempVelocidad;
    esEnemiga = tempEnemiga;
    penetra = tempPenetra;
  }

  void mover(float dt) {
    y = y + velocidadY * dt;
  }

  boolean salioDePantalla() {
    return y < -30 || y > height + 30;
  }

  void dibujar() {
    if (esEnemiga) {
      dibujarSprite(imgBalaEnemiga, x, y, 8, 12);
    } else {
      dibujarSprite(imgBalaJugador, x, y, 6, 16);
    }
  }
}
