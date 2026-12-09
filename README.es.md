# Skills

[English](README.md) | **Español**

Colección de agent skills de autoría propia, mantenida por **santgabo** e instalable con [`npx skills`](https://github.com/vercel-labs/skills).

## Instalación

```sh
# Ver las skills disponibles sin instalarlas
npx skills add santgabo/skills --list

# Instalar una skill en el proyecto actual
npx skills add santgabo/skills --skill pi-slash-extensions

# Instalarla globalmente para un agente específico
npx skills add santgabo/skills --skill pi-slash-extensions --global --agent pi

# Instalar todas las skills para un agente específico
npx skills add santgabo/skills --skill '*' --agent pi
```

También puedes instalar desde un clon local, ejecutando desde la raíz del repositorio:

```sh
npx skills add . --list
npx skills add . --skill pi-slash-extensions
```

No hace falta publicar un paquete en npm: `npx` ejecuta el instalador `skills`, que obtiene las skills desde el repositorio Git o una ruta local.

## Catálogo

| Skill | Descripción |
| --- | --- |
| [create-svg-avatars](skills/create-svg-avatars/SKILL.md) | Crear avatares y familias de bots en SVG editable con figuras geométricas expresivas, ojos simples y profundidad sugerida por la perspectiva o la superposición. Usar para mascotas minimalistas tipo Grokbot, retratos de personajes con ojos de cápsula y variaciones de un avatar en este estilo. |
| [pi-slash-extensions](skills/pi-slash-extensions/SKILL.md) | Crear, modificar, revisar y depurar extensiones TypeScript para Pi Agent v1 que se invocan dentro de Pi Agent mediante comandos slash, como `/example`. Referencia verificada: Pi 1.0.1. |

La compatibilidad de instalación no implica que todas las skills sirvan para todos los agentes: revisa los requisitos del `SKILL.md` correspondiente.

## Estructura

```text
.
├── README.md
├── README.es.md
├── .gitignore
└── skills/
    ├── create-svg-avatars/
    │   ├── SKILL.md
    │   ├── assets/              # SVG de referencia: bots y retratos
    │   └── evals/
    │       ├── distinct-silhouettes/
    │       ├── explicit-style-override/
    │       ├── consistent-expression-variants/
    │       ├── extend-portrait-collection/
    │       └── edit-existing-portrait/
    └── pi-slash-extensions/
        ├── SKILL.md
        ├── references/
        │   ├── sources.md
        │   ├── packages.md
        │   ├── patterns.md
        │   └── validation.md
        └── evals/
            └── evals.json
```

Cada skill es autónoma y vive en `skills/<nombre>/`. Esta es una ubicación reconocida por el instalador; no requiere un manifiesto ni `package.json` en la raíz.

## Agregar una skill

1. Crea `skills/<nombre>/SKILL.md` con frontmatter YAML que incluya `name` y `description`.
2. Usa un nombre en minúsculas con guiones y haz que coincida con la carpeta. La descripción debe explicar qué hace la skill y cuándo usarla.
3. Mantén sus recursos dentro de su propia carpeta y enlázalos con rutas relativas:
   - `references/`: documentación de apoyo.
   - `scripts/`: utilidades ejecutables, cuando sean necesarias.
   - `assets/`: plantillas y otros recursos.
   - `evals/`: casos de evaluación, cuando existan.
4. Añade una fila al catálogo de ambos README.
5. Comprueba que el instalador la detecte:

   ```sh
   npx skills add . --list
   ```

Crea únicamente las carpetas que necesites. Evita referencias a archivos de otras skills o rutas absolutas de tu máquina: cada carpeta debe poder instalarse por separado.

Consulta el [formato Agent Skills](https://agentskills.io/specification) y la [documentación del instalador](https://github.com/vercel-labs/skills#creating-skills).
