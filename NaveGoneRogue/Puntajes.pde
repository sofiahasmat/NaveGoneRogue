// Arma el ranking al abrir el juego y después de cada partida
void cargarPuntajes() {
  for (int i = 0; i < mejoresPuntajes.length; i++) {
    mejoresPuntajes[i] = 0;
    nombresRanking[i] = "";
  }

  for (int k = 0; k < perfiles.size(); k++) {
    Perfil p = perfiles.get(k);
    // Buscamos el primer lugar donde este récord es mayor
    for (int i = 0; i < mejoresPuntajes.length; i++) {
      if (p.puntajeMaximo > mejoresPuntajes[i]) {
        // Corremos los más bajos un lugar hacia abajo
        for (int j = mejoresPuntajes.length - 1; j > i; j--) {
          mejoresPuntajes[j] = mejoresPuntajes[j - 1];
          nombresRanking[j] = nombresRanking[j - 1];
        }
        mejoresPuntajes[i] = p.puntajeMaximo;
        nombresRanking[i] = p.nombre;
        break;
      }
    }
  }
}

// Se llama cuando termina la partida, ANTES de guardarla:
// es récord general si supera al primero del ranking
void guardarPuntaje() {
  nuevoRecord = puntaje > mejoresPuntajes[0];
}
