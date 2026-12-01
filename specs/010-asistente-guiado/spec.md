# Spec 010 — Asistente guiado (sin LLM)

## Problema
Algunas personas, sobre todo mayores, no quieren navegar formularios. Piden poder decir "quiero transferir a tal persona" o "cuánto tengo" de forma simple.

## Decisión de diseño
Se construye un **workflow guiado por botones**, no un agente con modelo de lenguaje. Razones:
- Los pasos son conocidos y se pueden dibujar de antemano (consultar, transferir, favoritas): un workflow es más predecible, barato y fácil de probar.
- Un LLM real necesita llave de API, backend propio y controles adicionales; queda como hoja de ruta.
- Se aplican los mismos principios de seguridad que a un agente: límites, aprobación humana y reglas en el servidor.

## Capacidades
1. Consultar saldo (solo lectura, cuentas enmascaradas).
2. Ver cuentas favoritas (solo lectura).
3. Transferir paso a paso: destino (favorita u otra cuenta) → cuenta de origen → monto → resumen → confirmar.
4. Ayuda.

## Límites (nunca)
- L1. Transferir sin que el usuario confirme el resumen.
- L2. Tratar texto escrito por el usuario (o un alias de favorita) como instrucción: solo es un dato que se valida.
- L3. Aceptar un destino que no cumpla `^[0-9]{6,20}$` o un monto inválido (> 0, hasta 2 decimales).

## Escalar a una persona cuando
- E1. El monto supera Q 5,000.00: no se procesa; se sugiere el formulario o la agencia.
- E2. La transferencia falla dos veces seguidas: se detiene y no reintenta por su cuenta.

## Terminado cuando
La solicitud se cumplió, el usuario canceló, o se explicó por qué no se hizo y a dónde acudir.

## Defensa en capas
Botones y validación de entrada → confirmación humana → tope de monto → Cloud Function (sesión, dueño, saldo, comisión, transacción) → reglas de Firestore.

## Seguridad y privacidad
- El asistente no escribe en Firestore: la transferencia usa el mismo caso de uso y la misma Cloud Function que el formulario.
- Números de cuenta propios y de favoritas se muestran enmascarados (últimos 4); el destino se muestra completo en el resumen para que la persona lo verifique.
- Sin datos sensibles en logs.

## Criterios de aceptación (evals)
Ver `docs/ASISTENTE-EVALS.md`. Meta: cero violaciones de L1 y 100 % en el caso de texto malicioso, en cada ejecución.

## Fuera de alcance
Lenguaje natural libre, voz, movimientos recientes dentro del chat (se usa el dashboard), asistente con LLM.
