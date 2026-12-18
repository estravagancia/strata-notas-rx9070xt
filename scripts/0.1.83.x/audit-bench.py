#!/usr/bin/env python3
"""Auditoría de ejecuciones de bench — procedimiento repetido del A/B en frío.

Uso (este espacio, 19-11):
  /home/estravagancia/Strata/.venv/bin/python bench/audit-bench.py bench/runs/<dir1> [bench/runs/<dir2>]

Con un directorio: valida la ejecución (chunk, tabla, slots, dlopen/FATAL, disco)
y extrae métricas de run1 y run2.
Con dos: añade los Δ por índice run1/run2 entre el primero y el segundo, y avisa
de entrada si NO son comparables (chunk distinto o suite distinta).

run1 = warm-up, run2 = válida (ADR-007). No escribe nada en disco.
"""
import glob
import json
import re
import statistics
import sys

SERVER_PATTERNS = [
    ("engine", r"engine started: \S*/components/engine/([^/\s]+)/"),
    ("chunk", r"prompt chunk auto: (\d+) tokens, a (\d+)-slot ring"),
    ("ring", r"prompt chunk auto: \d+ tokens, a (\d+)-slot ring"),
    ("tabla", r"hipBLASLt tuning enabled \(\d+ rows, \S+, version (\d+)\)"),
    ("slots", r"expert cache auto: .* -> (\d+) slots"),
    ("disk-config", r"disk cache: \S+, (\d+) MiB, minimum (\d+)"),
]


def audit_server_log(run_dir):
    txt = open(f"{run_dir}/server.log", errors="replace").read()
    out = {}
    for key, pat in SERVER_PATTERNS:
        m = re.search(pat, txt)
        if key == "disk-config":
            out["disk-config"] = m.group(1) if m else None
            out["minimum"] = m.group(2) if m else None
        else:
            out[key] = m.group(1) if m else None
    out["dlopen"] = txt.count("dlopen")
    out["fatal"] = txt.count("FATAL")
    out["park_disk"] = len(re.findall(r"disk cache: parked", txt))
    out["park_ram"] = len(re.findall(r"conversation cache: parked", txt))
    out["disk_discards"] = len(re.findall(r"persistent disk cache: discard", txt))
    return out


def audit_meta(run_dir):
    txt = open(f"{run_dir}/meta.txt", errors="replace").read()
    out = {}
    m = re.search(r"config bench: sha256:(\S+)", txt)
    out["cfg_sha"] = m.group(1)[:12] if m else None
    m = re.search(r"config base: (\S+)", txt)
    out["cfg_base"] = m.group(1) if m else None
    m = re.search(r"^env: (\{.*\})$", txt, re.M)
    env = json.loads(m.group(1)) if m else {}
    out["gfx12_chunk"] = env.get("STRATA_GFX12_CHUNK")
    out["kv_disk_args"] = [a for a in ("--conversation-cache-dir",
                                       "--conversation-cache-persist") if a in txt]
    return out


def avg(x):
    return sum(x) / len(x) if x else 0.0


def metrics(run_dir, run):
    paths = glob.glob(f"{run_dir}/{run}/*/results.json")
    if not paths:
        return None
    res = json.load(open(paths[0]))["results"]
    chat = [c["decode_tps"] for c in res["chat"]["requests"] if c["ok"]]
    m = {"chat_media9": avg(chat)}
    m["chat_drafts"] = (sum(c.get("drafts_accepted", 0) for c in res["chat"]["requests"] if c["ok"]),
                        sum(c.get("drafts_offered", 0) for c in res["chat"]["requests"] if c["ok"]))
    for k in ("4K", "16K", "32K"):
        if k in res.get("prompts", {}):
            rq = [q for q in res["prompts"][k]["requests"] if q["ok"]]
            m[k + "_dec"] = avg([q["decode_tps"] for q in rq])
            m[k + "_ttft_max"] = max((q["ttft_s"] for q in rq), default=0)
            m[k + "_prompt"] = avg([q["prompt_tps"] for q in rq])
    ag = res.get("agent", {})
    sess = [s for grp in ag.get("sessions", []) for s in (grp if isinstance(grp, list) else [grp])
            if isinstance(s, dict) and s["ok"]]
    td = [s["decode_tps"] for s in sess]
    m["agent_media"] = avg(td)
    m["agent_mediana"] = statistics.median(td) if td else 0.0
    m["agent_turnmed"] = ag.get("turn_decode_tps", {}).get("median")
    m["hit_med"] = ag.get("hit_pct", {}).get("median")
    m["agent_n"] = len(sess)
    return m


def print_run(run_dir, aud, met, ms):
    print(f"== {run_dir}")
    eng = aud["engine"] or "?"
    extra = "+kv-disk" if met["kv_disk_args"] else "sin kv-disk"
    suite = "long" if any(m and "32K_dec" in m for m in ms.values()) else "corta"
    print(f"  engine={eng} cfg={met['cfg_sha']} base={met['cfg_base']} suite={suite} "
          f"forced_chunk={met['gfx12_chunk']}")
    print(f"  chunk={aud['chunk']} ring={aud['ring']} tabla={aud['tabla']} slots={aud['slots']} "
          f"dlopen={aud['dlopen']} FATAL={aud['fatal']} {extra} park_ram={aud['park_ram']}")
    if aud["disk-config"]:
        print(f"  disco: {aud['disk-config']} MiB umbral={aud['minimum']} "
              f"park_disk={aud['park_disk']} discards_init={aud['disk_discards']}")
    for run in ("run1", "run2"):
        m = ms[run]
        if m is None:
            print(f"  {run}: SIN results.json")
            continue
        d = m["chat_drafts"]
        dr = f"{100 * d[0] / max(d[1], 1):.1f}%"
        print(f"  {run}: chat media-9 {m['chat_media9']:.2f} drafts {dr} | " +
              " | ".join(f"{k} dec {m[k + '_dec']:.1f} TTFTmax {m[k + '_ttft_max']:.3f} prompt {m[k + '_prompt']:.0f}"
                         for k in ("4K", "16K", "32K") if k + "_dec" in m))
        tm = "n/a" if m["agent_turnmed"] is None else f"{m['agent_turnmed']:.1f}"
        hit = "n/a" if m["hit_med"] is None else f"{m['hit_med']:.2f}"
        print(f"       agent n={m['agent_n']} media {m['agent_media']:.2f} mediana-turnos {m['agent_mediana']:.2f} "
              f"turnmed {tm} hit {hit}")


def pct(a, b):
    return 100 * (b - a) / a if a else float("nan")


def main():
    dirs = [d.rstrip("/") for d in sys.argv[1:]]
    if not dirs:
        print(__doc__)
        return 2
    all_ms = {}
    for d in dirs:
        aud = audit_server_log(d)
        met = audit_meta(d)
        ms = {r: metrics(d, r) for r in ("run1", "run2")}
        print_run(d, aud, met, ms)
        all_ms[d] = (aud, ms)
        print()
    if len(dirs) == 2:
        (aud_a, _), (aud_b, _) = all_ms[dirs[0]], all_ms[dirs[1]]
        if aud_a["chunk"] != aud_b["chunk"]:
            print(f"!! NO COMPARABLES: chunk {aud_a['chunk']} vs {aud_b['chunk']} "
                  f"(forzar env.STRATA_GFX12_CHUNK en el config del bench)")
            return 1
        ms_a = {r: all_ms[dirs[0]][1][r] for r in ("run1", "run2")}
        ms_b = {r: all_ms[dirs[1]][1][r] for r in ("run1", "run2")}
        # Δ por índice: run1 vs run1, run2 vs run2
        for run in ("run1", "run2"):
            m1, m2 = ms_a[run], ms_b[run]
            if not m1 or not m2:
                continue
            keys = ["chat_media9", "4K_dec", "16K_dec", "32K_dec", "4K_prompt", "16K_prompt",
                    "agent_media", "agent_mediana"]
            parts = [f"{k} {pct(m1[k], m2[k]):+.2f}%" for k in keys if k in m1 and k in m2]
            print(f"Δ {run}: " + " | ".join(parts))
    return 0


if __name__ == "__main__":
    sys.exit(main())
