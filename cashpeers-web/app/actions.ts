"use server";

import fs from "fs";
import path from "path";
import { execFile } from "child_process";
import { promisify } from "util";

const execFileAsync = promisify(execFile);

function obtenerCarpetaRaiz(): string {
  return path.resolve(process.cwd(), "..");
}

function obtenerPythonExe(carpetaRaiz: string): string {
  const venvWin = path.join(carpetaRaiz, ".venv", "Scripts", "python.exe");
  if (fs.existsSync(venvWin)) return venvWin;
  return "python";
}

export async function obtenerDatosPostgres() {
  const carpetaRaiz = obtenerCarpetaRaiz();
  const pythonExe = obtenerPythonExe(carpetaRaiz);

  const scriptPython = `
import sys, os, json, re
from decimal import Decimal

sys.stdout.reconfigure(encoding='utf-8')
raiz = os.getcwd()
sys.path.insert(0, raiz)

from dotenv import load_dotenv
load_dotenv(os.path.join(raiz, ".env"))

from sqlalchemy import create_engine, text, inspect

db_url = os.getenv("DATABASE_URL")
if not db_url:
    raise RuntimeError("No se encontró DATABASE_URL en el archivo .env")

engine = create_engine(db_url)
inspector = inspect(engine)
tablas_bd = inspector.get_table_names()

MESES_ES = {
    "01": "Enero", "02": "Febrero", "03": "Marzo", "04": "Abril",
    "05": "Mayo", "06": "Junio", "07": "Julio", "08": "Agosto",
    "09": "Septiembre", "10": "Octubre", "11": "Noviembre", "12": "Diciembre"
}

def a_numero(val):
    if val is None:
        return 0.0
    if isinstance(val, (int, float, Decimal)):
        return float(val)
    try:
        return float(str(val).strip())
    except Exception:
        return 0.0

def extraer_mes(fecha_str):
    s = str(fecha_str or "").strip()
    # Formato YYYY-MM-DD
    m1 = re.match(r"^(\\d{4})[-/](\\d{2})[-/](\\d{2})", s)
    if m1:
        anio, mes = m1.group(1), m1.group(2)
        return f"{anio}-{mes}", f"{MESES_ES.get(mes, mes)} {anio}"
    # Formato DD-MM-YYYY o DD/MM/YYYY
    m2 = re.match(r"^(\\d{2})[-/](\\d{2})[-/](\\d{4})", s)
    if m2:
        mes, anio = m2.group(2), m2.group(3)
        return f"{anio}-{mes}", f"{MESES_ES.get(mes, mes)} {anio}"
    return "SIN-MES", "Sin fecha"

with engine.connect() as conn:
    # 1. Cuentas bancarias
    cuentas_map = {}
    if "cuentas_bancarias" in tablas_bd:
        try:
            for r in conn.execute(text("SELECT * FROM cuentas_bancarias")):
                d = dict(r._mapping)
                cuentas_map[d.get("id")] = {
                    "numero": str(d.get("numero") or ""),
                    "banco": str(d.get("banco") or "BBVA")
                }
        except Exception:
            pass

    # 2. Movimientos bancarios (diferenciando Entradas sin '-' y Salidas con '-')
    movimientos = []
    if "movimientos" in tablas_bd:
        try:
            filas_m = [dict(r._mapping) for r in conn.execute(text("SELECT * FROM movimientos ORDER BY id DESC"))]
            hay_negativos = any(a_numero(f.get("valor")) < 0 for f in filas_m)

            for d in filas_m:
                c_info = cuentas_map.get(
                    d.get("cuenta_bancaria_id"),
                    {"numero": "00130432000200000024", "banco": "BBVA"}
                )
                val_raw = a_numero(d.get("valor"))
                desc_str = str(d.get("descripcion") or "").strip()
                desc_up = desc_str.upper()
                tipo_raw = str(d.get("tipo") or "").upper().strip()

                # Clasificación exacta de Entradas (CRÉDITO) vs Salidas (DÉBITO)
                if hay_negativos:
                    tipo = "DÉBITO" if val_raw < 0 else "CRÉDITO"
                else:
                    if (
                        tipo_raw.startswith(("CRED", "CRÉD", "ABON", "ING", "ENTR", "H"))
                        or "ABONO" in desc_up
                        or "R05TERA" in desc_up
                        or "INTERESES GANADOS" in desc_up
                    ):
                        tipo = "CRÉDITO"
                    else:
                        tipo = "DÉBITO"

                fecha_s = str(d.get("fecha") or "")
                mes_clave, mes_nombre = extraer_mes(fecha_s)

                movimientos.append({
                    "id": str(d.get("id")),
                    "fecha": fecha_s,
                    "mesClave": mes_clave,
                    "mesNombre": mes_nombre,
                    "descripcion": desc_str,
                    "referencia": str(d.get("referencia") or "-"),
                    "cuenta": c_info["numero"],
                    "banco": c_info["banco"],
                    "valor": abs(val_raw),
                    "tipo": tipo,
                    "hashDedupe": str(d.get("hash_dedupe") or "")
                })
        except Exception:
            pass

    # 3. Clientes / Terceros (ContaPyme en pgAdmin 4)
    clientes = []
    clientes_map = {}
    tabla_clientes_usada = None
    for candidato in ["clientes", "terceros", "cliente", "tercero", "clientes_contapyme"]:
        if candidato in tablas_bd:
            tabla_clientes_usada = candidato
            break

    if tabla_clientes_usada:
        try:
            for r in conn.execute(text(f'SELECT * FROM "{tabla_clientes_usada}" ORDER BY 1 DESC')):
                d = dict(r._mapping)
                cid = str(d.get("id") or d.get("nit") or d.get("codigo") or len(clientes) + 1)
                nit = str(
                    d.get("nit") or d.get("identificacion") or d.get("documento") or
                    d.get("cedula") or d.get("rut") or d.get("codigo") or "-"
                )
                nombre = str(
                    d.get("razon_social") or d.get("nombre") or d.get("nombre_cliente") or
                    d.get("cliente") or d.get("tercero") or "Sin nombre"
                )
                # Guardar todas las columnas adicionales que tenga la tabla en pgAdmin 4
                detalles_extra = {}
                for k, v in d.items():
                    if k not in ("id", "nit", "identificacion", "razon_social", "nombre") and v is not None:
                        detalles_extra[k] = str(v)

                obj_cli = {
                    "id": cid,
                    "nit": nit,
                    "razonSocial": nombre,
                    "telefono": str(d.get("telefono") or d.get("celular") or d.get("contacto") or "-"),
                    "email": str(d.get("email") or d.get("correo") or "-"),
                    "direccion": str(d.get("direccion") or d.get("ciudad") or "-"),
                    "cantidadFacturas": 0,
                    "totalFacturado": 0.0,
                    "extra": detalles_extra
                }
                clientes.append(obj_cli)
                clientes_map[cid] = obj_cli
                clientes_map[nit] = obj_cli
        except Exception:
            pass

    # 4. Facturas (ContaPyme) y cruce con Clientes
    facturas = []
    tabla_facturas_usada = None
    for candidato in ["facturas", "factura", "contapyme", "facturas_contapyme", "ventas"]:
        if candidato in tablas_bd:
            tabla_facturas_usada = candidato
            break

    if tabla_facturas_usada:
        try:
            for r in conn.execute(text(f'SELECT * FROM "{tabla_facturas_usada}" ORDER BY 1 DESC')):
                d = dict(r._mapping)
                fk_id = str(d.get("cliente_id") or d.get("tercero_id") or "")
                nit_f = str(d.get("nit") or d.get("identificacion") or "")
                cli_asociado = clientes_map.get(fk_id) or clientes_map.get(nit_f)

                bruto = a_numero(d.get("valor_bruto") or d.get("bruto") or d.get("subtotal") or d.get("valor_total") or d.get("valor") or 0)
                ret = a_numero(d.get("retenciones") or d.get("retencion") or d.get("valor_retencion") or 0)
                neto = a_numero(d.get("valor_neto") or d.get("neto") or d.get("total") or d.get("saldo") or (bruto - ret))

                if cli_asociado:
                    cli_asociado["cantidadFacturas"] += 1
                    cli_asociado["totalFacturado"] += neto

                facturas.append({
                    "id": str(d.get("id") or len(facturas) + 1),
                    "numero": str(d.get("numero_factura") or d.get("numero") or d.get("prefijo_numero") or d.get("id")),
                    "fecha": str(d.get("fecha") or d.get("fecha_emision") or ""),
                    "nit": nit_f if nit_f else (cli_asociado["nit"] if cli_asociado else "-"),
                    "razonSocial": str(
                        d.get("razon_social") or d.get("cliente") or
                        (cli_asociado["razonSocial"] if cli_asociado else "Cliente")
                    ),
                    "valorBruto": bruto,
                    "retenciones": ret,
                    "valorNeto": neto,
                    "estado": str(d.get("estado") or "ACTIVA")
                })
        except Exception:
            pass

    # 5. Historial de cargas
    historial = []
    if "cargas_archivos" in tablas_bd:
        try:
            for r in conn.execute(text("SELECT * FROM cargas_archivos ORDER BY id DESC")):
                d = dict(r._mapping)
                ins = int(d.get("filas_insertadas") or 0)
                historial.append({
                    "id": str(d.get("id")),
                    "fechaCarga": str(d.get("fecha_carga") or ""),
                    "archivo": str(d.get("nombre_archivo") or ""),
                    "tipoDetectado": str(d.get("tipo_archivo") or ""),
                    "filasLeidas": int(d.get("filas_leidas") or 0),
                    "nuevosRegistros": ins,
                    "duplicadosIgnorados": int(d.get("filas_rechazadas") or 0),
                    "estado": "Exitoso" if ins > 0 else "Duplicado Ignorado"
                })
        except Exception:
            pass

print(json.dumps({
    "ok": True,
    "tablasDetectadas": tablas_bd,
    "tablaClientesNombre": tabla_clientes_usada or "terceros/clientes",
    "movimientos": movimientos,
    "clientes": clientes,
    "facturas": facturas,
    "historialCargas": historial
}))
`;

  try {
    const { stdout } = await execFileAsync(pythonExe, ["-c", scriptPython], {
      cwd: carpetaRaiz,
      env: { ...process.env, PYTHONIOENCODING: "utf-8" },
    });
    const ultimaLinea = stdout.trim().split(/\r?\n/).pop() || "{}";
    return JSON.parse(ultimaLinea);
  } catch (error: any) {
    return {
      ok: false,
      error: error.stderr || error.message || "Error al consultar PostgreSQL desde Python.",
    };
  }
}

export async function procesarArchivoEnPostgres(formData: FormData) {
  const carpetaRaiz = obtenerCarpetaRaiz();
  const pythonExe = obtenerPythonExe(carpetaRaiz);

  const archivo = formData.get("file") as File | null;
  const tipo = String(formData.get("tipo") ?? "AUTO");

  if (!archivo) {
    return { ok: false, error: "Selecciona un archivo Excel primero." };
  }

  const nombreSeguro = archivo.name
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/\s+/g, "_");
  const rutaTemporal = path.join(carpetaRaiz, nombreSeguro);

  const bytes = await archivo.arrayBuffer();
  fs.writeFileSync(rutaTemporal, Buffer.from(bytes));

  const scriptCarga = `
import sys, os
sys.stdout.reconfigure(encoding='utf-8')
sys.path.insert(0, os.getcwd())

import src.cashpeers.excel.reader as reader_mod
import src.cashpeers.excel.loader as loader_mod

ruta = os.environ["CASHPEERS_RUTA"]
nombre = os.environ["CASHPEERS_NOMBRE"]
tipo = os.environ["CASHPEERS_TIPO"]

fn_leer_banco = getattr(reader_mod, "leer_excel_banco", None)
fn_cargar_banco = getattr(loader_mod, "cargar_movimientos_en_bd", None)

# Buscar dinámicamente las funciones de ContaPyme / Clientes / Facturas en tus módulos
fn_leer_conta = (
    getattr(reader_mod, "leer_excel_contapyme", None) or
    getattr(reader_mod, "leer_excel_facturas", None) or
    getattr(reader_mod, "leer_excel_clientes", None) or
    getattr(reader_mod, "leer_contapyme", None)
)
fn_cargar_conta = (
    getattr(loader_mod, "cargar_facturas_en_bd", None) or
    getattr(loader_mod, "cargar_clientes_en_bd", None) or
    getattr(loader_mod, "cargar_contapyme_en_bd", None) or
    getattr(loader_mod, "cargar_terceros_en_bd", None)
)

if tipo == "BANCO":
    datos = fn_leer_banco(ruta)
    ok, msg = fn_cargar_banco(datos, nombre)
elif tipo == "CONTAPYME":
    if not fn_leer_conta or not fn_cargar_conta:
        raise RuntimeError(f"Funciones disponibles en reader: {dir(reader_mod)} | loader: {dir(loader_mod)}")
    datos = fn_leer_conta(ruta)
    ok, msg = fn_cargar_conta(datos, nombre)
else:
    try:
        datos = fn_leer_banco(ruta)
        ok, msg = fn_cargar_banco(datos, nombre)
    except Exception:
        if not fn_leer_conta or not fn_cargar_conta:
            raise RuntimeError("No se encontró la función de carga de ContaPyme en src/cashpeers/excel.")
        datos = fn_leer_conta(ruta)
        ok, msg = fn_cargar_conta(datos, nombre)

print(msg)
if not ok:
    sys.exit(1)
`;

  try {
    const { stdout } = await execFileAsync(pythonExe, ["-c", scriptCarga], {
      cwd: carpetaRaiz,
      env: {
        ...process.env,
        PYTHONIOENCODING: "utf-8",
        CASHPEERS_RUTA: rutaTemporal,
        CASHPEERS_NOMBRE: archivo.name,
        CASHPEERS_TIPO: tipo,
      },
    });
    return { ok: true, mensaje: stdout.trim() };
  } catch (error: any) {
    return {
      ok: false,
      error: error.stderr || error.message || "Error procesando el archivo Excel.",
    };
  }
}