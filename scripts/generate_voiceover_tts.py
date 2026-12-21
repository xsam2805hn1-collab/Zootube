#!/usr/bin/env python3
"""
Automated Gemini TTS Documentary Voiceover Pipeline (Project 02 — 60-Min PFAS Documentary)
Synthesizes all 30 spoken English narration segments (`act01_p1.txt` .. `act10_p3.txt`)
with strict single-voice consistency (`Charon`), cascading cleanly across Gemini 3.x TTS
models (`gemini-3.8-flash-lite-tts` -> `gemini-3.1-flash-tts-preview` -> `gemini-3.8-flash-tts`)
whenever a Free-Tier daily per-model cap is reached, and writes exact `timings.json`.
"""

import glob
import json
import os
import subprocess
import sys
import time
import wave

GEMINI_BIN = "/Users/hoangminhduc/.local/bin/gemini-api"
PROJ_DIR = "/Users/hoangminhduc/Downloads/Youtube/projects/02-forever-chemicals"
NARR_DIR = os.path.join(PROJ_DIR, "narration")
WAV_DIR = os.path.join(NARR_DIR, "wav")
TIMINGS_FILE = os.path.join(NARR_DIR, "timings.json")

VOICE_NAME = "Charon"
MODELS = [
    "gemini-3.8-flash-lite-tts",
    "gemini-3.1-flash-tts-preview",
    "gemini-3.8-flash-tts",
]
STYLE_PROMPT = (
    "Calm, authoritative, gripping American English investigative science documentary narrator, "
    "steady pacing with natural human breath pauses and quiet gravitas"
)


def wav_duration_sec(path: str) -> float:
    with wave.open(path, "rb") as wf:
        return round(wf.getnframes() / float(wf.getframerate()), 3)


def main():
    os.makedirs(WAV_DIR, exist_ok=True)
    txt_files = sorted(glob.glob(os.path.join(NARR_DIR, "act*.txt")))
    if not txt_files:
        print("No act*.txt narration files found!")
        sys.exit(1)

    exhausted_models = set()
    results = []

    for idx, txt_path in enumerate(txt_files, 1):
        stem = os.path.splitext(os.path.basename(txt_path))[0]
        out_wav = os.path.join(WAV_DIR, stem + ".wav")

        if os.path.exists(out_wav) and os.path.getsize(out_wav) > 20000:
            dur = wav_duration_sec(out_wav)
            print("[%02d/%02d CACHED] %s (%.1fs)" % (idx, len(txt_files), stem, dur), flush=True)
            results.append((idx, stem, txt_path, out_wav, dur))
            continue

        synthesized = False
        for model in MODELS:
            if model in exhausted_models:
                continue
            cmd = [
                GEMINI_BIN,
                "tts",
                "-m", model,
                "-f", txt_path,
                "--language", "en-US",
                "--voice", VOICE_NAME,
                "--out", out_wav,
            ]
            if "3.8" in model:
                cmd.extend(["--style", STYLE_PROMPT])
            for attempt in range(1, 4):
                res = subprocess.run(cmd, capture_output=True, text=True)
                if res.returncode == 0 and os.path.exists(out_wav) and os.path.getsize(out_wav) > 20000:
                    dur = wav_duration_sec(out_wav)
                    print("[%02d/%02d OK · %s] %s -> %.1fs (%.1f MB)" % (
                        idx, len(txt_files), model, stem, dur, os.path.getsize(out_wav) / 1048576.0
                    ), flush=True)
                    results.append((idx, stem, txt_path, out_wav, dur))
                    synthesized = True
                    break
                err = (res.stderr or res.stdout).strip().replace("\n", " ")
                if "requests per day" in err.lower() or "quota" in err.lower() or "rate_limit_error" in err.lower():
                    if "per day" in err.lower():
                        print("  [QUOTA REACHED on %s] Switching to next Gemini 3.x TTS model..." % model, flush=True)
                        exhausted_models.add(model)
                        break
                print("  [%02d/%02d RETRY %d on %s] %s" % (idx, len(txt_files), attempt, model, err[:160]), flush=True)
                time.sleep(5 * attempt)

            if synthesized:
                break

        if not synthesized:
            print("FATAL: All TTS models exhausted or failed on", stem, flush=True)
            sys.exit(1)

    cursor = 2.0
    chunks_meta = []
    for idx, stem, txt_path, out_wav, dur in results:
        act_num = int(stem[3:5])
        part_num = int(stem[-1])
        start_s = round(cursor, 3)
        end_s = round(cursor + dur, 3)
        pause_after = 4.0 if (act_num == 10 and part_num == 3) else (3.4 if part_num == 3 else 1.6)
        seg_end_s = round(end_s + pause_after, 3)

        chunks_meta.append({
            "index": idx,
            "id": stem,
            "act": act_num,
            "part": part_num,
            "script_path": txt_path,
            "wav_path": out_wav,
            "lead_in_sec": 2.0 if idx == 1 else 0.0,
            "speech_start_sec": start_s,
            "speech_duration_sec": dur,
            "speech_end_sec": end_s,
            "pause_after_sec": pause_after,
            "visual_start_sec": 0.0 if idx == 1 else start_s,
            "visual_end_sec": seg_end_s,
        })
        cursor = seg_end_s

    payload = {
        "total_duration_sec": round(cursor, 3),
        "total_duration_min": round(cursor / 60.0, 2),
        "voice": VOICE_NAME,
        "chunks": chunks_meta,
    }
    with open(TIMINGS_FILE, "w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2)

    print("\n=== ALL 30 TTS VOICEOVER SEGMENTS COMPLETE ===", flush=True)
    print("Total documentary duration: %.2f minutes (%.1f seconds)" % (cursor / 60.0, cursor), flush=True)
    print("Saved exact timeline to:", TIMINGS_FILE, flush=True)


if __name__ == "__main__":
    main()
