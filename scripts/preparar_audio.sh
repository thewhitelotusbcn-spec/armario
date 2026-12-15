#!/usr/bin/env bash
# preparar_audio.sh — limpia y normaliza audio para el proyecto Mohair.
#
# Uso:
#   scripts/preparar_audio.sh --dataset    # dataset/raw/*  -> dataset/clean/
#   scripts/preparar_audio.sh --guia       # audio/guias/*  -> audio/out/
#
# Para cada archivo de entrada (.wav, .mp3, .m4a, .aac, .flac, .ogg, .opus, .aif, .aiff, .caf, .mp4, .mov):
#   1. convierte a WAV mono, 48 kHz, 24 bits
#   2. filtro paso alto a 90 Hz
#   3. compresión suave
#   4. normalización a -14 LUFS (dos pasadas de loudnorm, true peak -1 dBTP)
# No añade reverb ni delay. Nunca sobrescribe los originales.

set -euo pipefail

# --- comprobaciones -------------------------------------------------------
if ! command -v ffmpeg >/dev/null 2>&1 || ! command -v ffprobe >/dev/null 2>&1; then
  echo "ERROR: ffmpeg/ffprobe no están instalados o no están en el PATH." >&2
  echo "  Debian/Ubuntu: sudo apt install ffmpeg" >&2
  echo "  macOS (Homebrew): brew install ffmpeg" >&2
  echo "  Windows: winget install Gyan.FFmpeg  (o descarga desde ffmpeg.org)" >&2
  exit 1
fi

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

uso() {
  echo "Uso: $0 --dataset | --guia" >&2
  echo "  --dataset  procesa dataset/raw/  y guarda en dataset/clean/" >&2
  echo "  --guia     procesa audio/guias/  y guarda en audio/out/" >&2
  exit 2
}

[ $# -eq 1 ] || uso
case "$1" in
  --dataset) ENTRADA="$RAIZ/dataset/raw";  SALIDA="$RAIZ/dataset/clean" ;;
  --guia)    ENTRADA="$RAIZ/audio/guias";  SALIDA="$RAIZ/audio/out" ;;
  *) uso ;;
esac

mkdir -p "$SALIDA"

# --- parámetros de procesado ---------------------------------------------
SR=48000
HPF_HZ=90
LUFS=-14
TP=-1
LRA=11
# Compresión suave: umbral -18 dB, ratio 2:1, ataque 20 ms, release 250 ms, rodilla blanda.
COMP="acompressor=threshold=-18dB:ratio=2:attack=20:release=250:knee=6:makeup=1"
# Primero mono y 48 kHz, para que la medida de loudness y la salida vean la misma señal.
CADENA_BASE="aformat=channel_layouts=mono,aresample=${SR},highpass=f=${HPF_HZ}:poles=2,${COMP}"

# --- búsqueda de archivos ------------------------------------------------
mapfile -d '' ARCHIVOS < <(find "$ENTRADA" -maxdepth 1 -type f \
  \( -iname '*.wav' -o -iname '*.mp3' -o -iname '*.m4a' -o -iname '*.aac' \
     -o -iname '*.flac' -o -iname '*.ogg' -o -iname '*.opus' -o -iname '*.aif' \
     -o -iname '*.aiff' -o -iname '*.caf' -o -iname '*.mp4' -o -iname '*.mov' \) \
  -print0 | sort -z)

if [ ${#ARCHIVOS[@]} -eq 0 ]; then
  echo "No hay archivos de audio en $ENTRADA" >&2
  exit 0
fi

echo "Entrada : $ENTRADA"
echo "Salida  : $SALIDA"
echo "Archivos: ${#ARCHIVOS[@]}"
echo

OK=0; FALLOS=0
for f in "${ARCHIVOS[@]}"; do
  nombre="$(basename "$f")"
  base="${nombre%.*}"
  dest="$SALIDA/${base}_clean.wav"
  echo "-> $nombre"

  # Pasada 1: medir loudness tras HPF + compresión.
  if ! medida="$(ffmpeg -hide_banner -nostats -i "$f" -vn -ac 1 -ar "$SR" \
        -af "${CADENA_BASE},loudnorm=I=${LUFS}:TP=${TP}:LRA=${LRA}:print_format=json" \
        -f null - 2>&1 | sed -n '/^{/,/^}/p')"; then
    echo "   ERROR al analizar; se omite." >&2; FALLOS=$((FALLOS+1)); continue
  fi

  leer() { printf '%s' "$medida" | sed -n "s/.*\"$1\" *: *\"\([^\"]*\)\".*/\1/p" | head -n1; }
  in_i="$(leer input_i)"; in_tp="$(leer input_tp)"; in_lra="$(leer input_lra)"
  in_thresh="$(leer input_thresh)"; offset="$(leer target_offset)"

  if [ -z "$in_i" ] || [ "$in_i" = "-inf" ]; then
    echo "   AVISO: archivo en silencio o ilegible; se omite." >&2; FALLOS=$((FALLOS+1)); continue
  fi

  # Pasada 2: aplicar loudnorm lineal con los valores medidos (sin cambiar el carácter dinámico).
  if ffmpeg -hide_banner -loglevel error -nostats -y -i "$f" -vn -ac 1 -ar "$SR" \
      -af "${CADENA_BASE},loudnorm=I=${LUFS}:TP=${TP}:LRA=${LRA}:measured_I=${in_i}:measured_TP=${in_tp}:measured_LRA=${in_lra}:measured_thresh=${in_thresh}:offset=${offset}:linear=true:print_format=none,aresample=${SR}" \
      -c:a pcm_s24le "$dest"; then
    echo "   OK  -> $(basename "$dest")  (entrada ${in_i} LUFS -> ${LUFS} LUFS)"
    OK=$((OK+1))
  else
    echo "   ERROR al procesar." >&2; FALLOS=$((FALLOS+1))
  fi
done

echo
echo "Hecho: $OK correctos, $FALLOS con error. Salida en $SALIDA"
