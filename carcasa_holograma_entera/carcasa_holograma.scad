// Carcasa pantalla holograma - Alberto
// Medidas en mm. Cambia estas variables y vuelve a renderizar.
//
// El panel entra al revés: el borde de 35 cm con los flex va hacia abajo,
// dentro de la caja, y el cristal queda de pie entre dos guías.
// Como 37 cm no cabe en casi ninguna impresora, todo se parte en dos mitades
// (izquierda y derecha). La tapa además se parte en delantera y trasera,
// para cerrarla alrededor de los flex sin tener que pasar la placa por la ranura.

largo_panel        = 350;  // borde del panel donde están los flex
grosor_panel       = 1;    // cristal medido
holgura_ranura     = 1;    // juego extra (rellenar con fieltro o goma)

margen_lateral     = 6;    // espacio entre el canto del panel y la pared
grosor_pared       = 3;
ancho_caja         = largo_panel + 2*margen_lateral + 2*grosor_pared; // 368
fondo_caja         = 220;  // 22 cm
alto_caja          = 50;   // 5 cm

alto_guias         = 40;   // lo que suben las guías que sujetan el panel
grosor_guia        = 4;

hueco_cables_ancho = 60;   // hueco trasero para corriente y HDMI
hueco_cables_alto  = 25;
diametro_tornillo  = 3.2;  // M3 para unir las mitades
diametro_cable_alimentacion = 40; // 2 cm de radio, lateral derecho

pieza = "todo";  // "caja_izq", "caja_der", "tapa_del_izq", "tapa_del_der",
                 // "tapa_tras_izq", "tapa_tras_der" o "todo"
                 // Piezas enteras, sin partir: "caja_entera", "tapa_delantera_entera",
                 // "tapa_trasera_entera" y "montaje_completo" (solo referencia)

ancho_ranura  = largo_panel + holgura_ranura;
grosor_ranura = grosor_panel + holgura_ranura;
mitad_x       = ancho_caja/2;
centro_y      = fondo_caja/2;
alto_reborde  = 3;

// ---------- CIERRE A PRESIÓN ----------
// En las paredes delantera y trasera hay lengüetas flexibles (dos cortes verticales
// en la pared) con un gancho arriba. La tapa entra empujando y queda enganchada
// debajo del gancho. Para abrir: empuja la lengüeta hacia fuera y levanta la tapa.
ancho_lengueta_cierre   = 16;
alto_lengueta_cierre    = 25;  // cuanto más alta, más flexible
ancho_corte_lengueta    = 1.2;
saliente_gancho_cierre  = 2;   // lo que el gancho monta sobre la tapa
alto_gancho_cierre      = 3;
posiciones_x_cierres    = [ancho_caja/4, 3*ancho_caja/4]; // una por cada trozo de tapa
z_cara_superior_tapa    = alto_caja - alto_gancho_cierre; // la tapa queda bajo el gancho
z_apoyo_tapa            = z_cara_superior_tapa - grosor_pared; // donde apoya la tapa

module cortes_lenguetas_cierre() {
  for (x=posiciones_x_cierres, y=[-1, fondo_caja-grosor_pared-5])
    for (borde=[x-ancho_lengueta_cierre/2-ancho_corte_lengueta, x+ancho_lengueta_cierre/2])
      translate([borde, y, alto_caja-alto_lengueta_cierre])
        cube([ancho_corte_lengueta, grosor_pared+6, alto_lengueta_cierre+1]);
  // quita el reborde de apoyo detrás de cada lengüeta para que pueda doblarse
  for (x=posiciones_x_cierres, y=[grosor_pared-0.1, fondo_caja-grosor_pared-5])
    translate([x-ancho_lengueta_cierre/2-ancho_corte_lengueta, y, z_apoyo_tapa-alto_reborde-1])
      cube([ancho_lengueta_cierre+2*ancho_corte_lengueta, 5.2, alto_reborde+2]);
}

module ganchos_cierre() {
  for (x=posiciones_x_cierres) {
    x_inicio = x-ancho_lengueta_cierre/2+0.5;
    largo    = ancho_lengueta_cierre-1;
    // pared delantera: el gancho sale hacia dentro (+y)
    hull() {
      translate([x_inicio, grosor_pared-0.5, z_cara_superior_tapa])
        cube([largo, saliente_gancho_cierre+0.5, 0.01]);
      translate([x_inicio, grosor_pared-0.5, alto_caja-0.01]) cube([largo, 0.51, 0.01]);
    }
    // pared trasera: el gancho sale hacia dentro (-y)
    hull() {
      translate([x_inicio, fondo_caja-grosor_pared-saliente_gancho_cierre, z_cara_superior_tapa])
        cube([largo, saliente_gancho_cierre+0.5, 0.01]);
      translate([x_inicio, fondo_caja-grosor_pared-0.01, alto_caja-0.01]) cube([largo, 0.51, 0.01]);
    }
  }
}

module caja_entera() {
  difference() {
    union() {
      difference() {
        cube([ancho_caja, fondo_caja, alto_caja]);
        translate([grosor_pared, grosor_pared, grosor_pared])
          cube([ancho_caja-2*grosor_pared, fondo_caja-2*grosor_pared, alto_caja]);
      }
      // reborde interior donde apoya la tapa
      translate([grosor_pared, grosor_pared, z_apoyo_tapa-alto_reborde])
        difference() {
          cube([ancho_caja-2*grosor_pared, fondo_caja-2*grosor_pared, alto_reborde]);
          translate([4,4,-1]) cube([ancho_caja-2*grosor_pared-8, fondo_caja-2*grosor_pared-8, alto_reborde+2]);
        }
    }
    // hueco de cables en la pared trasera (HDMI), lejos de los cierres
    translate([mitad_x+16, fondo_caja-grosor_pared-1, grosor_pared+5])
      cube([hueco_cables_ancho, grosor_pared+2, hueco_cables_alto]);
    // agujero del cable de alimentación en el lateral derecho
    translate([ancho_caja-grosor_pared-1, fondo_caja-30, 23.5])
      rotate([0,90,0]) cylinder(d=diametro_cable_alimentacion, h=grosor_pared+2, $fn=40);
    // rejillas de ventilación en los laterales
    for (lado=[-1, ancho_caja-grosor_pared-1], i=[0:6])
      translate([lado, 40+i*20, alto_caja*0.3]) cube([grosor_pared+2, 8, alto_caja*0.4]);
    cortes_lenguetas_cierre();
  }
  ganchos_cierre();
}

// pestañas atornilladas en la unión de las dos mitades (suelo y pared delantera/trasera)
module pestanas_union(lado) { // lado = -1 izquierda, 1 derecha
  for (y=[30, fondo_caja-30])
    translate([mitad_x + (lado<0 ? 0 : -12), y-10, grosor_pared])
      difference() {
        cube([12, 20, 4]);
        translate([lado<0 ? 4 : 8, 10, -1]) cylinder(d=diametro_tornillo, h=6, $fn=24);
      }
}
module agujeros_union() {
  for (y=[30, fondo_caja-30], x=[mitad_x-8, mitad_x+8])
    translate([x, y, -1]) cylinder(d=diametro_tornillo, h=grosor_pared+6, $fn=24);
}

module caja_mitad(lado) {
  difference() {
    union() {
      intersection() {
        caja_entera();
        translate([lado<0 ? -1 : mitad_x, -1, -1]) cube([mitad_x+1, fondo_caja+2, alto_caja+2]);
      }
      // la pestaña de cada mitad se mete bajo la otra mitad
      intersection() {
        pestanas_union(-lado);
        translate([lado<0 ? 0 : mitad_x-12, 0, 0]) cube([mitad_x+12, fondo_caja, alto_caja]);
      }
    }
    agujeros_union();
  }
}

// ---------- TAPA ----------
ancho_tapa = ancho_caja - 2*grosor_pared - 0.6;
fondo_tapa = fondo_caja - 2*grosor_pared - 0.6;
x0_tapa = grosor_pared + 0.3;
y0_tapa = grosor_pared + 0.3;

module tapa_media(delante) { // delante=true: parte delantera de la ranura
  y_ini = delante ? y0_tapa : centro_y + grosor_ranura/2;
  y_fin = delante ? centro_y - grosor_ranura/2 : y0_tapa + fondo_tapa;
  x_ini_guia = (ancho_caja-ancho_ranura)/2 - grosor_guia;
  union() {
    translate([x0_tapa, y_ini, 0]) cube([ancho_tapa, y_fin-y_ini, grosor_pared]);
    // guía larga junto a la ranura
    translate([x_ini_guia, delante ? y_fin-grosor_guia : y_ini, 0])
      cube([ancho_ranura+2*grosor_guia, grosor_guia, alto_guias]);
    // topes de los cantos del panel (media anchura de ranura en cada pieza)
    for (x=[x_ini_guia, x_ini_guia+grosor_guia+ancho_ranura])
      translate([x, delante ? y_fin : y_ini-grosor_ranura/2, 0])
        cube([grosor_guia, grosor_ranura/2, alto_guias]);
  }
}

module tapa_pieza(delante, lado) {
  intersection() {
    tapa_media(delante);
    translate([lado<0 ? -1 : mitad_x, -1, -1]) cube([mitad_x+1, fondo_caja+2, alto_guias+2]);
  }
}

// ---------- SALIDA ----------
if      (pieza=="caja_entera")           caja_entera();
else if (pieza=="tapa_delantera_entera") tapa_media(true);
else if (pieza=="tapa_trasera_entera")   tapa_media(false);
else if (pieza=="montaje_completo") {
  caja_entera();
  translate([0,0,z_apoyo_tapa]) { tapa_media(true); tapa_media(false); }
}
else if      (pieza=="caja_izq")      caja_mitad(-1);
else if (pieza=="caja_der")      caja_mitad(1);
else if (pieza=="tapa_del_izq")  tapa_pieza(true, -1);
else if (pieza=="tapa_del_der")  tapa_pieza(true, 1);
else if (pieza=="tapa_tras_izq") tapa_pieza(false, -1);
else if (pieza=="tapa_tras_der") tapa_pieza(false, 1);
else {
  color("SteelBlue") { caja_mitad(-1); caja_mitad(1); }
  translate([0,0,z_apoyo_tapa]) color("LightSteelBlue") {
    tapa_pieza(true,-1); tapa_pieza(true,1); tapa_pieza(false,-1); tapa_pieza(false,1);
  }
  // panel de referencia (no se imprime)
  color("White", 0.35)
    translate([(ancho_caja-largo_panel)/2, centro_y-grosor_panel/2, z_apoyo_tapa-10])
      cube([largo_panel, grosor_panel, 210]);
}
