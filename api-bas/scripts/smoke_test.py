#!/usr/bin/env python3
"""Live end-to-end CRUD smoke test for all 17 tables + /health + /openapi.json + /docs."""
import json
import sys
import urllib.error
import urllib.request

BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8085"

TESTS = [
    ("program_studi", "kd_progstudi", {"kd_progstudi": "9", "nama_progstudi": "Uji Prodi", "name_progstudi": "Test Prodi", "nama_singkat": "UP"}, {"nama_progstudi": "Uji Prodi Updated", "name_progstudi": "Test Prodi Updated"}),
    ("fakultas", "kd_fakultas", {"kd_fakultas": "9", "nama_fakultas": "Fakultas Uji", "name_fakultas": "Test Faculty", "nama_singkat": "FU"}, {"nama_fakultas": "Fakultas Uji Baru"}),
    ("kelas", "kd_kelas", {"kd_kelas": "Z", "nama_kelas": "Kelas Uji", "balumni": "0"}, {"nama_kelas": "Kelas Uji 2"}),
    ("matkul", "kd_matkul", {"kd_matkul": "TST101", "nm_matkul": "Test Course", "nm_matkul_ina": "Matkul Uji", "sks": 3}, {"sks": 4}),
    ("dosen", "nip", {"nip": "999900001", "nid": "NID999", "nidn": "04999999", "nama": "Dosen Uji"}, {"nama": "Dosen Uji Updated"}),
    ("staff", "nip", {"nip": "STF9999", "nama": "Staff Uji", "kode_jabatan": 1}, {"nama": "Staff Uji Updated"}),
    ("setting", "id", {"thn_akademik": "2026/2027", "semester": "ganjil", "status": "1"}, {"semester": "genap"}),
    ("mahasiswa", "npm", {"npm": "99999001", "nama": "Mahasiswa Uji", "kd_progstudi": "2", "kd_kelas": "A", "status": "1"}, {"nama": "Mahasiswa Uji Baru"}),
    ("matkul_paket", "id", {"kd_progstudi": "2", "kd_jenjang": "5", "kd_kelas": "A", "kd_matkul": "TST101", "thn_akademik": "2026/2027", "semester": "1"}, {"semester": "2"}),
    ("kontrak_mk", "id", {"npm": "99999001", "kd_matkul": "TST101", "kd_kelas": "A", "thn_akademik": "2026/2027", "semester": "1", "thn_akademik_now": "2026/2027", "semester_now": "ganjil"}, {"semester_now": "genap"}),
    ("jadwal_mk", "id", {"kd_progstudi": "2", "kd_jenjang": "5", "kd_kelas": "A", "kd_ruang": "R99", "kd_matkul": "TST101", "hari": "Senin", "thn_akademik": "2026/2027", "semester": "1", "session": 1}, {"hari": "Selasa"}),
    ("nilai", "id", {"kd_matkul": "TST101", "npm": "99999001", "hm": "A", "am": 4.0, "mutu": 12.0, "thn_akademik": "2026/2027", "semester": "1"}, {"hm": "A-"}),
    ("bimbingan_data", "kd_bimbingan", {"thn_akademik": "2026/2027", "npm": "99999001", "tgl_mulai": "2026-09-01", "judul": "Judul Uji", "topik": "Topik Uji", "permasalahan": "Masalah Uji", "nip": "999900001"}, {"topik": "Topik Uji Baru"}),
    ("kehadiran", "id", {"userid": "99999001", "kd_matkul": "TST101", "kd_kelas": "A", "tanggal": "2026-09-07", "thn_akademik": "2026/2027", "semester": "1"}, {"keterangan": "1"}),
    ("tbl_kehadiran", "kd_kehadiran", {"npm": "99999001", "waktu": "2026-09-07 08:00:00", "jenis": "masuk"}, {"jenis": "keluar"}),
    ("fin_mhs_payment", "nid", {"npm": "99999001", "thn_akademik": "2026/2027", "semester": "ganjil", "dpayment": "2026-09-01", "npayment": 4500000, "cketerangan": "UKT Uji"}, {"npayment": 5000000}),
    ("user", "userid", {"userid": "99999001", "nama": "User Uji", "pass": "uji123", "pass_sha1": "c984aed014aec7623a54f0591da07a85fd4b762d", "roleid": 14, "status": "1", "aktif": "1"}, {"nama": "User Uji Baru"}),
]

def req(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    headers = {"Content-Type": "application/json"} if body is not None else {}
    r = urllib.request.Request(BASE + path, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(r, timeout=10) as resp:
            raw = resp.read().decode()
            return resp.status, json.loads(raw) if raw.startswith("{") else raw
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()

# Check /health, /openapi.json, /docs
for p in ("/health", "/openapi.json", "/docs"):
    st, _ = req("GET", p)
    assert st == 200, f"GET {p} failed with {st}"
print("PASS  system endpoints (/health, /openapi.json, /docs)")

for table, pk, create_body, update_body in TESTS:
    st, res = req("POST", f"/{table}", create_body)
    assert st == 201 and res.get("status") is True, f"POST /{table} failed: {st} {res}"
    pk_val = res["data"][pk]

    st, res = req("GET", f"/{table}")
    assert st == 200 and res.get("status") is True, f"GET /{table} failed: {st} {res}"

    st, res = req("GET", f"/{table}/{pk_val}")
    assert st == 200 and res.get("status") is True, f"GET /{table}/{pk_val} failed: {st} {res}"
    if table == "user":
        assert "pass" not in res["data"] and "pass_sha1" not in res["data"], "user password leaked!"
        # Also test POST /auth/login
        st_l, res_l = req("POST", "/auth/login", {"userid": "99999001", "pass_sha1": "c984aed014aec7623a54f0591da07a85fd4b762d"})
        assert st_l == 200 and res_l.get("status") is True, f"POST /auth/login failed: {st_l} {res_l}"

    st, res = req("PUT", f"/{table}/{pk_val}", update_body)
    assert st == 200 and res.get("status") is True, f"PUT /{table}/{pk_val} failed: {st} {res}"

    st, res = req("DELETE", f"/{table}/{pk_val}")
    assert st == 200 and res.get("status") is True, f"DELETE /{table}/{pk_val} failed: {st} {res}"

    print(f"PASS  /{table} (POST -> GET -> GET/{pk_val} -> PUT -> DELETE)")

print("\nALL 17 TABLES + AUTH + SWAGGER PASSED 100%!")
