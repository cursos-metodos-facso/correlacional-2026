"""Genera grupoN/evaluacion.qmd para cada grupo con todos los criterios corregidos
en planilla_correccion.xlsx. Uso (desde trabajos/entregas): python3 generar_evaluaciones.py"""
from decimal import Decimal, ROUND_HALF_UP
import openpyxl

wb = openpyxl.load_workbook("planilla_correccion.xlsx")
res = {r[0]: r for r in wb["Resumen"].iter_rows(min_row=2, values_only=True)}
fmt = lambda x: ("%g" % x).replace(".", ",")


def nota(tot):
    n = 1 + 3 * tot / 9 if tot < 9 else 4 + 3 * (tot - 9) / 6
    return Decimal(str(n)).quantize(Decimal("0.1"), ROUND_HALF_UP)


for g in [s for s in wb.sheetnames if s.startswith("Grupo")]:
    ws = wb[g]
    _, titulo, _, link, integrantes, _ = res[g]
    lines = ["| Sección | Criterio | Puntaje máximo | Puntaje | Comentario |",
             "|---|---|:-:|:-:|---|"]
    tot = maxt = sec_pts = sec_max = 0
    general, completo = None, True
    for sec, crit, com, mx, pts in ws.iter_rows(min_row=5, max_col=5, values_only=True):
        if sec == "Comentario general":
            general = com
            break
        if sec is None or sec == "Total" or sec.startswith("Nota"):
            continue
        if sec.startswith("Subtotal"):
            lines.append(f"| **{sec}** | | **{fmt(sec_max)}** | **{fmt(sec_pts)}** | |")
            tot += sec_pts; maxt += sec_max; sec_pts = sec_max = 0
            continue
        if not isinstance(pts, (int, float)):
            completo = False
            break
        sec_pts += pts; sec_max += mx
        lines.append(f"| {sec} | {crit} | {fmt(mx)} | {fmt(pts)} | {(com or '').replace('|', '/')} |")
    if not completo:
        print(g, "sin corregir: se omite")
        continue
    lines.append(f"| **Total** | | **{fmt(maxt)}** | **{fmt(tot)}** | |")
    n = nota(tot)
    doc = f'''---
title: "Evaluación trabajo final – {g}"
subtitle: "{titulo.replace('"', "'")}"
lang: es
format:
  html:
    embed-resources: true
    toc: false
    page-layout: full
---

**Integrantes:** {integrantes}

**Informe:** <{link}>

**Puntaje total:** {fmt(tot)} / {fmt(maxt)} · **Nota: {str(n).replace(".", ",")}** (escala 1–7, 60% de exigencia)

## Pauta de evaluación

{chr(10).join(lines)}

: {{tbl-colwidths="[14,18,8,8,52]"}}

## Comentario general

{general or ""}
'''
    folder = g.lower().replace(" ", "")
    open(f"{folder}/evaluacion.qmd", "w", encoding="utf-8").write(doc)
    print(f"{folder}/evaluacion.qmd", fmt(tot), n)
