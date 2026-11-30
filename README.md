@'
# CashPeers · Conciliación Bancaria y Facturación (ContaPyme)

Sistema local para la ingesta transaccional, validación, deduplicación criptográfica (SHA-256) y visualización de movimientos bancarios (BBVA) y registros contables exportados de ContaPyme, respaldado por una base de datos relacional en PostgreSQL.

## Características Principales

- **Arquitectura Dual (Web y Escritorio):**
  - **Aplicación Web (`cashpeers-web/`):** Desarrollada con Next.js (App Router), TypeScript, Tailwind CSS y componentes `shadcn/ui` (Radix UI), conectada a PostgreSQL mediante Server Actions.
  - **Aplicación de Escritorio (`app_desktop.py`):** Interfaz nativa en Python con `Tkinter` para operación inmediata sin levantar servidores Node.js.
- **Deduplicación Transaccional (SHA-256):** Cada movimiento bancario genera un hash único a partir de su fecha, importe, descripción y cuenta, bloqueando registros repetidos al cargar un mismo archivo varias veces.
- **Autodetección y Limpieza de Excel:** Lectura automatizada de extractos bancarios (`.xls`) y reportes de facturación/clientes de ContaPyme (`.xlsx`).
- **Análisis Mensual y Filtros en Tiempo Real:** Clasificación automática de entradas (`+`) y salidas (`-`), agrupación por flujo mensual, búsqueda instantánea y auditoría de cargas.

## Tecnologías Utilizadas

- **Backend y Escritorio:** Python 3.11+, SQLAlchemy, Psycopg2, Pandas, OpenPyXL, XLRD, Python-Dotenv, Tkinter, Pytest.
- **Frontend Web:** Next.js, React, TypeScript, Tailwind CSS, shadcn/ui, Lucide Icons.
- **Base de Datos:** PostgreSQL 15+ (administrado con pgAdmin 4).

## Estructura del Proyecto

```text
CashPeers/
├── .env.example                 # Plantilla de variables de entorno
├── .gitignore                   # Reglas de exclusión de Git
├── requirements.txt             # Dependencias de Python
├── database_backup.sql          # Respaldo completo de esquema y datos PostgreSQL
├── app_desktop.py               # Aplicación de escritorio en Tkinter
├── create_tables.py             # Script de inicialización de tablas SQLAlchemy
├── probar_excel.py              # Script de prueba de lectura de archivos Excel
├── ver_datos.py                 # Script de inspección rápida de registros en BD
├── CashPeers App.bat            # Lanzador de 1 clic para la app de escritorio
├── CashPeers Web.bat            # Lanzador de 1 clic para el servidor web Next.js
├── cashpeers_excel.xlsx         # Archivo de ejemplo de ContaPyme
├── Historicodemovimientos.xls   # Archivo de ejemplo de extracto bancario
├── src/
│   └── cashpeers/
│       ├── config.py            # Carga de configuración y variables de entorno
│       ├── database.py          # Motor y sesión de conexión SQLAlchemy
│       ├── models.py            # Modelos relacionales de PostgreSQL
│       └── excel/               # Lectores (reader.py) y cargadores (loader.py)
├── tests/                       # Pruebas automatizadas con pytest
└── cashpeers-web/               # Aplicación web en Next.js
    ├── app/                     # Vistas (page.tsx) y Server Actions (actions.ts)
    ├── components/              # Componentes UI (shadcn/ui)
    ├── lib/                     # Utilidades de estilos
    └── package.json             # Dependencias de Node.js