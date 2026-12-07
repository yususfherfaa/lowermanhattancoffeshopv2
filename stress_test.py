"""Uji latensi dan stress sederhana (hanya library bawaan Python).

Cara pakai (dari folder project, Flask :5001 dan CI4 :8080 sudah menyala):
    python stress_test.py

Hasil: tabel di terminal dan file hasil_stress_test.csv (untuk lampiran laporan).
"""
import csv
import json
import statistics
import threading
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor

SKENARIO = [
    # (nama, method, url, body)
    ("Flask GET /health", "GET", "http://127.0.0.1:5001/health", None),
    ("Flask POST /predict-crowd", "POST", "http://127.0.0.1:5001/predict-crowd",
     {"jam": 12, "hari_minggu": 2}),
    ("CI4 GET /api/rekomendasi", "GET", "http://localhost:8080/api/rekomendasi", None),
]
TOTAL_REQUEST = 100        # jumlah request per skenario per level
CONCURRENCY = [1, 10, 25, 50]  # jumlah pengguna bersamaan
TIMEOUT = 30            # detik


def kirim(method, url, body):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method,
                                 headers={"Content-Type": "application/json"})
    t0 = time.perf_counter()
    try:
        with urllib.request.urlopen(req, timeout=TIMEOUT) as r:
            r.read()
            ok = 200 <= r.status < 300
    except Exception:
        ok = False
    return (time.perf_counter() - t0) * 1000, ok


def persentil(data, p):
    data = sorted(data)
    k = max(0, min(len(data) - 1, int(round(p / 100 * len(data) + 0.5)) - 1))
    return data[k]


def jalankan(nama, method, url, body, conc):
    lat, gagal = [], 0
    kunci = threading.Lock()

    def tugas(_):
        nonlocal gagal
        ms, ok = kirim(method, url, body)
        with kunci:
            lat.append(ms)
            if not ok:
                gagal += 1

    t0 = time.perf_counter()
    with ThreadPoolExecutor(max_workers=conc) as ex:
        list(ex.map(tugas, range(TOTAL_REQUEST)))
    durasi = time.perf_counter() - t0
    return {
        "skenario": nama, "concurrency": conc, "request": TOTAL_REQUEST,
        "durasi_s": round(durasi, 2),
        "throughput_rps": round(TOTAL_REQUEST / durasi, 1),
        "p50_ms": round(persentil(lat, 50), 1),
        "p95_ms": round(persentil(lat, 95), 1),
        "p99_ms": round(persentil(lat, 99), 1),
        "rata2_ms": round(statistics.mean(lat), 1),
        "error_rate_%": round(gagal / TOTAL_REQUEST * 100, 1),
    }


if __name__ == "__main__":
    hasil = []
    for nama, m, u, b in SKENARIO:
        for c in CONCURRENCY:
            h = jalankan(nama, m, u, b, c)
            hasil.append(h)
            print(f"{nama:28} c={c:<3} p50={h['p50_ms']:>7} p95={h['p95_ms']:>7} "
                  f"p99={h['p99_ms']:>7} rps={h['throughput_rps']:>6} err={h['error_rate_%']}%")
    with open("hasil_stress_test.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(hasil[0].keys()))
        w.writeheader()
        w.writerows(hasil)
    print("\nTersimpan: hasil_stress_test.csv")
