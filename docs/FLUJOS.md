# Diagramas de flujo

Los diagramas están en [Mermaid](https://mermaid.js.org/): GitHub los dibuja directamente al abrir este archivo.

## 1. Arquitectura general
```mermaid
flowchart LR
    App["App Flutter<br/>(Riverpod, go_router)"]
    API["API Node + TypeScript<br/>(JWT)"]
    Auth["Firebase Auth"]
    FS[("Firestore")]
    CF["Cloud Functions Python<br/>transfer_funds · assistant_chat"]
    LLM["Modelo de IA<br/>(Gemini)"]
    MCP["Servidor MCP<br/>(mcp_server.py)"]

    App -- "login" --> Auth
    App -- "lectura (reglas por usuario)" --> FS
    App -- "callable + ID token" --> CF
    App -. "REST + JWT (opcional)" .-> API
    API -- "verifyIdToken" --> Auth
    API -- "lectura" --> FS
    API -- "POST transfer_funds + JWT" --> CF
    CF -- "transacción atómica" --> FS
    CF -- "tool-use" --> LLM
    MCP -. "mismas herramientas" .-> FS
```

## 2. Transferencia de punta a punta
```mermaid
sequenceDiagram
    actor U as Usuario
    participant A as App (TransferPage)
    participant N as TransferNotifier
    participant F as Cloud Function transfer_funds
    participant DB as Firestore

    U->>A: Cuenta destino, monto, nota
    A->>A: Valida formulario (cuenta, monto > 0)
    A->>N: submit(TransferRequest + operationId)
    N->>F: callable (ID token en la cabecera)
    F->>F: Autenticación y validación de reglas (transfer_rules)
    F->>DB: Transacción: lee cuentas y operación previa
    alt operationId ya usado con los mismos datos
        F-->>N: resultado original (duplicate = true)
    else operación nueva
        F->>F: Calcula comisión en el servidor
        F->>DB: Actualiza saldos, crea 2 movimientos (+ Fee) y guarda la operación
        F-->>N: ok, nuevo saldo, referencia, comisión
    end
    alt éxito
        N-->>A: TransferSuccess
        A->>A: Notificación local, refresca dashboard
        A-->>U: Mensaje y regreso al dashboard
    else error de negocio
        F-->>N: HttpsError con reason estable
        N-->>A: TransferError(reason)
        A-->>U: Mensaje traducido (es/en)
    end
```

## 3. Inicio de sesión y arranque
```mermaid
flowchart TD
    S([Inicio de la app]) --> C{¿Sesión guardada?}
    C -- Sí --> D[Dashboard]
    C -- No --> L[Pantalla de login]
    L --> V{Credenciales válidas<br/>en Firebase Auth}
    V -- Sí --> D
    V -- No --> E[Error tipado Failure<br/>mensaje al usuario] --> L
    D --> R{Rutas protegidas<br/>go_router}
    R -- "sin sesión" --> L
```

## 4. Asistente con IA (lenguaje natural)
```mermaid
sequenceDiagram
    actor U as Usuario
    participant A as App (AssistantPage)
    participant F as Cloud Function assistant_chat
    participant M as Modelo (Gemini)
    participant T as BankTools

    U->>A: "manda 150 a Carlos"
    A->>F: mensaje (máx. 300 caracteres) + historial recortado
    F->>F: Auth, cuota diaria (40) y presupuesto de tiempo
    loop hasta 5 pasos
        F->>M: mensaje + herramientas (get_balances, list_favorites, quote_fee, prepare_transfer)
        M-->>F: elige una herramienta
        F->>T: ejecuta (solo lectura; el modelo ve A1/A2, no números completos)
        T-->>F: resultado
    end
    F-->>A: respuesta en texto + propuesta de transferencia
    A->>A: Revalida la propuesta (cuenta propia, monto, límite Q 5,000)
    A-->>U: Resumen con Confirmar / Cancelar
    U->>A: Confirmar
    A->>F: transfer_funds (flujo 2)
    Note over F,M: El modelo nunca mueve dinero: solo prepara la propuesta
```

## 5. Pipeline de CI/CD
```mermaid
flowchart LR
    P[Push o Pull Request] --> Q[quality<br/>format · analyze · test · cobertura]
    P --> B[backend<br/>pytest de functions/]
    P --> Y[api<br/>typecheck · jest]
    Q --> K{¿master?}
    K -- Sí --> APK[build-apk<br/>APK de desarrollo]
    APK --> R[Release con tag vX.Y.Z]
```
