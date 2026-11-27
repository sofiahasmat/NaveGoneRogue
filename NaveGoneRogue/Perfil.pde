//  se guardan en el archivo data/perfiles.txt (ver Perfiles).
class Perfil {
  String nombre;
  int puntajeMaximo;           // su mejor puntaje
  int enemigosMatados;         // enemigos que destruyó en total
  int partidas;                // cuántas veces jugó

  Perfil(String tempNombre) {
    nombre = tempNombre;
    puntajeMaximo = 0;
    enemigosMatados = 0;
    partidas = 0;
  }
}
