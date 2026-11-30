//  Un perfil es una fila de la vista vista_perfil de la base de datos (ver Perfiles).
class Perfil {
  int id;                      // id_perfil en la base (-1 = no está guardado en la base)
  String nombre;
  int puntajeMaximo;           // su mejor puntaje
  int enemigosMatados;         // enemigos que destruyó en total
  int partidas;                // cuántas veces jugó

  Perfil(String tempNombre) {
    id = -1;
    nombre = tempNombre;
    puntajeMaximo = 0;
    enemigosMatados = 0;
    partidas = 0;
  }

  // Copia los datos de otro perfil (el que devuelve la base)
  void copiarDatos(Perfil otro) {
    id = otro.id;
    nombre = otro.nombre;
    puntajeMaximo = otro.puntajeMaximo;
    enemigosMatados = otro.enemigosMatados;
    partidas = otro.partidas;
  }
}
