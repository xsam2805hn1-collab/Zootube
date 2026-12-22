#!/usr/bin/env python3
"""
Vietnamese 60-Minute Documentary Gemini TTS Pipeline (10-Call Full-Act Synthesis)
Synthesizes `act01_full.txt` .. `act10_full.txt` (only 10 API calls total!) using
`--language vi-VN --voice Charon`, splits each Act WAV cleanly at the deepest natural
paragraph silence valley into `actXX_p1.wav`, `p2.wav`, `p3.wav`, and writes
`narration_vi/timings.json` for the 1080p Vietnamese Bienac video & audio engines.
"""

import json
import os
import struct
import subprocess
import sys
import time
import wave

GEMINI_BIN = "/Users/hoangminhduc/.local/bin/gemini-api"
PROJ_DIR = "/Users/hoangminhduc/Downloads/Youtube/projects/02-forever-chemicals"
NARR_DIR = os.path.join(PROJ_DIR, "narration_vi")
WAV_DIR = os.path.join(NARR_DIR, "wav")
TIMINGS_FILE = os.path.join(NARR_DIR, "timings.json")

VOICE_NAME = "Charon"
MODELS = [
    "gemini-3.8-flash-tts",
    "gemini-3.8-flash-lite-tts",
]
STYLE_VI = (
    "Giọng nam trầm ấm, điềm tĩnh, cuốn hút chuẩn thuyết minh phim tài liệu khoa học lịch sử, "
    "nhịp đọc rõ chữ, truyền cảm, có khoảng nghỉ tự nhiên giữa các đoạn"
)


def wav_duration_sec(path: str) -> float:
    with wave.open(path, "rb") as wf:
        return round(wf.getnframes() / float(wf.getframerate()), 3)


def find_silence_split_frame(pcm_bytes: bytes, nframes: int, rate: int, target_ratio: float) -> int:
    """Find lowest-energy 80ms silence window within +-7% of target_ratio in 16-bit mono PCM."""
    center = int(nframes * target_ratio)
    margin = int(nframes * 0.07)
    lo = max(rate, center - margin)
    hi = min(nframes - rate, center + margin)
    win = int(rate * 0.08)  # 80ms
    step = int(rate * 0.02) # 20ms stride

    best_pos = center
    best_energy = float("inf")
    pos = lo
    while pos + win < hi:
        chunk = pcm_bytes[pos * 2 : (pos + win) * 2]
        samples = struct.unpack("<%dh" % (len(chunk) // 2), chunk)
        energy = sum(s * s for s in samples)
        if energy < best_energy:
            best_energy = energy
            best_pos = pos + (win // 2)
        pos += step
    return best_pos


def split_full_act_wav(act_num: int, full_wav: str):
    p1_txt = open(os.path.join(NARR_DIR, "act%02d_p1.txt" % act_num), encoding="utf-8").read().strip()
    p2_txt = open(os.path.join(NARR_DIR, "act%02d_p2.txt" % act_num), encoding="utf-8").read().strip()
    p3_txt = open(os.path.join(NARR_DIR, "act%02d_p3.txt" % act_num), encoding="utf-8").read().strip()
    total_chars = float(len(p1_txt) + len(p2_txt) + len(p3_txt))
    r1 = len(p1_txt) / total_chars
    r2 = (len(p1_txt) + len(p2_txt)) / total_chars

    with wave.open(full_wav, "rb") as wf:
        params = wf.getparams()
        rate = wf.getframerate()
        nframes = wf.getnframes()
        pcm = wf.readframes(nframes)

    f1 = find_silence_split_frame(pcm, nframes, rate, r1)
    f2 = find_silence_split_frame(pcm, nframes, rate, r2)
    if f2 <= f1 + rate:
        f1 = int(nframes * r1)
        f2 = int(nframes * r2)

    slices = [(1, 0, f1), (2, f1, f2), (3, f2, nframes)]
    out_info = []
    for p_idx, s0, s1 in slices:
        part_wav = os.path.join(WAV_DIR, "act%02d_p%d.wav" % (act_num, p_idx))
        with wave.open(part_wav, "wb") as out_wf:
            out_wf.setnchannels(params.nchannels)
            out_wf.setsampwidth(params.sampwidth)
            out_wf.setframerate(rate)
            out_wf.writeframes(pcm[s0 * 2 * params.nchannels : s1 * 2 * params.nchannels])
        dur = round((s1 - s0) / float(rate), 3)
        out_info.append((p_idx, part_wav, dur))
    return out_info


def main():
    os.makedirs(WAV_DIR, exist_ok=True)
    exhausted = set()
    quota_retry_hint = None

    for act in range(1, 11):
        full_txt = os.path.join(NARR_DIR, "act%02d_full.txt" % act)
        full_wav = os.path.join(WAV_DIR, "act%02d_full.wav" % act)
        p1_wav = os.path.join(WAV_DIR, "act%02d_p1.wav" % act)
        p2_wav = os.path.join(WAV_DIR, "act%02d_p2.wav" % act)
        p3_wav = os.path.join(WAV_DIR, "act%02d_p3.wav" % act)

        if all(os.path.exists(p) and os.path.getsize(p) > 20000 for p in (p1_wav, p2_wav, p3_wav)):
            dsum = wav_duration_sec(p1_wav) + wav_duration_sec(p2_wav) + wav_duration_sec(p3_wav)
            print("[Act %02d/10 CACHED] %.1fs total across 3 parts" % (act, dsum), flush=True)
            continue

        if os.path.exists(full_wav) and os.path.getsize(full_wav) > 60000:
            parts = split_full_act_wav(act, full_wav)
            print("[Act %02d/10 SPLIT CACHED FULL] %.1fs" % (act, sum(x[2] for x in parts)), flush=True)
            continue

        synthesized = False
        for model in MODELS:
            if model in exhausted:
                continue
            cmd = [
                GEMINI_BIN, "tts",
                "-m", model,
                "-f", full_txt,
                "--language", "vi-VN",
                "--voice", VOICE_NAME,
                "--out", full_wav,
            ]
            if "3.8" in model:
                cmd.extend(["--style", STYLE_VI])

            for attempt in range(1, 4):
                res = subprocess.run(cmd, capture_output=True, text=True)
                if res.returncode == 0 and os.path.exists(full_wav) and os.path.getsize(full_wav) > 60000:
                    dur = wav_duration_sec(full_wav)
                    parts = split_full_act_wav(act, full_wav)
                    print("[Act %02d/10 OK · %s] %.1fs (%.1f MB) -> split into %.1fs / %.1fs / %.1fs" % (
                        act, model, dur, os.path.getsize(full_wav) / 1048576.0,
                        parts[0][2], parts[1][2], parts[2][2]
                    ), flush=True)
                    synthesized = True
                    break

                err = (res.stderr or res.stdout).strip().replace("\n", " ")
                if "per day" in err.lower():
                    print("  [DAILY QUOTA REACHED on %s]: %s" % (model, err[:160]), flush=True)
                    quota_retry_hint = err[:200]
                    exhausted.add(model)
                    break
                print("  [Act %02d RETRY %d on %s]: %s" % (act, attempt, model, err[:160]), flush=True)
                time.sleep(5 * attempt)

            if synthesized:
                break

        if not synthesized:
            print("QUOTA_PAUSE_AT_ACT_%02d: %s" % (act, quota_retry_hint or "All models reached daily Free-Tier cap"), flush=True)
            sys.exit(42)

    # Assemble timings.json across all 30 parts
    cursor = 2.0
    chunks_meta = []
    idx = 0
    for act in range(1, 11):
        for part in (1, 2, 3):
            idx += 1
            stem = "act%02d_p%d" % (act, part)
            txt_path = os.path.join(NARR_DIR, stem + ".txt")
            wav_path = os.path.join(WAV_DIR, stem + ".wav")
            dur = wav_duration_sec(wav_path)
            start_s = round(cursor, 3)
            end_s = round(cursor + dur, 3)
            pause_after = 4.0 if (act == 10 and part == 3) else (3.4 if part == 3 else 1.6)
            seg_end_s = round(end_s + pause_after, 3)

            chunks_meta.append({
                "index": idx,
                "id": stem,
                "act": act,
                "part": part,
                "script_path": txt_path,
                "wav_path": wav_path,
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
        "language": "vi-VN",
        "voice": VOICE_NAME,
        "chunks": chunks_meta,
    }
    with open(TIMINGS_FILE, "w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2, ensure_ascii=False)

    print("\n=== ALL 10 VIETNAMESE ACTS (30 SEGMENTS) COMPLETE ===", flush=True)
    print("Total Vietnamese documentary duration: %.2f minutes (%.1f seconds)" % (cursor / 60.0, cursor), flush=True)
    print("Saved exact timeline to:", TIMINGS_FILE, flush=True)


if __name__ == "__main__":
    main()
