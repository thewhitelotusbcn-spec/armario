# Guía: dataset y clon de voz propia para "Mohair"

Objetivo: convertir la toma guía (la voz que genera Suno, o una maqueta cantada por ti) a **tu propia voz** mediante conversión singing voice-to-voice (SVC).

**Regla del proyecto.** Solo se entrena con tu voz (grabada desde cero o extraída de tus propias maquetas y canciones) o con modelos libres de regalías cuya licencia hayas verificado. No se incluyen pasos ni modelos para clonar voces de terceros sin permiso. Si en algún momento usas un modelo público, guarda en `dataset/` un archivo `LICENCIA_MODELO.txt` con el enlace a la licencia y la fecha de consulta.

Flujo completo:

```
tu voz (raw) -> scripts/preparar_audio.sh --dataset -> dataset/clean/ -> entrenamiento (Kits AI o Applio/RVC)
toma guía Suno -> scripts/preparar_audio.sh --guia -> audio/out/ -> conversión con tu modelo -> mezcla
```

---

## Modo 1: grabar desde cero sin equipo profesional

Qué necesitas: un móvil, un armario con ropa y 20 minutos de silencio en casa.

1. **Duración.** Entre 10 y 20 minutos continuos de voz. Mezcla voz hablada y frases cantadas. Cubre graves, medios y agudos: lee un texto cualquiera con tu voz normal, luego canta frases de "Mohair" en tu registro grave, luego en el medio, luego lo más agudo que te salga sin forzar. También susurros y alguna frase con intención chulesca, porque ese color es el que querrás que el modelo aprenda.
2. **Dónde.** Dentro del armario, con la ropa colgada alrededor. La ropa absorbe las reflexiones y el resultado es mucho más seco que cualquier habitación.
3. **Cómo colocar el móvil.** A un palmo de la boca (unos 20 cm), ligeramente ladeado, no apuntando de frente. Así evitas los golpes de aire en las "p" y las "b". Si tu grabadora tiene opción de calidad, elige la máxima y desactiva cualquier "reducción de ruido" o "mejora de voz".
4. **Qué NO debe haber.** Cero música de fondo, cero eco, cero reverb, cero compresión, cero Auto-Tune. El modelo aprende todo lo que oye; si oye reverb, la reproducirá siempre.
5. **Formato.** WAV mono a 44,1 kHz o 48 kHz. Si el móvil solo graba .m4a, no pasa nada: el script lo convierte.
6. **Silencios.** No hace falta recortarlos a mano. Deja respiraciones naturales, pero si te equivocas, para un segundo y repite; luego el segmentador de Applio corta por silencio.
7. **Entrega.** Copia los archivos a `dataset/raw/` y ejecuta el script en modo `--dataset` (ver más abajo).

Señales de que la grabación vale: al escucharla con auriculares, no notas "sala", no hay clipping en las notas altas y se entienden todas las consonantes.

---

## Modo 2: partir de maquetas o canciones tuyas ya grabadas

Qué necesitas: tus proyectos antiguos, idealmente las pistas de voz originales.

1. **Prioriza tomas crudas (raw vocals).** Busca en tus proyectos de DAW la pista de voz antes de inserciones: sin reverb, sin delay, sin compresor, sin afinador. Exporta esa pista en solo.
2. **Si solo existe la mezcla final.** Aísla la voz con un separador de fuentes (Demucs, UVR5 o el separador de Applio) y después aplica dereverb y de-echo (UVR5 tiene modelos específicos para ello; Applio también los integra). Haz dos pasadas si hace falta: primero quitar instrumental, luego quitar reverb. Una voz aislada con cola de reverb entrena peor que cinco minutos menos de material limpio.
3. **Qué eliminar.** Coros doblados, armonías, segundas voces, silencios largos y solapes con otras voces. Si en una canción hay un invitado, descarta esa sección entera.
4. **Cuánto reunir.** Entre 10 y 20 minutos netos de voz solista seca. Combina temas suaves e intensos para que el modelo tenga rango dinámico. Si tienes 40 minutos, elige los 20 mejores en lugar de meterlo todo.
5. **Formato y nivel.** WAV mono a 44,1 kHz o 48 kHz, con volumen uniforme entre fragmentos. El script normaliza cada archivo a -14 LUFS, así que céntrate en que no haya clipping en el origen.
6. **Entrega.** Copia todo a `dataset/raw/` y ejecuta el script en modo `--dataset`.

Puedes combinar Modo 1 y Modo 2: diez minutos de canciones viejas más diez minutos grabados en el armario suele dar un modelo más completo que cualquiera de los dos por separado.

---

## Entrenamiento y conversión

### Opción nube: Kits AI

1. Crea una cuenta y entra en la sección de entrenamiento de voz personalizada.
2. Sube los archivos de `dataset/clean/`. Kits AI pide verificación de identidad y consentimiento: es tu voz, así que completa el proceso con normalidad. Es precisamente el filtro que impide clonar a otras personas.
3. Espera al entrenamiento (suele tardar menos de una hora).
4. Conversión: sube la toma guía limpia de `audio/out/` y elige tu modelo. Ajusta la transposición si la guía está en una tesitura distinta de la tuya (por ejemplo, +0 o -2 semitonos si la voz guía es masculina y cercana a la tuya; -5 a -8 si la guía fuera aguda).
5. Descarga el resultado como WAV y guárdalo en `audio/stems/` con nombre tipo `mohair_A_voz_propia_v1.wav`.

Ventajas: sin GPU, sin instalación. Inconvenientes: de pago, menos control fino.

### Opción local y gratuita: RVC mediante Applio

Applio es una interfaz sobre RVC (Retrieval-based Voice Conversion). Funciona en Windows, Linux y macOS, y también en Google Colab si no tienes GPU.

**Preprocesado**
1. Crea un modelo nuevo con el nombre de tu voz. Frecuencia de muestreo: 48 kHz (coincide con la salida del script).
2. Apunta el dataset a `dataset/clean/`. Applio **segmenta en tramos cortos** automáticamente (3-4 segundos) cortando por silencio. Revisa que no te avise de archivos descartados.
3. **Extracción de tono: RMVPE.** Es el extractor más robusto para voz cantada y el que mejor sigue el vibrato y las notas largas de "Mohair...".

**Entrenamiento**
4. GPU local (NVIDIA con 6 GB o más es suficiente) o Google Colab con el cuaderno oficial de Applio.
5. Épocas: empieza con 200-300 para 10-20 minutos de material. Activa el **guardado de checkpoints** cada 25 o 50 épocas y guarda solo los pesos pequeños (no los estados completos) para no llenar el disco.
6. **Elige la época más natural, no la última.** Prueba la conversión con los checkpoints de 100, 150, 200 y 250 épocas sobre un fragmento del estribillo. Si a partir de cierta época aparecen artefactos metálicos o la voz suena "demasiado perfecta" y rígida, es sobreentrenamiento: quédate con la anterior.
7. Genera el **index** al terminar (Applio lo ofrece en la misma pestaña).

**Conversión**
8. Carga la toma guía limpia de `audio/out/`.
9. Extractor de tono: RMVPE. Transposición: según la diferencia entre la voz guía y la tuya (prueba 0 primero si la guía ya es masculina).
10. **Index rate:** empieza en 0,5. Subirlo (0,7-0,8) acerca el timbre a tu dataset pero puede ensuciar consonantes; bajarlo (0,3) respeta más la articulación de la guía. Para una voz seca y chulesca suele funcionar 0,4-0,6.
11. Protección de consonantes sordas (protect): 0,3-0,4 para que las "s", "t" y "k" no se conviertan en ruido.
12. Exporta en WAV a `audio/stems/`.

Guarda en `dataset/` un `NOTAS_ENTRENAMIENTO.md` con la época elegida, el index rate y la transposición: te ahorrará repetir pruebas para el disco.

---

## Mezcla posterior de la voz convertida

Cadena sugerida, en este orden, sobre la pista convertida dentro de tu DAW:

1. **Filtro paso alto a 80-100 Hz.** Deja sitio al subgrave de la base; en la variante A usa 100 Hz porque el sub ocupa más.
2. **Corrección de tono rápida.** Afinador con velocidad de retune corta (el efecto "autotune" que pide el prompt). En la variante A puede ser más agresivo; en la B, un poco más transparente pero igual de rápido.
3. **Desplazamiento de formantes.**
   - **Puente:** -2 a -4 semitonos de formante para oscurecer "Corta. Abriga." sin cambiar la nota.
   - **Dobles del estribillo:** +1 a +2 semitonos de formante en la pista doblada para añadir brillo y separar el doble de la principal.
   - La voz principal del estribillo se queda sin desplazamiento.
4. **Compresión.** Ratio 3:1 o 4:1, ataque medio-rápido (5-10 ms), release rápido. El objetivo es que las sílabas cortas ("Corta.", "Ven...") sigan presentes y no se hundan detrás del bombo. Si hace falta, una segunda etapa suave en paralelo.
5. **Envío mínimo a reverb corta.** Una sola reverb de cola corta (0,6-1,2 s), predelay 20-40 ms, envío bajo. Nada de reverb larga: la "caverna" del prompt A es corta y densa, no larga.
6. Opcional: de-esser antes del compresor si el desplazamiento de formantes positivo ha resaltado las "s".

Orden de bounce final: voz principal, dobles, ad-libs y la base de Suno como pistas separadas en `audio/stems/`; mezcla final en `audio/out/` con nombre `mohair_A_final_vN.wav` o `mohair_B_final_vN.wav`.

---

## Checklist rápida antes de entrenar

- [ ] Entre 10 y 20 minutos netos de voz solista en `dataset/raw/`
- [ ] Sin música, reverb, delay, compresión ni afinación en el origen
- [ ] Sin coros, armonías ni voces ajenas
- [ ] Script ejecutado en modo `--dataset`; archivos en `dataset/clean/` a 48 kHz mono 24 bits
- [ ] Si se usa algún modelo público: licencia verificada y anotada en `dataset/LICENCIA_MODELO.txt`
