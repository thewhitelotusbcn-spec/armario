# Proyecto Mohair (producción musical)

Base técnica para producir dos versiones de "Mohair" y, más adelante, un disco. Solo voz propia o modelos libres de regalías con licencia verificada.

| Carpeta / archivo | Para qué |
|---|---|
| `letra/mohair.txt` | Letra definitiva (voz masculina, frases cortas, puntos suspensivos intencionados) |
| `prompts/variantes_suno.md` | Dos prompts de estilo para Suno (A lenta y oscura, B perreable y brillante) y notas de iteración |
| `GUIA_DATASET_Y_CLON_PROPIO.md` | Cómo grabar o extraer tu voz, entrenar (Kits AI o Applio/RVC) y mezclar la voz convertida |
| `scripts/preparar_audio.sh` | Limpieza con ffmpeg: WAV mono 48 kHz 24 bits, paso alto 90 Hz, compresión suave, -14 LUFS |
| `dataset/raw/` | Tu voz sin procesar (notas de voz .m4a, .mp3, .wav) |
| `dataset/clean/` | Salida del script en modo `--dataset`, lista para entrenar |
| `audio/guias/` | Tomas guía descargadas de Suno |
| `audio/out/` | Guías limpias (modo `--guia`) y mezclas finales |
| `audio/stems/` | Voz convertida, dobles, base instrumental por separado |

Comandos:

```bash
scripts/preparar_audio.sh --dataset   # dataset/raw/  -> dataset/clean/
scripts/preparar_audio.sh --guia      # audio/guias/  -> audio/out/
```

Los archivos de audio están excluidos del repo por `.gitignore`; solo se versionan la letra, los prompts, la guía y el script.
