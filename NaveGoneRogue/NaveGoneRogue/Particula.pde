class Particula {
  float x, y;
  float velX, velY;
  float vida;                  // segundos que le quedan antes de desaparecer
  color colorParticula;

  Particula(float tempX, float tempY, color tempColor) {
    x = tempX;
    y = tempY;
    colorParticula = tempColor;

    // Sale en una dirección al azar
    float angulo = random(TWO_PI);
    float velocidad = random(60, 180);
    velX = cos(angulo) * velocidad;
    velY = sin(angulo) * velocidad;
    vida = 0.4;
  }

  void mover(float dt) {
    x = x + velX * dt;
    y = y + velY * dt;
    vida = vida - dt;
  }

  void dibujar() {
    noStroke();
    fill(colorParticula, vida / 0.4 * 255);   // se va desvaneciendo
    rect(x - 2, y - 2, 4, 4);
  }
}

// Crea varias partículas juntas en un punto
void explosion(float x, float y, color c, int cantidad) {
  for (int i = 0; i < cantidad; i++) {
    particulas.add(new Particula(x, y, c));
  }
}

// Mueve todas las partículas y borra las que ya terminaron
void actualizarParticulas(float dt) {
  for (int i = particulas.size() - 1; i >= 0; i--) {
    Particula p = particulas.get(i);
    p.mover(dt);
    if (p.vida <= 0) {
      particulas.remove(i);
    }
  }
}
