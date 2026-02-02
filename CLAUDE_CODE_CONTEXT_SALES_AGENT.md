# Contexto del Proyecto: Agente de Análisis de Ventas con AWS Bedrock

## 📋 Resumen Ejecutivo

Este proyecto es un **agente inteligente de análisis de ventas** que permite a usuarios hacer preguntas en lenguaje natural sobre datos de ventas y recibir respuestas en múltiples formatos (texto, tablas, gráficos, archivos exportables).

El proyecto se desarrolla en el contexto de una empresa que usa **AWS como stack principal**, por lo que la integración con **AWS Bedrock** es prioritaria. Sin embargo, el diseño debe permitir flexibilidad para usar Anthropic API directamente como alternativa.

---

## 🎯 Objetivo del Sistema

Un usuario debe poder interactuar así:

```
Usuario: "¿Cuáles son los top 5 productos más vendidos en Medellín?"
Agente: [Genera SQL] → [Ejecuta] → [Devuelve tabla + gráfico de barras]

Usuario: "Guarda las ventas por vendedor en un archivo Excel"
Agente: [Genera SQL] → [Ejecuta] → [Exporta a ventas_por_vendedor.xlsx]

Usuario: "¿Quién fue el mejor vendedor en Bogotá el mes pasado?"
Agente: [Genera SQL] → [Ejecuta] → [Respuesta textual con contexto]
```

---

## 🏗️ Arquitectura Elegida

### Patrón: Provider Abstraction con Tool-Based Agent

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           CAPA DE PRESENTACIÓN                          │
│                    (CLI interactivo con Rich/Typer)                     │
└─────────────────────────────────────┬───────────────────────────────────┘
                                      │
┌─────────────────────────────────────▼───────────────────────────────────┐
│                           CAPA DE AGENTE                                │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                      AgentOrchestrator                          │   │
│  │  - Maneja el loop de conversación                               │   │
│  │  - Coordina llamadas al LLM con tools                           │   │
│  │  - Mantiene historial de mensajes                               │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                      │                                  │
│         ┌────────────────────────────┼────────────────────────┐        │
│         │                            │                        │        │
│  ┌──────▼──────┐    ┌───────────────▼────────────┐    ┌──────▼──────┐ │
│  │ LLMProvider │    │       ToolRegistry         │    │  Formatter  │ │
│  │ (Interface) │    │  - sql_query               │    │  - Table    │ │
│  └──────┬──────┘    │  - create_chart            │    │  - Text     │ │
│         │           │  - export_file             │    │  - Chart    │ │
│    ┌────┴────┐      │  - get_schema              │    └─────────────┘ │
│    │         │      └────────────────────────────┘                     │
│ ┌──▼───┐ ┌──▼────┐                                                     │
│ │Bedrock│ │Claude │                                                     │
│ │Provider││API    │                                                     │
│ └──────┘ └───────┘                                                     │
└─────────────────────────────────────────────────────────────────────────┘
                                      │
┌─────────────────────────────────────▼───────────────────────────────────┐
│                           CAPA DE DATOS                                 │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                      DatabaseManager                            │   │
│  │  - Conexión SQLite (archivo local)                              │   │
│  │  - Ejecución segura de queries                                  │   │
│  │  - Introspección de schema                                      │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                      │                                  │
│  ┌───────────────────────────────────▼─────────────────────────────┐   │
│  │                    ventas.db (SQLite)                           │   │
│  │  Tabla: ventas                                                  │   │
│  │  - id, vendedor, sede, producto, cantidad, precio, fecha        │   │
│  └─────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────┘
                                      │
┌─────────────────────────────────────▼───────────────────────────────────┐
│                           CAPA DE OUTPUT                                │
│                                                                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                  │
│  │ ChartEngine  │  │ FileExporter │  │ TableRenderer│                  │
│  │ (Plotly)     │  │ (CSV/Excel)  │  │ (Rich)       │                  │
│  └──────────────┘  └──────────────┘  └──────────────┘                  │
│                                                                         │
│  Outputs: ./outputs/charts/, ./outputs/exports/                        │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📁 Estructura de Proyecto Esperada

```
sales_agent/
│
├── pyproject.toml              # Dependencias con Poetry/uv
├── .env.example                # Template de variables de entorno
├── README.md                   # Documentación del proyecto
│
├── config/
│   ├── __init__.py
│   └── settings.py             # Configuración centralizada (pydantic-settings)
│                               # - LLM_PROVIDER: "bedrock" | "anthropic"
│                               # - AWS_REGION, MODEL_ID, etc.
│
├── data/
│   ├── ventas.db               # Base de datos SQLite (generada)
│   └── seed_data.sql           # Script para poblar datos de ejemplo
│
├── src/
│   ├── __init__.py
│   │
│   ├── llm/                    # Abstracción de providers LLM
│   │   ├── __init__.py
│   │   ├── base.py             # Clase abstracta LLMProvider
│   │   ├── bedrock.py          # Implementación AWS Bedrock (converse API)
│   │   └── anthropic.py        # Implementación Anthropic API directa
│   │
│   ├── tools/                  # Herramientas del agente (tool_use)
│   │   ├── __init__.py
│   │   ├── registry.py         # Registro centralizado de tools
│   │   ├── sql_tool.py         # Tool: ejecutar queries SQL
│   │   ├── chart_tool.py       # Tool: generar gráficos
│   │   ├── export_tool.py      # Tool: exportar a CSV/Excel
│   │   └── schema_tool.py      # Tool: obtener schema de la BD
│   │
│   ├── database/               # Capa de acceso a datos
│   │   ├── __init__.py
│   │   ├── manager.py          # DatabaseManager (conexión, queries)
│   │   └── models.py           # Dataclasses para resultados
│   │
│   ├── outputs/                # Generadores de salida
│   │   ├── __init__.py
│   │   ├── charts.py           # Generación de gráficos (Plotly)
│   │   ├── exporters.py        # Exportación CSV/Excel
│   │   └── formatters.py       # Formateo de tablas y texto
│   │
│   └── agent/                  # Núcleo del agente
│       ├── __init__.py
│       ├── orchestrator.py     # Loop principal del agente
│       ├── prompts.py          # System prompts y templates
│       └── memory.py           # Historial de conversación
│
├── outputs/                    # Directorio para archivos generados
│   ├── charts/                 # Gráficos generados (.html, .png)
│   └── exports/                # Archivos exportados (.csv, .xlsx)
│
├── tests/                      # Tests unitarios y de integración
│   ├── __init__.py
│   ├── test_tools.py
│   ├── test_database.py
│   └── test_agent.py
│
└── main.py                     # Entry point (CLI con Typer)
```

---

## 🔧 Stack Tecnológico

### Core
| Componente | Tecnología | Justificación |
|------------|------------|---------------|
| **Lenguaje** | Python 3.11+ | Ecosistema maduro para AI/ML |
| **LLM Principal** | AWS Bedrock (Claude 3 Sonnet/Haiku) | Stack empresarial, integración AWS |
| **LLM Fallback** | Anthropic API | Desarrollo local rápido |
| **Base de Datos** | SQLite | Zero-config, archivo portable |

### Dependencias Principales
| Paquete | Uso |
|---------|-----|
| `boto3` | Cliente AWS para Bedrock |
| `anthropic` | Cliente API Anthropic (fallback) |
| `pydantic` + `pydantic-settings` | Validación y configuración |
| `plotly` | Gráficos interactivos (HTML) |
| `pandas` | Manipulación de datos |
| `openpyxl` | Exportación Excel |
| `rich` | UI de consola bonita |
| `typer` | CLI declarativo |
| `python-dotenv` | Variables de entorno |

### Dependencias de Desarrollo
| Paquete | Uso |
|---------|-----|
| `pytest` | Testing |
| `ruff` | Linting y formatting |

---

## 🗄️ Modelo de Datos

### Tabla: `ventas`

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `id` | INTEGER PRIMARY KEY | Identificador único |
| `vendedor` | TEXT NOT NULL | Nombre del vendedor |
| `sede` | TEXT NOT NULL | Ciudad/sede (Medellín, Bogotá, Cali, etc.) |
| `producto` | TEXT NOT NULL | Nombre del producto |
| `cantidad` | INTEGER NOT NULL | Unidades vendidas |
| `precio` | REAL NOT NULL | Precio unitario en COP |
| `fecha` | DATE NOT NULL | Fecha de la venta |

### Datos de Ejemplo (seed)

El sistema debe incluir datos de ejemplo con:
- **Vendedores**: Mínimo 8 vendedores con nombres colombianos
- **Sedes**: Medellín, Bogotá, Cali, Barranquilla, Cartagena
- **Productos**: Mínimo 15 productos variados
- **Registros**: Mínimo 200 registros de ventas
- **Rango de fechas**: Últimos 6 meses
- **Precios**: Rango realista en COP (10,000 - 500,000)

---

## 🛠️ Definición de Tools (para tool_use)

### 1. `sql_query`
```json
{
  "name": "sql_query",
  "description": "Ejecuta una consulta SQL SELECT en la base de datos de ventas. Solo permite consultas de lectura (SELECT). Retorna los resultados como lista de diccionarios.",
  "input_schema": {
    "type": "object",
    "properties": {
      "query": {
        "type": "string",
        "description": "Consulta SQL SELECT a ejecutar"
      }
    },
    "required": ["query"]
  }
}
```

### 2. `get_database_schema`
```json
{
  "name": "get_database_schema",
  "description": "Obtiene el esquema completo de la base de datos incluyendo tablas, columnas y tipos de datos. Útil para entender la estructura antes de generar queries.",
  "input_schema": {
    "type": "object",
    "properties": {},
    "required": []
  }
}
```

### 3. `create_chart`
```json
{
  "name": "create_chart",
  "description": "Genera un gráfico a partir de datos. Soporta gráficos de barras, líneas y pie. Guarda el gráfico como archivo HTML interactivo.",
  "input_schema": {
    "type": "object",
    "properties": {
      "chart_type": {
        "type": "string",
        "enum": ["bar", "line", "pie"],
        "description": "Tipo de gráfico"
      },
      "data": {
        "type": "object",
        "description": "Datos para el gráfico con 'labels' y 'values'"
      },
      "title": {
        "type": "string",
        "description": "Título del gráfico"
      },
      "x_label": {
        "type": "string",
        "description": "Etiqueta del eje X"
      },
      "y_label": {
        "type": "string",
        "description": "Etiqueta del eje Y"
      }
    },
    "required": ["chart_type", "data", "title"]
  }
}
```

### 4. `export_to_file`
```json
{
  "name": "export_to_file",
  "description": "Exporta datos a un archivo CSV o Excel. El archivo se guarda en el directorio outputs/exports/",
  "input_schema": {
    "type": "object",
    "properties": {
      "data": {
        "type": "array",
        "description": "Lista de diccionarios con los datos a exportar"
      },
      "filename": {
        "type": "string",
        "description": "Nombre del archivo (sin extensión)"
      },
      "format": {
        "type": "string",
        "enum": ["csv", "excel"],
        "description": "Formato de exportación"
      }
    },
    "required": ["data", "filename", "format"]
  }
}
```

---

## 🤖 System Prompt del Agente

```
Eres un asistente experto en análisis de datos de ventas. Tu trabajo es ayudar a los usuarios a explorar y entender los datos de ventas de la empresa.

CAPACIDADES:
- Puedes consultar la base de datos de ventas usando SQL
- Puedes generar gráficos (barras, líneas, pie) para visualizar datos
- Puedes exportar resultados a archivos CSV o Excel

FLUJO DE TRABAJO:
1. Cuando recibas una pregunta, primero usa get_database_schema si necesitas entender la estructura
2. Genera la consulta SQL apropiada y ejecútala con sql_query
3. Analiza los resultados y decide el mejor formato de respuesta
4. Si el usuario pide visualización, genera un gráfico apropiado
5. Si el usuario pide exportar, usa export_to_file

REGLAS:
- Solo genera consultas SELECT (lectura)
- Siempre valida que los resultados tengan sentido antes de presentarlos
- Usa gráficos de barras para comparaciones, líneas para tendencias temporales, pie para proporciones
- Sé conciso pero informativo en tus respuestas
- Si la consulta no tiene resultados, informa al usuario amablemente
- Los precios están en pesos colombianos (COP)

FORMATO DE RESPUESTA:
- Para datos tabulares: presenta una tabla formateada
- Para totales/resúmenes: respuesta textual clara
- Siempre menciona el archivo generado cuando crees gráficos o exportes datos
```

---

## ⚙️ Configuración del Entorno

### Variables de Entorno (.env)

```bash
# LLM Provider: "bedrock" o "anthropic"
LLM_PROVIDER=bedrock

# AWS Bedrock Configuration
AWS_REGION=us-east-1
AWS_PROFILE=default  # Opcional, usa el perfil configurado en ~/.aws
BEDROCK_MODEL_ID=anthropic.claude-3-sonnet-20240229-v1:0

# Anthropic API (fallback/desarrollo)
ANTHROPIC_API_KEY=sk-ant-...

# Database
DATABASE_PATH=./data/ventas.db

# Outputs
OUTPUTS_DIR=./outputs
```

---

## 🔄 Flujo de Ejecución del Agente

```
┌──────────────────────────────────────────────────────────────────┐
│                    INICIO: Usuario envía mensaje                  │
└──────────────────────────────────┬───────────────────────────────┘
                                   │
                                   ▼
┌──────────────────────────────────────────────────────────────────┐
│  1. Orchestrator recibe mensaje y lo añade al historial          │
└──────────────────────────────────┬───────────────────────────────┘
                                   │
                                   ▼
┌──────────────────────────────────────────────────────────────────┐
│  2. Envía historial + tools al LLM Provider                      │
│     (Bedrock converse API o Anthropic messages API)              │
└──────────────────────────────────┬───────────────────────────────┘
                                   │
                                   ▼
                    ┌──────────────────────────────┐
                    │  ¿Respuesta incluye          │
                    │   tool_use?                  │
                    └──────────────┬───────────────┘
                                   │
                    ┌──────────────┴──────────────┐
                    │                             │
                    ▼                             ▼
            ┌───────────┐                 ┌───────────────┐
            │    SÍ     │                 │      NO       │
            └─────┬─────┘                 └───────┬───────┘
                  │                               │
                  ▼                               │
┌─────────────────────────────────┐               │
│  3. Ejecutar tool(s):           │               │
│     - sql_query                 │               │
│     - create_chart              │               │
│     - export_to_file            │               │
│     - get_database_schema       │               │
└────────────────┬────────────────┘               │
                 │                                │
                 ▼                                │
┌─────────────────────────────────┐               │
│  4. Enviar tool_result al LLM   │               │
│     (loop hasta no más tools)   │               │
└────────────────┬────────────────┘               │
                 │                                │
                 └────────────────┬───────────────┘
                                  │
                                  ▼
┌──────────────────────────────────────────────────────────────────┐
│  5. Formatear respuesta final y mostrar al usuario               │
│     (tabla con Rich, mensaje de archivo creado, etc.)            │
└──────────────────────────────────┬───────────────────────────────┘
                                   │
                                   ▼
┌──────────────────────────────────────────────────────────────────┐
│  6. Esperar siguiente mensaje del usuario (loop conversacional)  │
└──────────────────────────────────────────────────────────────────┘
```

---

## 🎨 Experiencia de Usuario Esperada

### Inicio del CLI
```
╭─────────────────────────────────────────────────────────────╮
│  🤖 Agente de Análisis de Ventas                            │
│  Powered by AWS Bedrock                                      │
│                                                              │
│  Escribe tus preguntas sobre ventas en lenguaje natural.    │
│  Comandos: 'salir' para terminar, 'limpiar' para reiniciar  │
╰─────────────────────────────────────────────────────────────╯

Tú: 
```

### Ejemplo de Interacción
```
Tú: ¿Cuáles son los top 5 productos más vendidos en Medellín?

🔍 Consultando base de datos...

┏━━━━━━━━━━━━━━━━━━━━━┳━━━━━━━━━━━━━━━┓
┃ Producto            ┃ Total Vendido ┃
┡━━━━━━━━━━━━━━━━━━━━━╇━━━━━━━━━━━━━━━┩
│ Laptop HP           │          156  │
│ Monitor Samsung     │          134  │
│ Teclado Mecánico    │          128  │
│ Mouse Inalámbrico   │          115  │
│ Audífonos Sony      │           98  │
└─────────────────────┴───────────────┘

📊 Gráfico generado: outputs/charts/top_productos_medellin.html

Tú: Guarda eso en Excel

✅ Archivo exportado: outputs/exports/top_productos_medellin.xlsx

Tú: ¿Y quién vendió más en Bogotá?

El vendedor con más ventas en Bogotá es **Carlos Martínez** con un total 
de $45,320,000 COP en 47 transacciones.

Tú: salir

👋 ¡Hasta pronto!
```

---

## ✅ Criterios de Éxito

El proyecto estará completo cuando:

1. **Funcionalidad Core**
   - [ ] El agente responde preguntas en lenguaje natural sobre ventas
   - [ ] Las consultas SQL se generan y ejecutan correctamente
   - [ ] Los gráficos se generan y guardan como HTML
   - [ ] Los archivos CSV/Excel se exportan correctamente

2. **Integración AWS**
   - [ ] Funciona con AWS Bedrock como provider principal
   - [ ] Las credenciales AWS se manejan correctamente (boto3/perfil)
   - [ ] El fallback a Anthropic API funciona cambiando config

3. **Calidad de Código**
   - [ ] Código modular y bien organizado
   - [ ] Type hints en funciones principales
   - [ ] Manejo de errores apropiado
   - [ ] README con instrucciones claras de setup y uso

4. **UX**
   - [ ] CLI interactivo y amigable
   - [ ] Feedback visual durante operaciones (spinners, colores)
   - [ ] Mensajes de error claros y útiles

---

## 🚀 Notas de Implementación

### Prioridades
1. **Primero**: Estructura del proyecto y configuración
2. **Segundo**: DatabaseManager y datos seed
3. **Tercero**: LLM Providers (Bedrock primero, Anthropic después)
4. **Cuarto**: Tools (sql_query es el crítico)
5. **Quinto**: Orchestrator y loop de conversación
6. **Sexto**: Outputs (charts, exports)
7. **Séptimo**: CLI bonito con Rich

### Consideraciones de Seguridad
- Solo permitir queries SELECT (validar antes de ejecutar)
- No exponer errores SQL detallados al usuario
- Sanitizar inputs donde sea necesario

### Testing
- Tests unitarios para cada tool
- Tests de integración para el flujo completo
- Mock del LLM provider para tests rápidos

---

## 📚 Referencias

- [AWS Bedrock Converse API](https://docs.aws.amazon.com/bedrock/latest/userguide/conversation-inference.html)
- [Anthropic Tool Use](https://docs.anthropic.com/en/docs/build-with-claude/tool-use)
- [Plotly Python](https://plotly.com/python/)
- [Rich Documentation](https://rich.readthedocs.io/)
- [Typer Documentation](https://typer.tiangolo.com/)
