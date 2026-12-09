# spider-holopanel

Pantalla transparente tipo "holograma" construida a partir de una tele LCD vieja, pensada como panel de control del **rack de móviles** de mi home lab ([spider-server](#relación-con-el-home-lab)).

![Render de la carcasa](imagenes/render_carcasa.png)

## Qué es

Un televisor LCD que ya no servía (no sintoniza los canales actuales) reconvertido en un monitor transparente. Al quitarle la retroiluminación, el panel LCD deja pasar la luz: lo que se pinta en blanco se vuelve transparente y lo oscuro queda "flotando" delante del fondo. El panel va montado de pie sobre una caja impresa en 3D que esconde la electrónica.

Su función dentro del home lab es mostrar el estado de los móviles que hacen de nodos de cómputo (temperatura, si están vivos, etc.), colocados al lado de la pantalla.

## Hardware

| Elemento | Detalle |
|---|---|
| Televisor de origen | OKI V16A-PHDUI (16", HDMI + TDT) |
| Panel LCD | CMO (Chi Mei) M156B1-L01, borde con los flex de 35 cm, cristal de ~1 mm |
| Electrónica | Placa de fuente + inversor CCFL (una sola PCB) y placa principal con entrada HDMI |
| Fuente de imagen | El servidor del home lab, por HDMI |
| Carcasa | Impresa en PETG, diseño paramétrico en OpenSCAD |

## Cómo funciona la transparencia

Un LCD no emite luz: es una "persiana" de cristal líquido entre dos polarizadores que deja pasar más o menos la luz que viene de detrás. Normalmente esa luz la pone la retroiluminación (lámparas CCFL + guía de luz + láminas difusoras).

En este proyecto:

- **Se desmonta el bloque de retroiluminación** (difusor, láminas ópticas y guía de luz) y el panel queda solo, de pie.
- **Los polarizadores se mantienen**: sin ellos el panel no forma imagen visible.
- **El panel es de tipo normally white**: un píxel blanco deja pasar toda la luz, así que en la práctica se ve a través.
- **La luz la pone el entorno** (o una luz blanca detrás), en lugar de las lámparas.

Por eso la interfaz que se muestra en la pantalla se diseña al revés de lo habitual: **fondo blanco puro** (transparente) y datos en negro o colores oscuros.

Detalle a tener en cuenta: la fuente y el inversor de las lámparas van en la misma placa, así que las lámparas siguen conectadas aunque ya no iluminen el panel. Si se desconectan con la tele encendida, el inversor (alta tensión) pita y trabaja en vacío.

## Carcasa

![Vista trasera](imagenes/render_carcasa_trasera.png)

Base de **368 × 220 × 50 mm** donde van las placas. El panel entra **al revés**, con el borde de los flex hacia abajo dentro de la caja, y queda de pie entre dos guías de 40 mm. Así los flex y la electrónica quedan ocultos y la pantalla sale recta de la base.

- **Ranura** de 35 cm para el cristal, con 1 mm de holgura pensada para rellenar con fieltro o goma.
- **Agujero lateral** de 40 mm de diámetro para la alimentación y **hueco trasero** para el HDMI.
- **Rejillas de ventilación** en los laterales.
- **Cierre a presión**: cuatro lengüetas flexibles con gancho en las paredes delantera y trasera. Se abre empujando la lengüeta hacia fuera.
- **Dividida para impresión**: como 37 cm no caben en una impresora normal, la caja va en dos mitades unidas con tornillos M3. La tapa va en cuatro trozos (delantero/trasero × izquierdo/derecho), de modo que se cierra alrededor de los flex sin tener que pasar la placa por la ranura. Ninguna pieza supera 185 × 220 mm.

![Detalle del cierre](imagenes/detalle_cierre.png)

Todas las medidas son variables al principio de `carcasa/carcasa_holograma.scad` (con nombres descriptivos), así que se puede adaptar a otro panel cambiando los valores y volviendo a exportar.

## Relación con el home lab

Este repositorio forma parte de la familia de proyectos **spider-** de mi home lab:

- **[spider-server_S](https://github.com/albertomartii/spider-server_S)**: el servidor (portátil Asus con Ubuntu Server) y sus servicios: AdGuard Home como DNS filtrador, Tailscale como VPN para acceder dentro y fuera de casa y el mapa colaborativo.
- **Rack de móviles**: teléfonos viejos con Termux que actúan como nodos de cómputo, con el servidor como puerta de entrada que reparte el trabajo.
- **spider-holopanel** (este repo): la pantalla física del rack. Se conecta al servidor por HDMI y muestra el estado de los móviles.

```
 móviles (Termux) ──temperatura──▶ spider-server (Ubuntu Server) ──HDMI──▶ spider-holopanel
                                     AdGuard · Tailscale · servicios
```

### Software del panel (en desarrollo)

La parte de software está planteada así, todavía por implementar:

- **En cada móvil**: un script de Termux que envía periódicamente su temperatura y estado al servidor.
- **En el servidor**: una API pequeña que recibe y guarda esos datos.
- **En la pantalla**: una página web con fondo blanco y datos oscuros, abierta a pantalla completa en un navegador en modo kiosco (Ubuntu Server no trae escritorio, así que se usa un entorno gráfico mínimo solo para eso).

## Estructura del repositorio

```
spider-holopanel/
├── README.md
├── carcasa/
│   ├── carcasa_holograma.scad   # modelo paramétrico
│   └── stl/                     # 6 piezas listas para imprimir
└── imagenes/                    # renders del modelo
```

## Estado

- [x] Panel desmontado y funcionando sin retroiluminación
- [x] Transparencia comprobada (zonas blancas totalmente transparentes)
- [x] Carcasa diseñada (OpenSCAD) y exportada a STL
- [ ] Carcasa impresa y montada
- [ ] Software de monitorización de los móviles

---

Proyecto de [Alberto](https://github.com/albertomartii).
