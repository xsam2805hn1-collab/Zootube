#!/bin/zsh
set -euo pipefail

echo "=== STEP 0: Generating Remaining Vietnamese Gemini TTS Acts ==="
/usr/bin/python3 /Users/hoangminhduc/Downloads/Youtube/scripts/generate_voiceover_tts_vi.py

echo "=== STEP 1: Compiling & Building 48 kHz Auto-Ducked Vietnamese Master Audio ==="
swiftc -O /Users/hoangminhduc/Downloads/Youtube/scripts/build_master_audio_60min_vi.swift -o /tmp/build_master_audio_60min_vi
swiftc -O /Users/hoangminhduc/Downloads/Youtube/scripts/render_act_bienac_1080p_vi.swift -o /tmp/render_act_bienac_1080p_vi
swiftc -O /Users/hoangminhduc/Downloads/Youtube/scripts/assemble_full_60min_vi.swift -o /tmp/assemble_full_60min_vi

/tmp/build_master_audio_60min_vi

echo "=== STEP 2: Rendering 10 Vietnamese Full HD 1080p Acts in Parallel Batches ==="
/tmp/render_act_bienac_1080p_vi 1 & P1=$!
/tmp/render_act_bienac_1080p_vi 2 & P2=$!
/tmp/render_act_bienac_1080p_vi 3 & P3=$!
/tmp/render_act_bienac_1080p_vi 4 & P4=$!
/tmp/render_act_bienac_1080p_vi 5 & P5=$!
wait $P1 $P2 $P3 $P4 $P5

/tmp/render_act_bienac_1080p_vi 6 & P6=$!
/tmp/render_act_bienac_1080p_vi 7 & P7=$!
/tmp/render_act_bienac_1080p_vi 8 & P8=$!
/tmp/render_act_bienac_1080p_vi 9 & P9=$!
/tmp/render_act_bienac_1080p_vi 10 & P10=$!
wait $P6 $P7 $P8 $P9 $P10

echo "=== STEP 3: Lossless Passthrough Assembly of Vietnamese 60-Min Full HD 1080p MP4 ==="
/tmp/assemble_full_60min_vi
rm -f /Users/hoangminhduc/Downloads/Youtube/projects/02-forever-chemicals/build_vi/act*.mp4
ls -lh "/Users/hoangminhduc/Downloads/Youtube/Ho Da Dau Doc 99% Mau Nhan Loai - Hoa Chat Vinh Cuu (Ban Tieng Viet Full HD 1080p).mp4"
echo "=== VIETNAMESE FULL MOVIE DONE! ==="
