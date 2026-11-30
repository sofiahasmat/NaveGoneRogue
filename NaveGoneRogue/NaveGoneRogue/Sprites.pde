PImage imgNave;
PImage imgBasico;
PImage imgZigzag;
PImage imgTanque;
PImage imgBalaJugador;
PImage imgBalaEnemiga;
PImage[] imgDrops = new PImage[6];       // uno por cada tipo de drop

void cargarSprites() {
  imgNave = loadImage("nave.png");
  imgBasico = loadImage("alien1.png");
  imgZigzag = loadImage("alien2.png");
  imgTanque = loadImage("alien3.png");
  imgBalaJugador = loadImage("bala_jugador.png");
  imgBalaEnemiga = loadImage("bala_enemiga.png");
  imgDrops[DROP_DOBLE] = loadImage("dobletiro.png");
  imgDrops[DROP_PENETRA] = loadImage("penetracion.png");
  imgDrops[DROP_VELOZ] = loadImage("veltemp.png");
  imgDrops[DROP_DISPARO] = loadImage("aumtVelDisparo.png");
  imgDrops[DROP_VELOCIDAD] = loadImage("velocidad.png");
  imgDrops[DROP_ESCUDO] = loadImage("escudo.png");
}

// Dibuja un sprite con su CENTRO en (x, y)
void dibujarSprite(PImage img, float x, float y, float ancho, float alto) {
  image(img, x - ancho / 2, y - alto / 2, ancho, alto);
}

// Dibuja el ícono de un drop con su centro en (x, y).
// Se usa para los drops que caen y para los íconos del HUD.
void dibujarDrop(int tipo, float x, float y, float tamano) {
  dibujarSprite(imgDrops[tipo], x, y, tamano, tamano);
}
