// Pantallas
final int PANTALLA_MENU = 0;
final int PANTALLA_JUEGO = 1;
final int PANTALLA_CAMBIO_FASE = 2;
final int PANTALLA_GAMEOVER = 3;
final int PANTALLA_PUNTAJES = 4;
final int PANTALLA_PERFILES = 5;
final int PANTALLA_NUEVO_PERFIL = 6;

int pantalla = PANTALLA_MENU;
int momentoCambio = 0;             // millis() del último cambio de pantalla

// Tipos de drop: 0 a 2 son power-ups (temporales), 3 a 5 son mejoras (permanentes)
final int DROP_DOBLE = 0;
final int DROP_PENETRA = 1;
final int DROP_VELOZ = 2;
final int DROP_DISPARO = 3;
final int DROP_VELOCIDAD = 4;
final int DROP_ESCUDO = 5;

// Reglas del juego
final int RONDAS_POR_FASE = 3;
final float DURACION_RONDA = 45;   // segundos (una fase son RONDAS_POR_FASE rondas seguidas)
final float DURACION_POWERUP = 8;  // segundos
final int PUNTOS_RONDA = 100;
final int PUNTOS_FASE = 500;
final int PENALIZACION_ENEMIGO = 25;      // puntos que se pierden por cada enemigo que se escapa por abajo
final float AUMENTO_VELOCIDAD = 0.10;     // cuánto sube la velocidad de la nave con cada mejora
final int MAX_PERFILES = 8;
final int MAX_NOMBRE = 12;                // letras máximas del nombre de un perfil

// Estado de la partida
int puntaje = 0;
int fase = 1;
int ronda = 1;
int dificultad = 1;                // sube en cada ronda
float tiempoRonda = 0;
float esperaEnemigo = 0;
boolean nuevoRecord = false;
boolean nuevoRecordPersonal = false;
int enemigosPartida = 0;           // enemigos que mató en esta partida
int[] enemigosPorTipo = new int[3]; // lo mismo, separado por tipo (0 básico, 1 zigzag, 2 tanque)
int[] mejoresPuntajes = new int[10];       // ranking (se arma con los perfiles)
String[] nombresRanking = new String[10];  // de quién es cada puntaje del ranking

// Perfiles (se guardan en data/perfiles.txt, ver Perfiles)
ArrayList<Perfil> perfiles = new ArrayList<Perfil>();
Perfil perfilActual = null;        // el perfil que está jugando
String nombreNuevo = "";           // lo que se va escribiendo al crear un perfil
String mensajePerfil = "";         // avisos al crear un perfil (nombre repetido, etc.)

// Objetos del juego
Jugador jugador;
ArrayList<Enemigo> enemigos = new ArrayList<Enemigo>();
ArrayList<Bala> balas = new ArrayList<Bala>();
ArrayList<Drop> drops = new ArrayList<Drop>();
ArrayList<Particula> particulas = new ArrayList<Particula>();

// Teclas y mouse
boolean izquierda = false;
boolean derecha = false;
boolean disparoTeclado = false;
boolean disparoMouse = false;

int ultimoMillis = 0;
