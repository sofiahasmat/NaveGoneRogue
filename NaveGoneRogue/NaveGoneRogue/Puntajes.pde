// Ranking de los 10 mejores: se lee de la base de datos (vista_ranking).
// Sin base de datos, se arma con los perfiles en memoria.
void cargarPuntajes() {
  for (int i = 0; i < mejoresPuntajes.length; i++) {
    mejoresPuntajes[i] = 0;
    nombresRanking[i] = "";
  }

  if (conexion == null) {
    rankingEnMemoria();
    return;
  }

  try {
    Statement consulta = conexion.createStatement();
    ResultSet fila = consulta.executeQuery(
      "SELECT nombre, puntaje_maximo FROM vista_ranking ORDER BY puesto, nombre LIMIT " + mejoresPuntajes.length);
    int i = 0;
    while (fila.next()) {
      nombresRanking[i] = fila.getString("nombre");
      mejoresPuntajes[i] = fila.getInt("puntaje_maximo");
      i++;
    }
    consulta.close();
  } catch (SQLException e) {
    println("Error al leer el ranking: " + e.getMessage());
  }
}

// Sin base de datos: ordena los perfiles por récord
void rankingEnMemoria() {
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
