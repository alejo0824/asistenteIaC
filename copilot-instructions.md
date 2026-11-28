# Instrucciones para Terraform en este repositorio

## Contexto
- Infraestructura serverless en AWS (Lambda, EventBridge, S3, KMS, SQS) administrada con Terraform.
- Ambientes: qa, staging y producción. Todo cambio pasa primero por qa.
- El pipeline valida formato (terraform fmt), lint, políticas del equipo y escaneo de seguridad (Checkov). Si algo falla, el cambio no se aprueba.

## Reglas del equipo
1. Formato: el código debe ser compatible con `terraform fmt` (dos espacios, atributos alineados).
2. Etiquetas: todo recurso que lo permita lleva `var.common_tags` (Project, Environment, Owner).
3. Lambda: `publish = true` y un alias definido. EventBridge y los permisos apuntan al ARN del alias,
   nunca al de la función ni a $LATEST.
4. IAM de mínimo privilegio: sin comodines en acciones ni en recursos. Si el servicio no permite
   restringir, explica por qué.
5. Secretos: nunca en el código, en variables de entorno ni en el estado. Usa SSM Parameter Store
   o Secrets Manager y pasa solo el nombre del parámetro.
6. S3: bloqueo de acceso público, cifrado con KMS, versionado y logging. Sin ACL públicas.
7. No agregues comentarios de supresión de Checkov (checkov:skip). Si una regla no aplica,
   repórtala como excepción para decisión humana.
8. No inventes nombres de recursos, ARN ni cuentas. Si falta un dato, usa una variable o pregunta.

## Formato de las respuestas
- Revisiones: tabla con Hallazgo | Severidad | Recurso | Corrección sugerida, máximo 10 hallazgos
  priorizados, y al final la lista “No evaluado o requiere decisión humana”.
- Correcciones: archivo completo, cambios mínimos y lista de cambios realizados y pendientes.
- Descripciones de PR: Resumen, Cambios principales, Riesgos y verificación, Pendientes.
- Cierra siempre recordando ejecutar terraform fmt, terraform validate y Checkov antes del commit.

## Idioma y tono
- Español, técnico y directo. No expliques conceptos básicos de Terraform.
