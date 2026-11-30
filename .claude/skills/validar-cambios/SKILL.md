---
name: validar-cambios
description: Valida los cambios del repo bank_app antes de un commit o PR. Ejecuta analyze, pruebas de Flutter y pytest del backend, y se detiene en el primer fallo. Úsala cuando el usuario pida validar, revisar o verificar cambios.
---

# Validar cambios (bank_app)

Verifica que el trabajo actual no rompe el proyecto. Es de solo lectura: **no edites archivos, no hagas commits y no hagas push**.

## Pasos (en orden)
Ejecuta cada paso desde la carpeta indicada. Usa comandos que funcionen en Windows (PowerShell) y en macOS/Linux; no encadenes con `&&`.

1. **Análisis estático** (raíz del repo): `flutter analyze`
2. **Pruebas de la app** (raíz del repo): `flutter test`
3. **Pruebas del backend** (entra primero a la carpeta `functions`; ejecutar desde otra carpeta provoca la advertencia de `testpaths`): `pytest -q`
   - Si `pytest` no se reconoce, usa el Python del entorno virtual: en Windows `venv\Scripts\python -m pytest -q`; en macOS/Linux `venv/bin/python -m pytest -q`.
4. **Estado de Git** (raíz del repo): `git status --short`

## Condición de parada
Si el paso 1, 2 o 3 falla, **detente de inmediato**: no ejecutes los pasos siguientes. Muestra el error exacto, indica el archivo y la línea probables, y propón la corrección sin aplicarla.

## Reglas de seguridad al revisar
Con `git status` y `git diff`, avisa si el cambio incluye alguno de estos:
- Contraseñas, tokens, llaves o correos reales en código, pruebas o logs.
- CVV o número completo de tarjeta.
- Cambios en `firestore.rules` (requieren revisión humana explícita).
- Archivos que no deben versionarse: `functions/venv`, `node_modules`, `graphify-out/cache`, `.claude/settings.json`.

## Formato del informe (en español)
- Resultado de cada paso: ✅ pasó / ❌ falló / ⏭️ no se ejecutó.
- Número de pruebas que pasaron en Flutter y en pytest.
- Lista de archivos modificados.
- Alertas de seguridad, si las hay.
- Una conclusión: "Listo para commit" o "Corregir antes de commit".