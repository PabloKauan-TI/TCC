#!/usr/bin/env python3
"""Cria/remove os dados de apoio do teste de carga (setor, aparelho e N terminais simulados).

Todos os registros criados usam o prefixo 'loadtest-' no nome e pertencem ao usuário
seed admin@example.com, para que a remoção (cleanup) seja segura e não toque dados reais.
As medições geradas pelos terminais simulados são apagadas em cascata (FK ON DELETE CASCADE).

Uso:
  python fixtures.py setup   --devices 1000 --out fixtures.json
  python fixtures.py cleanup
"""
import argparse
import json
import os

import pymysql

PREFIX = "loadtest-"


def connect(args):
    return pymysql.connect(
        host=args.db_host, port=args.db_port, user=args.db_user,
        password=args.db_password, database="app", autocommit=False,
    )


def setup(args):
    conn = connect(args)
    with conn.cursor() as cur:
        cur.execute("SELECT id FROM users WHERE email=%s", (args.owner_email,))
        row = cur.fetchone()
        if not row:
            raise SystemExit(f"Usuário {args.owner_email} não encontrado (rode o seeder).")
        user_id = row[0]

        cur.execute("SELECT COUNT(*) FROM terminals WHERE name LIKE %s", (PREFIX + "%",))
        if cur.fetchone()[0]:
            raise SystemExit("Já existem terminais loadtest-*. Rode 'cleanup' antes.")

        cur.execute(
            "INSERT INTO setors (name, id_user, created_at, updated_at) VALUES (%s,%s,NOW(),NOW())",
            (PREFIX + "setor", user_id),
        )
        setor_id = cur.lastrowid
        # Aparelho com os dados nominais do freezer ECH500 (Tabela 4 do artigo)
        cur.execute(
            "INSERT INTO aparelhos (name, power, voltage, marca, setor_id, user_id, created_at, updated_at)"
            " VALUES (%s,257.81,220,'Esmaltec',%s,%s,NOW(),NOW())",
            (PREFIX + "freezer", setor_id, user_id),
        )
        aparelho_id = cur.lastrowid

        rows = []
        for i in range(1, args.devices + 1):
            # MAC localmente administrado (02:...) para nunca colidir com um ESP32 real
            mac = "02:00:00:00:{:02X}:{:02X}".format(i // 256, i % 256)
            rows.append((f"{PREFIX}{i:04d}", mac, "loadtest", "loadtest", setor_id, aparelho_id, user_id))
        cur.executemany(
            "INSERT INTO terminals (name, mac, ssid, password, setor_id, aparelho_id, user_id, created_at, updated_at)"
            " VALUES (%s,%s,%s,%s,%s,%s,%s,NOW(),NOW())",
            rows,
        )
        cur.execute(
            "SELECT id, mac FROM terminals WHERE name LIKE %s ORDER BY id", (PREFIX + "%",)
        )
        terminals = [{"id": r[0], "mac": r[1]} for r in cur.fetchall()]

        # Terminais e setores reais (seed) usados pelos usuários virtuais da API
        cur.execute(
            "SELECT t.id, a.setor_id FROM terminals t JOIN aparelhos a ON a.id=t.aparelho_id"
            " WHERE t.user_id=%s AND t.name NOT LIKE %s",
            (user_id, PREFIX + "%"),
        )
        seed = cur.fetchall()
    conn.commit()
    conn.close()

    fixtures = {
        "user_id": user_id,
        "setor_id": setor_id,
        "aparelho_id": aparelho_id,
        "terminals": terminals,
        "api_terminal_ids": sorted({r[0] for r in seed}),
        "api_setor_ids": sorted({r[1] for r in seed}),
    }
    with open(args.out, "w") as f:
        json.dump(fixtures, f, indent=1)
    print(f"Criados setor={setor_id} aparelho={aparelho_id} terminais={len(terminals)} -> {args.out}")


def cleanup(args):
    conn = connect(args)
    with conn.cursor() as cur:
        cur.execute(
            "DELETE d FROM dados d JOIN terminals t ON t.id=d.terminal_id WHERE t.name LIKE %s",
            (PREFIX + "%",),
        )
        n_dados = cur.rowcount
        cur.execute("DELETE FROM terminals WHERE name LIKE %s", (PREFIX + "%",))
        n_term = cur.rowcount
        cur.execute("DELETE FROM aparelhos WHERE name LIKE %s", (PREFIX + "%",))
        cur.execute("DELETE FROM setors WHERE name LIKE %s", (PREFIX + "%",))
    conn.commit()
    conn.close()
    print(f"Removidos {n_term} terminais e {n_dados} medições de teste.")


def main():
    p = argparse.ArgumentParser()
    p.add_argument("action", choices=["setup", "cleanup"])
    p.add_argument("--devices", type=int, default=1000)
    p.add_argument("--out", default="fixtures.json")
    p.add_argument("--owner-email", default="admin@example.com")
    p.add_argument("--db-host", default=os.getenv("DB_HOST", "127.0.0.1"))
    p.add_argument("--db-port", type=int, default=int(os.getenv("DB_PORT", "13306")))
    p.add_argument("--db-user", default=os.getenv("DB_USER", "Pablo_K"))
    p.add_argument("--db-password", default=os.getenv("DB_PASSWORD", "P4bl01234."))
    args = p.parse_args()
    setup(args) if args.action == "setup" else cleanup(args)


if __name__ == "__main__":
    main()
