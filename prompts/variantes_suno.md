# Mohair — variantes de base para Suno

Misma letra (`letra/mohair.txt`), dos energías distintas. Voz masculina seca, chulesca y minimalista en ambas.
Pega el bloque de estilo en el campo **Style of Music** y la letra completa, con sus etiquetas `[Intro]`, `[Verso 1]`, etc., en **Lyrics** (modo Custom).

---

## Variante A — Lenta y oscura (96-102 BPM, club deconstruido)

Objetivo: tensión nocturna, el subgrave manda, la voz flota casi hablada encima.

```
slow dark experimental neoperreo, deconstructed club, heavy saturated sub-bass, sparse metallic percussion, eerie detuned synth drones, hypnotic repetitive male vocals, deadpan confident delivery, heavy autotune, cavernous short reverb, 98 bpm, nocturnal sensual tension
```

Referencias de intención (no de copia): perreo ralentizado, percusión que aparece y desaparece, mucho espacio entre golpes.

Rango útil de tempo: 96-102 BPM. Si la toma sale arrastrada, sube a 100-102; si sale nerviosa, baja a 96.

---

## Variante B — Perreable y brillante (112-116 BPM, club brillante y duro)

Objetivo: pista de baile directa, sintes cristalinos, dembow con swing, voz igual de seca pero con halo.

```
bright hard club neoperreo, sharp glossy lead synths, layered detuned octave stabs, punchy dry kick, bouncy dembow swing, hypnotic repetitive male vocals, deadpan confident delivery, crisp autotune, chorus halo, 114 bpm, glossy sensual club energy
```

Rango útil de tempo: 112-116 BPM. A 116 la voz tiende a acelerarse y perder la actitud chulesca; 114 es el punto de equilibrio.

---

## Prompts originales (voz femenina)

Se conservan por si en el futuro se trabaja un doble o una versión alternativa. Recuerda la regla del proyecto: solo voz propia o modelos libres de regalías con licencia verificada.

- A: `slow dark experimental neoperreo, deconstructed club, heavy saturated sub-bass, sparse metallic percussion, eerie detuned synth drones, hypnotic repetitive whispered vocals, heavy autotune, cavernous short reverb, 98 bpm, nocturnal sensual tension`
- B: `bright hard club neoperreo, sharp glossy lead synths, layered detuned octave stabs, punchy dry kick, bouncy dembow swing, hypnotic repetitive female vocals, crisp autotune, chorus halo, 114 bpm, glossy sensual club energy`

Si se usa la versión femenina, el pre-estribillo vuelve a "No soy tuya."

---

## Notas de iteración

1. **Respeta los puntos suspensivos y los saltos de línea.** Suno los lee como alargamiento de vocal y como pausa. "Mohair..." debe durar; la línea vacía entre frases deja golpear el subgrave. No compactes la letra en párrafos.
2. **Si una toma sale demasiado melódica o recitada**, no regeneres desde cero: usa **Extend** desde el fragmento donde el bajo esté más seco (normalmente el inicio del verso 2 o el puente) y deja que la nueva sección herede esa actitud.
3. **Si la voz canta en vez de "decir"**, añade al estilo `spoken-word cadence, minimal melody` y quita `chorus halo` en la variante B.
4. **Si el estribillo pierde el gancho**, repite la etiqueta `[Estribillo]` tal cual: la repetición literal ayuda a que Suno lo trate como hook y no como variación.
5. **Si el subgrave desaparece en la mezcla de Suno**, pide `sub-bass forward, kick ducking` y baja el resto de descriptores de sinte.
6. **Puente**: si "Corta. Abriga." sale cantado, prueba `[Puente - whispered, dry, no reverb]` como etiqueta de sección. Suno acepta indicaciones breves entre corchetes.
7. **Qué guardar**: descarga siempre el WAV o el máximo bitrate disponible y mételo en `audio/guias/` con nombre `mohair_A_vN.wav` o `mohair_B_vN.wav`. Esa toma es la guía sobre la que se hará la conversión a voz propia (ver `GUIA_DATASET_Y_CLON_PROPIO.md`).
8. **Qué anotar tras escuchar cada prueba**: tempo (arrastra o corre), brillo del sinte (demasiado dulce o demasiado hiriente) y actitud vocal (seca y chulesca, o se ablanda). Con esas tres notas se afina el prompt para la siguiente vuelta.
