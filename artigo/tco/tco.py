#!/usr/bin/env python3
"""Calcula o TCO por ponto de monitoramento (Eq. tco do artigo):

    TCO_ponto = C_mod + (C_srv + T*(C_op + C_lic)) / N

C_op = energia do servidor (potência média medida x 8760 h x tarifa com tributos)
       + manutenção + conectividade.  Saída: resultados/tco/tco.json e tco.tex
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "resultados", "tco")


def main():
    p = json.load(open(os.path.join(HERE, "parametros.json")))
    os.makedirs(OUT, exist_ok=True)
    medida = os.path.join(OUT, "potencia_medida.json")
    if os.path.exists(medida):
        pot = json.load(open(medida))
        w, w_src = pot["avg_power_w"], f"medida (RAPL {pot['domain']}, {pot['seconds']} s)"
    else:
        w, w_src = p["potencia_w_estimada"], "ESTIMADA (rode medir_potencia.sh)"

    fx = p["ptax_brl_por_usd"]
    tarifa = p["tarifa_sem_tributos_brl_kwh"] / (1 - p["aliquota_tributos_por_dentro"])
    kwh_ano = w * p["horas_ano"] / 1000
    energia_usd = kwh_ano * tarifa / fx
    c_srv = p["C_srv_brl"] / fx
    manut_usd = p["manutencao_frac_C_srv_ano"] * c_srv
    conect_usd = p["conectividade_brl_ano"] / fx
    c_op = energia_usd + manut_usd + conect_usd
    T = p["T_anos"]
    tco = {n: p["C_mod_usd"] + (c_srv + T * (c_op + p["C_lic_usd_ano"])) / n for n in p["N"]}

    res = {
        "potencia_w": w, "potencia_origem": w_src, "kwh_ano": round(kwh_ano, 1),
        "tarifa_com_tributos_brl_kwh": round(tarifa, 4),
        "C_mod_usd": p["C_mod_usd"], "C_srv_usd": round(c_srv, 2),
        "C_op_usd_ano": round(c_op, 2),
        "C_op_detalhe_usd_ano": {"energia": round(energia_usd, 2), "manutencao": round(manut_usd, 2),
                                 "conectividade": round(conect_usd, 2)},
        "C_lic_usd_ano": p["C_lic_usd_ano"], "T_anos": T,
        "TCO_por_ponto_usd": {str(n): round(v, 2) for n, v in tco.items()},
    }
    json.dump(res, open(os.path.join(OUT, "tco.json"), "w"), indent=2)
    n10, n50, n100 = (tco[n] for n in p["N"])

    def br(x):  # formato pt-BR: 1.109,89
        return f"{x:,.2f}".replace(",", "X").replace(".", ",").replace("X", ".")

    tex = (f"Considerando $C_{{srv}}=$~{br(c_srv)}~USD, $C_{{op}}=$~{br(c_op)}~USD/ano e $T={T}$ anos, "
           f"o TCO por ponto é de {br(n10)} USD para $N=10$, {br(n50)} USD para $N=50$ e "
           f"{br(n100)} USD para $N=100$.\n")
    open(os.path.join(OUT, "tco.tex"), "w").write(tex)
    print(json.dumps(res, indent=2, ensure_ascii=False))
    print(tex)


if __name__ == "__main__":
    main()
