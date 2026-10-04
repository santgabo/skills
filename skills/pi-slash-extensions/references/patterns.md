# Patrones de API comprobados en Pi 1.0.1

Estos patrones resumen los contratos distribuidos en `docs/extensions.md` y `dist/core/extensions/types.d.ts`. Comprueba esos archivos de la instalación objetivo antes de reutilizar los fragmentos. No son una capa de compatibilidad con otras versiones.

## Herramienta con datos estructurados

```ts
import { defineTool, type ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";

const greet = defineTool({
  name: "greet",
  label: "Greet",
  description: "Return a greeting for a name",
  parameters: Type.Object({ name: Type.String({ minLength: 1 }) }),
  outputSchema: Type.Object({ greeting: Type.String() }),
  annotations: { readOnlyHint: true, openWorldHint: false },
  async execute(_toolCallId, params, signal, _onUpdate, _ctx) {
    signal?.throwIfAborted();
    const greeting = `Hello, ${params.name}`;
    return {
      content: [{ type: "text", text: greeting }],
      details: { greeting },
      structuredContent: { greeting },
    };
  },
});

export default function (pi: ExtensionAPI) {
  pi.registerTool(greet);
}
```

`execute(toolCallId, params, signal, onUpdate, ctx)` recibe `ExtensionToolContext`. `defineTool()` conserva la inferencia de parámetros cuando defines la herramienta fuera de `registerTool()`.

- `content` es lo que recibe el modelo; `details` es obligatorio, aunque sea `undefined`.
- `outputSchema` describe `structuredContent`, no `details`. Si declaras el esquema, devuelve datos que lo cumplan en los resultados exitosos. Los scripts de codemode reciben esos datos, no el texto.
- Lanza un error para un fallo de ejecución. Un texto que diga "Error" dentro de un objeto exitoso no marca la herramienta como fallida.
- Si un fallo necesita conservar datos estructurados, devuelve `isError: true` con esos datos y texto explicativo.
- No uses `terminate: true` salvo que se quiera impedir el seguimiento automático del agente; la terminación exige acuerdo de todos los resultados completados del lote.
- Usa `StringEnum(["list", "add"] as const)` desde `pi-ai` para parámetros string con valores cerrados. Evita `Type.Union` de literales para estos enums por compatibilidad con proveedores Google.
- Propaga el `signal` a I/O y trabajo anidado. No reintentes un aborto como si fuera un error ordinario.
- Para salidas grandes, usa los helpers de truncado de Pi, conserva el resultado completo en una ubicación explícita y explica cómo leerlo. Consulta `truncated-tool.ts` y las firmas locales.

### Exposición

| `exposure` | Declarada al modelo | Invocable por herramientas / codemode |
| --- | --- | --- |
| `direct` | Mientras esté activa | Mientras esté activa |
| `model-only` | Mientras esté activa | Nunca |
| `codemode` | Solo si se activa explícitamente | Mientras esté registrada; codemode la lista |
| `deferred` | Solo si se activa explícitamente | Mientras esté registrada; buscable por tool search |
| `hidden` | Nunca | Nunca |

`direct` y `model-only` se activan al registrar, salvo `defaultActive: false`; las demás no. `setActiveTools()` selecciona nombres ya registrados, ignorando nombres desconocidos. No inventes un método para desregistrar herramientas; re-registra con `exposure: "hidden"` si es necesario retirarlas.

## Eventos: usa el contrato real

```ts
import { isToolCallEventType, type ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  pi.on("tool_call", (event) => {
    if (!isToolCallEventType("write", event)) return;
    if (event.input.path.length === 0) {
      return { block: true, reason: "Empty path is not allowed" };
    }
  });
}
```

El fragmento muestra narrowing y bloqueo; no constituye una política de permisos completa.

- `pi.on()` devuelve un unsubscribe. Los handlers se ejecutan en orden de carga/registro y se esperan sus promesas.
- Usa `isToolCallEventType()` para estrechar argumentos de herramientas integradas: el evento de herramientas custom tiene nombre `string` y solapa los literales.
- `tool_call` bloquea con `{ block: true, reason }`; cambia argumentos mutando `event.input`. El runtime no revalida esa mutación: preserva el esquema y valida tus cambios.
- Los handlers de `tool_result` se componen. Si redactas `content`, considera también `structuredContent`: devolver solo `content` elimina los datos estructurados.
- `input` devuelve una acción `continue`, `transform` o `handled`.
- `context` transforma mensajes sin poseer los mensajes de sistema; Pi restaura el estado de prompt/herramientas. `context_with_system` posee la transcripción completa y debe mantener un mensaje de sistema en el índice cero.
- En `before_agent_start`, prefiere editar `systemPromptOptions` frente a reemplazar todo `systemPrompt`, para conservar transiciones claras en la transcripción.
- `turn_end` y `agent_before_settle` permiten entradas propuestas y una continuación; limita y justifica `continue: true` para evitar bucles.
- `agent_settled` es final y solo notifica. `agent_end` puede ir seguido de retries, compaction o trabajo en cola.
- `provider_stream_event` es read-only y no persiste. Un handler lento retrasa el consumo del stream.

Una política para rutas debe normalizar rutas respecto a `ctx.cwd`, contemplar absolutos, `..`, symlinks y límites entre segmentos; `path.includes(".env")` es solo una ilustración, no protección fiable. Un hook de `write`/`edit` no bloquea escrituras mediante `bash`, MCP u otros procesos. Explica esa limitación y usa una sandbox del sistema operativo si hace falta aislamiento real.

## Estado y concurrencia

| Participación del dato | Mecanismo |
| --- | --- |
| Estado de herramienta asociado a la rama | Snapshot en `details` del resultado |
| Dato persistente fuera del contexto del modelo | `pi.appendEntry(customType, data)` |
| Contenido persistente que recibe el modelo | `pi.sendMessage(...)` |
| Dato compartido entre sesiones | Almacenamiento externo explícito |

Restaura estado con `ctx.sessionManager.getBranch()` en `session_start` y `session_tree`. Reinicia el estado en memoria antes de aplicar snapshots. Comprueba rol `toolResult`, nombre y estructura del dato antes de usarlo. `getEntries()` incluye historias alternativas y no es adecuado para reconstruir la rama actual.

Las lecturas que comparten estado con mutaciones también pueden necesitar `executionMode: "sequential"`. Devuelve snapshots independientes: no conserves referencias a arrays/objetos que después mutarás. Al modificar archivos, `withFileMutationQueue()` protege toda la secuencia read-modify-write; no basta con encolar únicamente el write.

`todo.ts` ilustra la reconstrucción, pero no copies ciegamente sus casts, tratamiento de errores o decisiones de concurrencia.

## Contextos, recarga y recursos

- `ExtensionContext`: eventos, sesión de lectura, modelo opcional, modo, UI, señal opcional y controles básicos.
- `ExtensionToolContext`: añade `tools` y `executeTool()`.
- `ExtensionCommandContext`: añade `waitForIdle()`, `reload()`, navegación y reemplazo de sesión.

`ctx.executeTool(name, args, options)` conserva validación, hooks y permisos. Los fallos vuelven como `isError: true`; comprueba el resultado. Las llamadas anidadas llevan `parentToolCallId` y no son entradas independientes en la transcripción. La herramienta superior decide qué resultados mostrar y preservar. El runtime agrega el usage anidado: no lo dupliques. Si haces llamadas de modelo propias, informa su `usage` en el resultado.

No llames `reload()`, `newSession()` o `waitForIdle()` desde contextos que no los ofrecen. Para iniciar un comando desde una herramienta, comprueba el contrato de `sendUserMessage()` y si hace falta `expandPromptTemplates: true`; no asumas que enviar texto con `/` despacha automáticamente comandos.

En un handler que ejecuta `await ctx.reload()`, retorna inmediatamente. Para cambios de sesión, captura solo datos planos y continúa mediante el contexto nuevo recibido en `withSession`. Usa `ctx.shutdown()` para finalizar ordenadamente.

Inicia timers/watchers/procesos desde el evento o acción que los necesita. Guarda sus handles, tolera inicialización repetida y haz cleanup idempotente en `session_shutdown`. Aborta trabajo activo y desuscribe listeners propios al cerrar. No escribas datos sensibles en logs o entradas de sesión.

## UI y modos

| Modo | `hasUI` | Capacidades |
| --- | --- | --- |
| `tui` | `true` | UI terminal completa |
| `rpc` | `true` | Diálogos y notificaciones del protocolo, no componentes terminales |
| `json`, `print` | `false` | Sin UI interactiva |

Prefiere `notify`, `setStatus`, `select`, `confirm`, `input` o widgets de líneas antes de crear componentes. Cancelar un selector/input/editor produce `undefined`; cancelar un confirm produce `false`. Usa `ctx.mode === "tui"` para `custom()`, footer/header/editor personalizados y otros métodos terminal-only. Un widget con factory de componente no equivale a un widget de líneas en RPC.

Para una operación que exige aprobación, sin UI bloquea por defecto o usa una política explícita autorizada; no apruebes silenciosamente. No mezcles rendering con el comportamiento de la herramienta.

Para componentes, lee `docs/tui.md` y sus referencias. Usa los tipos y helpers de `pi-tui`, theme y keybindings inyectados. Respeta el ancho visible con `truncateToWidth()`/`visibleWidth()`, invalida caches al cambiar estado/theme y solicita render con `tui.requestRender()`. Finaliza `ctx.ui.custom()` con `done()`, no escondiendo directamente su overlay. Propaga focus para IME si envuelves inputs. Respeta los atajos configurables del proyecto; no introduzcas checks de tecla hardcodeados.
