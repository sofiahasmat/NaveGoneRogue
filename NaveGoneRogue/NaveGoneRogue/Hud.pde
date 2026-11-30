color COLOR_HUD = color(255);
final int TAMANO_HUD = 18;

void dibujarHud() {
  // Puntaje arriba al centro
  textAlign(CENTER, TOP);
  textoConSombra(nf(puntaje, 6), width / 2, 12, COLOR_HUD, TAMANO_HUD);

  // Tiempo restante arriba a la derecha
  int segundos = max(0, ceil(tiempoRonda));
  textAlign(RIGHT, TOP);
  textoConSombra(segundos + "s", width - 14, 12, COLOR_HUD, TAMANO_HUD);

  // Arriba a la izquierda: fase y ronda
  textAlign(LEFT, TOP);
  textoConSombra("FASE " + fase + " - RONDA " + ronda + "/" + RONDAS_POR_FASE, 14, 12, COLOR_HUD, TAMANO_HUD);

  // Debajo, cada estadística con el ícono de su drop
  filaEstadistica(DROP_ESCUDO, "x" + jugador.escudo, 40);
  filaEstadistica(DROP_DISPARO, "x" + nf(jugador.multDisparo, 1, 2), 66);
  filaEstadistica(DROP_VELOCIDAD, "x" + nf(jugador.multVelocidad, 1, 2), 92);
}

// Una fila del HUD: ícono a la izquierda y el valor al lado
void filaEstadistica(int tipoDrop, String valor, float y) {
  dibujarDrop(tipoDrop, 24, y + 10, 20);
  textAlign(LEFT, TOP);
  textoConSombra(valor, 42, y, COLOR_HUD, TAMANO_HUD);
}
