# Demo Asistente IaC

Archivos para repetir la prueba del brief. El Terraform es inventado, con fallas sembradas.

## Pasos
1. Crea un repositorio y sube estos archivos (la carpeta `.github` es la que lee GitHub Copilot).
2. Escaneo del original (esperado: 18 incumplimientos):
   `pip install checkov`
   `checkov -f main.tf --compact --quiet`
3. En el chat de Copilot (o Claude), con `main.tf` abierto, pega `prompts/P1_revision.md`.
4. Pega `prompts/P2_correccion.md` y guarda la respuesta como `main_nuevo.tf`.
5. Escanea: `checkov -f main_nuevo.tf --compact --quiet`
6. Si Checkov falla, pega `prompts/P2b_ajuste_checkov.md` con el reporte.
7. Pega `prompts/P3_descripcion_pr.md` para la descripción del PR.

`main_corregido_ejemplo.tf` es la Corrección 2 de mi prueba (7 incumplimientos), por si no alcanzas a regenerarla.
Tus resultados pueden variar un poco; di en el video los números que obtengas.
