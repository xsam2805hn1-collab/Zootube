#!/bin/zsh
set -euo pipefail

echo "=== STEP 1/3: Building 60-Min 48 kHz Auto-Ducked Master Soundtrack ==="
/tmp/build_master_audio_60min

echo "=== STEP 2/3: Rendering 10 Full HD 1080p Acts in Parallel Batches (Bienac Style) ==="
# Batch A: Acts 1 to 5 concurrently
/tmp/render_act_bienac_1080p 1 &
P1=$!
/tmp/render_act_bienac_1080p 2 &
P2=$!
/tmp/render_act_bienac_1080p 3 &
P3=$!
/tmp/render_act_bienac_1080p 4 &
P4=$!
/tmp/render_act_bienac_1080p 5 &
P5=$!
wait $P1 $P2 $P3 $P4 $P5
echo "--- Batch A (Acts 01..05) Complete! ---"

# Batch B: Acts 6 to 10 concurrently
/tmp/render_act_bienac_1080p 6 &
P6=$!
/tmp/render_act_bienac_1080p 7 &
P7=$!
/tmp/render_act_bienac_1080p 8 &
P8=$!
/tmp/render_act_bienac_1080p 9 &
P9=$!
/tmp/render_act_bienac_1080p 10 &
P10=$!
wait $P6 $P7 $P8 $P9 $P10
echo "--- Batch B (Acts 06..10) Complete! ---"

echo "=== STEP 3/3: Lossless Passthrough Assembly of 60-Min Full HD 1080p MP4 ==="
/tmp/assemble_full_60min

ls -lh "/Users/hoangminhduc/Downloads/Youtube/They Poisoned 99% of Human Blood - Forever Chemicals (Full HD 1080p).mp4"
echo "=== ALL DONE! ==="
