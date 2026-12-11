"""Genera resumen_notas.qmd a partir de planilla_correccion.xlsx.
Uso (desde trabajos/entregas): python3 generar_resumen_notas.py"""
from decimal import Decimal, ROUND_HALF_UP
import openpyxl

wb = openpyxl.load_workbook("planilla_correccion.xlsx")
fmt = lambda x: ("%g" % x).replace(".", ",")
grupos = [s for s in wb.sheetnames if s.startswith("Grupo")]
resumen = {r[0]: r for r in wb["Resumen"].iter_rows(min_row=2, values_only=True)}

secciones, filas = [], []
for g in grupos:
    ws = wb[g]
    sec_pts, sec_max, pts_g, completos, n = {}, {}, 0, 0, 0
    for sec, _, _, mx, pts in ws.iter_rows(min_row=5, max_col=5, values_only=True):
        if sec in (None, "Total") or sec.startswith(("Subtotal", "Nota", "Comentario")):
            if sec == "Comentario general":
                break
            continue
        n += 1
        sec_max[sec] = sec_max.get(sec, 0) + mx
        if isinstance(pts, (int, float)):
            completos += 1
            sec_pts[sec] = sec_pts.get(sec, 0) + pts
        if sec not in secciones:
            secciones.append(sec)
    _, titulo, _, link, integrantes, _ = resumen[g]
    if completos == n:
        tot = sum(sec_pts.values())
        nota = Decimal(str(1 + 3 * tot / 9 if tot < 9 else 4 + 3 * (tot - 9) / 6)).quantize(Decimal("0.1"), ROUND_HALF_UP)
        celdas = [fmt(sec_pts.get(s, 0)) for s in secciones] + [fmt(tot), f"**{str(nota).replace('.', ',')}**"]
    else:
        celdas = ["–"] * len(secciones) + ["–", "*pendiente*"]
    filas.append(f"| {g.replace('Grupo ', '')} | [{titulo}]({link}) | {integrantes} | " + " | ".join(celdas) + " |")

maxs = {s: 0 for s in secciones}
for sec, _, _, mx, _ in wb[grupos[0]].iter_rows(min_row=5, max_col=5, values_only=True):
    if sec in maxs:
        maxs[sec] += mx
corto = lambda s: s.split(". ", 1)[-1]
enc = "| Grupo | Título | Integrantes | " + " | ".join(f"{corto(s)} ({fmt(maxs[s])})" for s in secciones) + " | Total (15) | Nota |"
sep = "|:-:|---|---|" + ":-:|" * (len(secciones) + 2)

doc = f'''---
title: "Resumen de notas – Trabajo final"
subtitle: "Estadística Correlacional 2026"
lang: es
format:
  html:
    embed-resources: true
    page-layout: full
---

Nota en escala 1–7 con 60% de exigencia (9/15 puntos = 4,0). El título enlaza al informe de cada grupo.

{enc}
{sep}
{chr(10).join(filas)}
'''
open("resumen_notas.qmd", "w", encoding="utf-8").write(doc)
print(doc)
