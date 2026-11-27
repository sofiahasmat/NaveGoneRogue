color colorFondo;

// Estrellas: cada una tiene su posición, velocidad, tamaño y brillo
float[] estrellaX = new float[60];
float[] estrellaY = new float[60];
float[] estrellaVelocidad = new float[60];
float[] estrellaTamano = new float[60];
float[] estrellaBrillo = new float[60];

void elegirColoresDeFase() {
  int tipo = (fase - 1) % 3;         // da 0, 1 o 2 y se repite

  if (tipo == 0) {                   // fase azul
    colorFondo = color(10, 10, 34);
  } else if (tipo == 1) {            // fase roja
    colorFondo = color(30, 8, 14);
  } else {                           // fase verde
    colorFondo = color(6, 24, 20);
  }
}

void crearEstrellas() {
  for (int i = 0; i < estrellaX.length; i++) {
    int capa = i % 3;                // 3 capas: lejos (0), medio (1) y cerca (2)
    estrellaX[i] = random(width);
    estrellaY[i] = random(height);
    estrellaVelocidad[i] = 25 + capa * 45;   // las de más cerca van más rápido
    estrellaTamano[i] = 2 + capa;
    estrellaBrillo[i] = 90 + capa * 70;
  }
}

void moverEstrellas(float dt) {
  for (int i = 0; i < estrellaX.length; i++) {
    estrellaY[i] = estrellaY[i] + estrellaVelocidad[i] * dt;
    if (estrellaY[i] > height) {     // cuando sale por abajo, vuelve a aparecer arriba
      estrellaY[i] = -4;
      estrellaX[i] = random(width);
    }
  }
}

void dibujarFondo() {
  background(colorFondo);

  noStroke();
  for (int i = 0; i < estrellaX.length; i++) {
    fill(255, estrellaBrillo[i]);
    rect(estrellaX[i], estrellaY[i], estrellaTamano[i], estrellaTamano[i]);
  }
}
