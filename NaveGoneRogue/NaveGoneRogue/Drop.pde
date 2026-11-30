class Drop {
  int tipo;
  float x, y;

  Drop(int tempTipo, float tempX, float tempY) {
    tipo = tempTipo;
    x = tempX;
    y = tempY;
  }

  void mover(float dt) {
    y = y + 110 * dt;
  }

  void dibujar() {
    dibujarDrop(tipo, x, y, 32);
  }
}
