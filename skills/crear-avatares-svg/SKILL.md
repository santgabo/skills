---
name: crear-avatares-svg
description: Crear avatares y familias de bots en SVG editable con figuras geométricas expresivas, ojos simples y profundidad sugerida por la perspectiva o la superposición. Usar para mascotas minimalistas tipo Grokbot, retratos de personajes con ojos de cápsula y variaciones de un avatar en este estilo.
---

# Crear avatares SVG

Dibujar cada avatar como vector nativo. Partir del tema, carácter y gesto que pide la persona. Si solo da un tema, elegir una silueta y una dirección de mirada y avanzar. Conservar los rasgos que identifiquen a un personaje cuando se pidan variantes. Para un sujeto nuevo, diseñar una silueta propia.

## Elegir la composición

- **Bot geométrico.** Construir una sola masa reconocible, por ejemplo una cuña redondeada, un disco achatado, un canto rodado o una nube de pocos lóbulos. Usar un color protagonista y dos ojos claros sobre un tono intenso. Tomar [Brisa](assets/brisa.svg) como ejemplo de volumen con un solo relleno corporal.
- **Bot con faceta.** Añadir un único plano lateral de la misma familia de color cuando importe mostrar grosor o un pliegue. Hacer que el plano nazca y termine en cambios de dirección del contorno. Consultar [Sonda](assets/sonda.svg) para ver cómo encajan ambos planos.
- **Retrato.** Construir una cabeza compacta, mejillas suaves y dos ojos oscuros sobre piel más clara. Dibujar de atrás hacia delante: pelo posterior o cuello, rostro, ojos y mechón o ala del sombrero. Elegir el detalle que identifica al sujeto, por ejemplo un peinado, tocado, prenda u objeto. Hacerlo reconocible por su forma exterior; si hay un objeto, puede tapar una esquina inferior del busto. Ver las capas en [Cartógrafa](assets/cartografa.svg).

## Dar volumen y carácter

1. Decidir hacia dónde gira o se inclina el personaje. Trazar el cuerpo en una caja de 256 × 256 con aire alrededor. Descentrar el pico, achatar un borde o desplazar la parte más ancha para acompañar el gesto. Mirar la silueta sola antes de colocar los ojos.
2. Para una vista de tres cuartos, desplazar **la pareja completa de ojos** hacia el borde al que mira. Comprimir el ojo pegado a ese borde y dejar más superficie libre del lado opuesto. Como punto de partida, usar el ojo lejano al 65–85 % del ancho del cercano. En posición frontal, igualarlos. Para una mirada elevada, subir la pareja y arquear ligeramente su eje. Para una mirada serena, usar una pareja más horizontal y estable. Mantener un hueco visible entre ambos.
3. Usar cápsulas redondeadas u óvalos de relleno sólido. Prescindir por defecto de boca, nariz, pupilas y contorno exterior. Comprobar el contraste de los ojos con la piel o el cuerpo, sobre todo al usar colores claros.
4. Conseguir profundidad primero con forma y posición. En un retrato, hacer que el ala del sombrero tape la frente, el pelo asome por detrás o una prenda se meta debajo del mentón. Usar una segunda tinta plana solo cuando describa una cara lateral o un solape concreto. Mantener el acabado mate y los bordes limpios. Reservar degradados, brillos, biseles y sombras proyectadas para peticiones expresas.
5. Para una colección, conservar el tipo de ojos, el acabado y el peso visual. Variar la silueta, la orientación y la distribución de masas. Al ver todos los avatares del mismo color, cada uno debería seguir siendo identificable. En variantes del mismo personaje, conservar su silueta distintiva y cambiar solo lo pedido.

## Construir y entregar

- Escribir SVG autónomo con `viewBox`, fondo transparente por defecto y `<title>` descriptivo. Agrupar bajo `<g>` las partes que se editarán juntas. Preferir unos pocos `path`, `rect`, `ellipse` o `circle` con rellenos explícitos. Prefijar los identificadores por personaje.
- Abrir el ejemplo más próximo si hace falta consultar proporciones. Redibujar las curvas y la composición para el encargo. Los ejemplos son puntos de partida, y la skill también admite otras formas y personajes.
- Si hay un visor disponible, renderizar cada SVG a tamaño de trabajo y a 32–48 px. Si solo se puede generar texto, revisar las coordenadas y entregar el código SVG completo en un bloque de código. Comprobar que se distingan los dos ojos, la dirección de la mirada y el rasgo principal, que los márgenes estén libres y que el fondo sea el pedido. Engrosar, mover o eliminar los detalles que se pierdan. Comprobar que el XML sea válido y que el dibujo carezca de imágenes rasterizadas o dependencias externas.
- Entregar el archivo `.svg` editable por personaje. Añadir una composición compartida si la persona la pide. Si solicita código, incluir el SVG completo.
