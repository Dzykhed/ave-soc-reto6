# Auditorías Técnicas de Postura y Directorio Activo

Artefactos originales generados por las herramientas de evaluación en `UBU-SOC` y `WIN-SRV22-EN`:

| Herramienta | Activo Evaluado | Resultado Principal | Archivo(s) |
| :--- | :--- | :--- | :--- |              
| **Lynis `3.0.9`** | `UBU-SOC` (`10.10.10.20`) | `Hardening Index: 61 / 100` (`255` pruebas) | [lynis-resumen.txt](lynis/lynis-resumen.txt) · [lynis-report.dat](lynis/lynis-report.dat) |
| **PingCastle** | Dominio `ave.local` | `Domain Risk Level: 55 / 100` (`Trusts: 0/100`) | [ad_hc_ave.local.html](pingcastle/ad_hc_ave.local.html) |
| **Microsoft Policy Analyzer** | GPOs `ave.local` vs `MS-WS2022-Baseline` | `363` ítems comparados (`.tsv` + `.PolicyRules`) | [PolicyAnalyzer_Comparativa_363_items.tsv](policy-analyzer/PolicyAnalyzer_Comparativa_363_items.tsv) · [AVE-Local-GPOs.PolicyRules](policy-analyzer/AVE-Local-GPOs.PolicyRules) |

*(Nota: el análisis completo y las capturas de postura están en [entregables/04-postura-hardening-10-controles.md](../entregables/04-postura-hardening-10-controles.md)).*
