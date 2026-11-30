import os
import re
import sys
import tkinter as tk
from tkinter import ttk, filedialog, messagebox
from decimal import Decimal
from dotenv import load_dotenv
from sqlalchemy import create_engine, text, inspect

# Asegurar que Python encuentre el paquete src.cashpeers
RAIZ_PROYECTO = os.path.dirname(os.path.abspath(__file__))
if RAIZ_PROYECTO not in sys.path:
    sys.path.insert(0, RAIZ_PROYECTO)

load_dotenv(os.path.join(RAIZ_PROYECTO, ".env"))

MESES_ES = {
    "01": "Enero", "02": "Febrero", "03": "Marzo", "04": "Abril",
    "05": "Mayo", "06": "Junio", "07": "Julio", "08": "Agosto",
    "09": "Septiembre", "10": "Octubre", "11": "Noviembre", "12": "Diciembre"
}


def formato_cop(valor: float) -> str:
    """Formatea un número al estándar de pesos colombianos ($ 1.234.567,89)."""
    texto = f"{abs(valor):,.2f}"
    texto = texto.replace(",", "X").replace(".", ",").replace("X", ".")
    return f"$ {texto}"


def a_numero(val) -> float:
    if val is None:
        return 0.0
    if isinstance(val, (int, float, Decimal)):
        return float(val)
    try:
        return float(str(val).strip())
    except Exception:
        return 0.0


def extraer_mes(fecha_str: str):
    s = str(fecha_str or "").strip()
    m1 = re.match(r"^(\d{4})[-/](\d{2})[-/](\d{2})", s)
    if m1:
        anio, mes = m1.group(1), m1.group(2)
        return f"{anio}-{mes}", f"{MESES_ES.get(mes, mes)} {anio}"
    m2 = re.match(r"^(\d{2})[-/](\d{2})[-/](\d{4})", s)
    if m2:
        mes, anio = m2.group(2), m2.group(3)
        return f"{anio}-{mes}", f"{MESES_ES.get(mes, mes)} {anio}"
    return "SIN-MES", "Sin fecha"


class CashPeersDesktopApp(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("CashPeers · Conciliación Bancaria y Clientes ContaPyme (Escritorio)")
        self.geometry("1280x780")
        self.minsize(1050, 650)
        self.configure(bg="#f4f4f5")

        # Estado en memoria sincronizado con PostgreSQL (pgAdmin 4)
        self.movimientos = []
        self.clientes = []
        self.facturas = []
        self.historial = []
        self.columnas_extra_clientes = []
        self.ruta_archivo_seleccionado = tk.StringVar(value="")
        self.tipo_carga_var = tk.StringVar(value="AUTO")
        self.mes_filtro_var = tk.StringVar(value="TODOS")
        self.tipo_mov_filtro_var = tk.StringVar(value="TODOS")
        self.busqueda_var = tk.StringVar(value="")

        self._configurar_estilos()
        self._construir_interfaz()
        self.sincronizar_bd()

    def _configurar_estilos(self):
        style = ttk.Style(self)
        style.theme_use("clam")

        # Colores sobrios estilo shadcn/ui (Zinc)
        style.configure("TFrame", background="#f4f4f5")
        style.configure("Card.TFrame", background="#ffffff", relief="solid", borderwidth=1)
        style.configure("TLabel", background="#f4f4f5", foreground="#18181b", font=("Segoe UI", 10))
        style.configure("Card.TLabel", background="#ffffff", foreground="#18181b", font=("Segoe UI", 10))
        style.configure("Muted.TLabel", background="#ffffff", foreground="#71717a", font=("Segoe UI", 9))
        style.configure("Header.TLabel", background="#f4f4f5", foreground="#18181b", font=("Segoe UI", 16, "bold"))
        style.configure("SubHeader.TLabel", background="#f4f4f5", foreground="#047857", font=("Segoe UI", 9, "bold"))

        # Botones
        style.configure(
            "Primary.TButton",
            background="#18181b",
            foreground="#ffffff",
            font=("Segoe UI", 9, "bold"),
            padding=(12, 6),
        )
        style.map("Primary.TButton", background=[("active", "#27272a"), ("disabled", "#a1a1aa")])

        style.configure(
            "Secondary.TButton",
            background="#ffffff",
            foreground="#18181b",
            font=("Segoe UI", 9),
            padding=(10, 6),
        )
        style.map("Secondary.TButton", background=[("active", "#e4e4e7")])

        # Tablas (Treeview)
        style.configure(
            "Treeview",
            background="#ffffff",
            fieldbackground="#ffffff",
            foreground="#18181b",
            rowheight=28,
            font=("Segoe UI", 9),
        )
        style.configure(
            "Treeview.Heading",
            background="#f4f4f5",
            foreground="#52525b",
            font=("Segoe UI", 9, "bold"),
            padding=(6, 6),
        )
        style.map("Treeview", background=[("selected", "#e4e4e7")], foreground=[("selected", "#18181b")])

        # Pestañas (Notebook)
        style.configure("TNotebook", background="#f4f4f5", borderwidth=0)
        style.configure("TNotebook.Tab", font=("Segoe UI", 9, "bold"), padding=(14, 6), background="#e4e4e7")
        style.map("TNotebook.Tab", background=[("selected", "#ffffff")], foreground=[("selected", "#18181b")])

    def _construir_interfaz(self):
        contenedor = ttk.Frame(self, padding=16)
        contenedor.pack(fill="both", expand=True)

        # 1. Encabezado superior
        header_frame = ttk.Frame(contenedor)
        header_frame.pack(fill="x", pady=(0, 12))

        titulos = ttk.Frame(header_frame)
        titulos.pack(side="left", fill="x", expand=True)
        ttk.Label(titulos, text="CashPeers · Conciliación Mensual y Clientes ContaPyme", style="Header.TLabel").pack(anchor="w")
        self.lbl_estado_bd = ttk.Label(
            titulos,
            text="● Conectando a PostgreSQL local (pgAdmin 4)...",
            style="SubHeader.TLabel",
        )
        self.lbl_estado_bd.pack(anchor="w", pady=(2, 0))

        ttk.Button(
            header_frame,
            text="↻ Sincronizar con pgAdmin 4",
            style="Secondary.TButton",
            command=self.sincronizar_bd,
        ).pack(side="right")

        # 2. Tarjeta de Ingesta de Archivos Excel
        card_ingesta = ttk.Frame(contenedor, style="Card.TFrame", padding=14)
        card_ingesta.pack(fill="x", pady=(0, 12))

        ttk.Label(
            card_ingesta,
            text="Ingesta Transaccional de Archivos Excel (.xls, .xlsx)",
            style="Card.TLabel",
            font=("Segoe UI", 10, "bold"),
        ).pack(anchor="w")
        ttk.Label(
            card_ingesta,
            text="Sube extractos bancarios (BBVA) o archivos de ContaPyme directamente a PostgreSQL.",
            style="Muted.TLabel",
        ).pack(anchor="w", pady=(0, 8))

        fila_carga = ttk.Frame(card_ingesta, style="Card.TFrame")
        fila_carga.pack(fill="x")

        combo_tipo = ttk.Combobox(
            fila_carga,
            textvariable=self.tipo_carga_var,
            values=["AUTO", "BANCO", "CONTAPYME"],
            state="readonly",
            width=18,
            font=("Segoe UI", 9),
        )
        combo_tipo.pack(side="left", padx=(0, 8))

        ttk.Button(
            fila_carga,
            text="Seleccionar archivo...",
            style="Secondary.TButton",
            command=self.seleccionar_archivo,
        ).pack(side="left", padx=(0, 8))

        self.lbl_archivo = ttk.Label(fila_carga, text="Ningún archivo seleccionado", style="Muted.TLabel")
        self.lbl_archivo.pack(side="left", fill="x", expand=True)

        ttk.Button(
            fila_carga,
            text="Cargar en PostgreSQL",
            style="Primary.TButton",
            command=self.procesar_archivo,
        ).pack(side="right")

        # 3. Tarjetas de Indicadores (KPIs)
        kpis_frame = ttk.Frame(contenedor)
        kpis_frame.pack(fill="x", pady=(0, 12))
        for i in range(4):
            kpis_frame.columnconfigure(i, weight=1)

        self.lbl_kpi_entradas = self._crear_tarjeta_kpi(kpis_frame, 0, "ENTRADAS / ABONOS (+)", "$ 0,00", "#047857")
        self.lbl_kpi_salidas = self._crear_tarjeta_kpi(kpis_frame, 1, "SALIDAS / RETIROS (-)", "$ 0,00", "#dc2626")
        self.lbl_kpi_neto = self._crear_tarjeta_kpi(kpis_frame, 2, "FLUJO NETO DEL PERIODO", "$ 0,00", "#18181b")
        self.lbl_kpi_clientes = self._crear_tarjeta_kpi(kpis_frame, 3, "CLIENTES CONTAPYME EN BD", "0 clientes", "#1d4ed8")

        # 4. Barra de Filtros (Separación por Meses, Búsqueda y Tipo)
        filtros_card = ttk.Frame(contenedor, style="Card.TFrame", padding=10)
        filtros_card.pack(fill="x", pady=(0, 10))

        ttk.Label(filtros_card, text="Mes:", style="Card.TLabel", font=("Segoe UI", 9, "bold")).pack(side="left", padx=(4, 6))
        self.combo_meses = ttk.Combobox(
            filtros_card,
            textvariable=self.mes_filtro_var,
            values=["TODOS"],
            state="readonly",
            width=22,
            font=("Segoe UI", 9),
        )
        self.combo_meses.pack(side="left", padx=(0, 16))
        self.combo_meses.bind("<<ComboboxSelected>>", lambda e: self.aplicar_filtros())

        ttk.Label(filtros_card, text="Movimiento:", style="Card.TLabel", font=("Segoe UI", 9, "bold")).pack(side="left", padx=(0, 6))
        combo_tipo_mov = ttk.Combobox(
            filtros_card,
            textvariable=self.tipo_mov_filtro_var,
            values=["TODOS", "ENTRADAS (+)", "SALIDAS (-)"],
            state="readonly",
            width=16,
            font=("Segoe UI", 9),
        )
        combo_tipo_mov.pack(side="left", padx=(0, 16))
        combo_tipo_mov.bind("<<ComboboxSelected>>", lambda e: self.aplicar_filtros())

        ttk.Label(filtros_card, text="Buscar:", style="Card.TLabel", font=("Segoe UI", 9, "bold")).pack(side="left", padx=(0, 6))
        entry_busqueda = ttk.Entry(filtros_card, textvariable=self.busqueda_var, width=36, font=("Segoe UI", 9))
        entry_busqueda.pack(side="left", padx=(0, 8))
        entry_busqueda.bind("<KeyRelease>", lambda e: self.aplicar_filtros())

        ttk.Button(
            filtros_card,
            text="Limpiar filtros",
            style="Secondary.TButton",
            command=self.limpiar_filtros,
        ).pack(side="right")

        # 5. Pestañas principales (Movimientos, Resumen Mensual, Clientes, Facturas, Auditoría)
        self.notebook = ttk.Notebook(contenedor)
        self.notebook.pack(fill="both", expand=True)

        # Pestaña 1: Movimientos Bancarios
        self.tab_movimientos = ttk.Frame(self.notebook, style="Card.TFrame")
        self.notebook.add(self.tab_movimientos, text="Movimientos Bancarios (0)")
        self.tree_movs = self._crear_tabla(
            self.tab_movimientos,
            columnas=("mes", "fecha", "descripcion", "referencia", "cuenta", "tipo", "valor"),
            encabezados={
                "mes": ("Mes", 120, "w"),
                "fecha": ("Fecha", 95, "w"),
                "descripcion": ("Descripción / Tercero", 320, "w"),
                "referencia": ("Referencia", 100, "w"),
                "cuenta": ("Cuenta Bancaria", 190, "w"),
                "tipo": ("Movimiento", 110, "center"),
                "valor": ("Importe (COP)", 150, "e"),
            },
        )
        self.tree_movs.tag_configure("CREDITO", background="#ecfdf5", foreground="#065f46")
        self.tree_movs.tag_configure("DEBITO", background="#ffffff", foreground="#18181b")

        # Pestaña 2: Resumen Mensual
        self.tab_meses = ttk.Frame(self.notebook, style="Card.TFrame")
        self.notebook.add(self.tab_meses, text="Flujo por Meses")
        self.tree_meses = self._crear_tabla(
            self.tab_meses,
            columnas=("mes", "cantidad", "entradas", "salidas", "neto"),
            encabezados={
                "mes": ("Mes / Periodo", 180, "w"),
                "cantidad": ("Movimientos", 110, "center"),
                "entradas": ("Entradas (sin -)", 200, "e"),
                "salidas": ("Salidas (con -)", 200, "e"),
                "neto": ("Flujo Neto del Mes", 200, "e"),
            },
        )

        # Pestaña 3: Clientes ContaPyme
        self.tab_clientes = ttk.Frame(self.notebook, style="Card.TFrame")
        self.notebook.add(self.tab_clientes, text="Clientes ContaPyme (0)")
        self.tree_clientes = self._crear_tabla(
            self.tab_clientes,
            columnas=("id", "nit", "razon_social", "detalles"),
            encabezados={
                "id": ("ID", 70, "w"),
                "nit": ("NIT / Documento", 150, "w"),
                "razon_social": ("Razón Social / Cliente", 340, "w"),
                "detalles": ("Información Adicional en BD", 420, "w"),
            },
        )

        self.tab_facturas = ttk.Frame(self.notebook, style="Card.TFrame")
        self.notebook.add(self.tab_facturas, text="Facturas (0)")
        self.tree_facturas = self._crear_tabla(
            self.tab_facturas,
            columnas=("numero", "fecha", "nit", "cliente", "bruto", "retenciones", "neto"),
            encabezados={
                "numero": ("Factura", 110, "w"),
                "fecha": ("Fecha", 100, "w"),
                "nit": ("NIT", 130, "w"),
                "cliente": ("Cliente / Razón Social", 280, "w"),
                "bruto": ("Valor Bruto", 140, "e"),
                "retenciones": ("Retenciones", 130, "e"),
                "neto": ("Valor Neto", 150, "e"),
            },
        )

        self.tab_historial = ttk.Frame(self.notebook, style="Card.TFrame")
        self.notebook.add(self.tab_historial, text="Auditoría de Cargas (0)")
        self.tree_historial = self._crear_tabla(
            self.tab_historial,
            columnas=("fecha", "archivo", "tipo", "leidas", "insertadas", "duplicadas", "estado"),
            encabezados={
                "fecha": ("Fecha de Carga", 150, "w"),
                "archivo": ("Archivo", 240, "w"),
                "tipo": ("Tipo", 140, "w"),
                "leidas": ("Filas Leídas", 110, "e"),
                "insertadas": ("Insertadas en BD", 120, "e"),
                "duplicadas": ("Duplicadas", 110, "e"),
                "estado": ("Estado", 140, "center"),
            },
        )

    def _crear_tarjeta_kpi(self, parent, col, titulo, valor_inicial, color_hex):
        card = ttk.Frame(parent, style="Card.TFrame", padding=12)
        card.grid(row=0, column=col, sticky="nsew", padx=(0 if col == 0 else 6, 0 if col == 3 else 6))
        ttk.Label(card, text=titulo, style="Muted.TLabel", font=("Segoe UI", 8, "bold")).pack(anchor="w")
        lbl_val = tk.Label(
            card,
            text=valor_inicial,
            bg="#ffffff",
            fg=color_hex,
            font=("Segoe UI", 14, "bold"),
            anchor="e",
        )
        lbl_val.pack(fill="x", pady=(6, 0))
        return lbl_val

    def _crear_tabla(self, parent, columnas, encabezados):
        frame = ttk.Frame(parent, style="Card.TFrame")
        frame.pack(fill="both", expand=True)

        scroll_y = ttk.Scrollbar(frame, orient="vertical")
        scroll_x = ttk.Scrollbar(frame, orient="horizontal")

        tree = ttk.Treeview(
            frame,
            columns=columnas,
            show="headings",
            yscrollcommand=scroll_y.set,
            xscrollcommand=scroll_x.set,
        )
        scroll_y.config(command=tree.yview)
        scroll_x.config(command=tree.xview)

        for col, (texto, ancho, alineacion) in encabezados.items():
            tree.heading(col, text=texto, anchor=alineacion)
            tree.column(col, width=ancho, anchor=alineacion)

        scroll_y.pack(side="right", fill="y")
        scroll_x.pack(side="bottom", fill="x")
        tree.pack(side="left", fill="both", expand=True)
        return tree

    def seleccionar_archivo(self):
        ruta = filedialog.askopenfilename(
            title="Seleccionar archivo Excel",
            filetypes=[("Archivos Excel", "*.xls *.xlsx")],
        )
        if ruta:
            self.ruta_archivo_seleccionado.set(ruta)
            self.lbl_archivo.config(text=os.path.basename(ruta), foreground="#18181b")

    def procesar_archivo(self):
        ruta = self.ruta_archivo_seleccionado.get()
        if not ruta or not os.path.exists(ruta):
            messagebox.showwarning("Archivo requerido", "Selecciona un archivo Excel (.xls o .xlsx) primero.")
            return

        try:
            import src.cashpeers.excel.reader as reader_mod
            import src.cashpeers.excel.loader as loader_mod

            nombre = os.path.basename(ruta)
            tipo = self.tipo_carga_var.get()

            fn_leer_banco = getattr(reader_mod, "leer_excel_banco", None)
            fn_cargar_banco = getattr(loader_mod, "cargar_movimientos_en_bd", None)

            fn_leer_conta = (
                getattr(reader_mod, "leer_excel_contapyme", None)
                or getattr(reader_mod, "leer_excel_facturas", None)
                or getattr(reader_mod, "leer_excel_clientes", None)
            )
            fn_cargar_conta = (
                getattr(loader_mod, "cargar_facturas_en_bd", None)
                or getattr(loader_mod, "cargar_clientes_en_bd", None)
                or getattr(loader_mod, "cargar_terceros_en_bd", None)
            )

            if tipo == "BANCO":
                datos = fn_leer_banco(ruta)
                ok, msg = fn_cargar_banco(datos, nombre)
            elif tipo == "CONTAPYME":
                datos = fn_leer_conta(ruta)
                ok, msg = fn_cargar_conta(datos, nombre)
            else:
                try:
                    datos = fn_leer_banco(ruta)
                    ok, msg = fn_cargar_banco(datos, nombre)
                except Exception:
                    datos = fn_leer_conta(ruta)
                    ok, msg = fn_cargar_conta(datos, nombre)

            if ok:
                messagebox.showinfo("Carga completada", msg)
                self.sincronizar_bd()
            else:
                messagebox.showerror("Atención en la carga", msg)
        except Exception as e:
            messagebox.showerror("Error procesando Excel", str(e))

    def sincronizar_bd(self):
        db_url = os.getenv("DATABASE_URL")
        if not db_url:
            self.lbl_estado_bd.config(text="● Error: No se encontró DATABASE_URL en .env", foreground="#dc2626")
            return

        try:
            engine = create_engine(db_url)
            inspector = inspect(engine)
            tablas_bd = inspector.get_table_names()

            with engine.connect() as conn:
                cuentas_map = {}
                if "cuentas_bancarias" in tablas_bd:
                    for r in conn.execute(text("SELECT * FROM cuentas_bancarias")):
                        d = dict(r._mapping)
                        cuentas_map[d.get("id")] = {
                            "numero": str(d.get("numero") or ""),
                            "banco": str(d.get("banco") or "BBVA"),
                        }

                self.movimientos = []
                if "movimientos" in tablas_bd:
                    filas_m = [dict(r._mapping) for r in conn.execute(text("SELECT * FROM movimientos ORDER BY id DESC"))]
                    hay_negativos = any(a_numero(f.get("valor")) < 0 for f in filas_m)

                    for d in filas_m:
                        c_info = cuentas_map.get(
                            d.get("cuenta_bancaria_id"),
                            {"numero": "00130432000200000024", "banco": "BBVA"},
                        )
                        val_raw = a_numero(d.get("valor"))
                        desc_str = str(d.get("descripcion") or "").strip()
                        desc_up = desc_str.upper()
                        tipo_raw = str(d.get("tipo") or "").upper().strip()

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

                        self.movimientos.append({
                            "id": str(d.get("id")),
                            "fecha": fecha_s,
                            "mesClave": mes_clave,
                            "mesNombre": mes_nombre,
                            "descripcion": desc_str,
                            "referencia": str(d.get("referencia") or "-"),
                            "cuenta": f"{c_info['banco']} · {c_info['numero']}",
                            "valor": abs(val_raw),
                            "tipo": tipo,
                        })

                self.clientes = []
                tabla_clientes = next(
                    (t for t in ["clientes", "terceros", "cliente", "tercero", "clientes_contapyme"] if t in tablas_bd),
                    None,
                )
                if tabla_clientes:
                    for r in conn.execute(text(f'SELECT * FROM "{tabla_clientes}" ORDER BY 1 DESC')):
                        d = dict(r._mapping)
                        cid = str(d.get("id") or d.get("nit") or d.get("codigo") or len(self.clientes) + 1)
                        nit = str(
                            d.get("nit") or d.get("identificacion") or d.get("documento") or d.get("codigo") or "-"
                        )
                        nombre = str(
                            d.get("razon_social") or d.get("nombre") or d.get("cliente") or d.get("tercero") or "Sin nombre"
                        )
                        extras = [
                            f"{k}: {v}"
                            for k, v in d.items()
                            if k not in ("id", "nit", "identificacion", "razon_social", "nombre") and v is not None
                        ]
                        self.clientes.append({
                            "id": cid,
                            "nit": nit,
                            "razonSocial": nombre,
                            "detalles": " | ".join(extras) if extras else "-",
                        })

                self.facturas = []
                tabla_facturas = next(
                    (t for t in ["facturas", "factura", "contapyme", "facturas_contapyme"] if t in tablas_bd),
                    None,
                )
                if tabla_facturas:
                    for r in conn.execute(text(f'SELECT * FROM "{tabla_facturas}" ORDER BY 1 DESC')):
                        d = dict(r._mapping)
                        bruto = a_numero(d.get("valor_bruto") or d.get("bruto") or d.get("subtotal") or d.get("valor") or 0)
                        ret = a_numero(d.get("retenciones") or d.get("retencion") or 0)
                        neto = a_numero(d.get("valor_neto") or d.get("neto") or d.get("total") or (bruto - ret))
                        self.facturas.append({
                            "numero": str(d.get("numero_factura") or d.get("numero") or d.get("id")),
                            "fecha": str(d.get("fecha") or d.get("fecha_emision") or ""),
                            "nit": str(d.get("nit") or "-"),
                            "razonSocial": str(d.get("razon_social") or d.get("cliente") or "Cliente"),
                            "bruto": bruto,
                            "ret": ret,
                            "neto": neto,
                        })

                self.historial = []
                if "cargas_archivos" in tablas_bd:
                    for r in conn.execute(text("SELECT * FROM cargas_archivos ORDER BY id DESC")):
                        d = dict(r._mapping)
                        ins = int(d.get("filas_insertadas") or 0)
                        self.historial.append({
                            "fecha": str(d.get("fecha_carga") or ""),
                            "archivo": str(d.get("nombre_archivo") or ""),
                            "tipo": str(d.get("tipo_archivo") or ""),
                            "leidas": int(d.get("filas_leidas") or 0),
                            "insertadas": ins,
                            "duplicadas": int(d.get("filas_rechazadas") or 0),
                            "estado": "Exitoso" if ins > 0 else "Duplicado Ignorado",
                        })

            self.lbl_estado_bd.config(
                text=f"● Conectado a pgAdmin 4 · Tablas activas: {', '.join(tablas_bd)}",
                foreground="#047857",
            )
            self._actualizar_combo_meses()
            self.aplicar_filtros()

        except Exception as e:
            self.lbl_estado_bd.config(text=f"● Error PostgreSQL: {e}", foreground="#dc2626")

    def _actualizar_combo_meses(self):
        meses_unicos = sorted(
            {(m["mesClave"], m["mesNombre"]) for m in self.movimientos},
            key=lambda x: x[0],
            reverse=True,
        )
        valores = ["TODOS"] + [f"{clave} · {nombre}" for clave, nombre in meses_unicos]
        self.combo_meses["values"] = valores
        if self.mes_filtro_var.get() not in valores:
            self.mes_filtro_var.set("TODOS")

    def limpiar_filtros(self):
        self.mes_filtro_var.set("TODOS")
        self.tipo_mov_filtro_var.set("TODOS")
        self.busqueda_var.set("")
        self.aplicar_filtros()

    def aplicar_filtros(self):
        mes_sel = self.mes_filtro_var.get()
        mes_clave_sel = mes_sel.split(" · ")[0] if " · " in mes_sel else "TODOS"
        tipo_sel = self.tipo_mov_filtro_var.get()
        termino = self.busqueda_var.get().lower().strip()

        movs_filtrados = []
        entradas_total = 0.0
        salidas_total = 0.0
        cant_entradas = 0
        cant_salidas = 0

        for m in self.movimientos:
            if mes_clave_sel != "TODOS" and m["mesClave"] != mes_clave_sel:
                continue
            if tipo_sel == "ENTRADAS (+)" and m["tipo"] != "CRÉDITO":
                continue
            if tipo_sel == "SALIDAS (-)" and m["tipo"] != "DÉBITO":
                continue
            if termino and not (
                termino in m["descripcion"].lower()
                or termino in m["referencia"].lower()
                or termino in m["fecha"].lower()
                or termino in m["cuenta"].lower()
            ):
                continue

            movs_filtrados.append(m)
            if m["tipo"] == "CRÉDITO":
                entradas_total += m["valor"]
                cant_entradas += 1
            else:
                salidas_total += m["valor"]
                cant_salidas += 1

        self.lbl_kpi_entradas.config(text=f"+{formato_cop(entradas_total)} ({cant_entradas})")
        self.lbl_kpi_salidas.config(text=f"-{formato_cop(salidas_total)} ({cant_salidas})")
        self.lbl_kpi_neto.config(text=formato_cop(entradas_total - salidas_total))
        self.lbl_kpi_clientes.config(text=f"{len(self.clientes)} clientes")

        self.tree_movs.delete(*self.tree_movs.get_children())
        for m in movs_filtrados:
            es_credito = m["tipo"] == "CRÉDITO"
            signo = "+" if es_credito else "-"
            etiqueta = "ENTRADA (+)" if es_credito else "SALIDA (-)"
            tag = "CREDITO" if es_credito else "DEBITO"
            self.tree_movs.insert(
                "",
                "end",
                values=(
                    m["mesNombre"],
                    m["fecha"],
                    m["descripcion"],
                    m["referencia"],
                    m["cuenta"],
                    etiqueta,
                    f"{signo}{formato_cop(m['valor'])}",
                ),
                tags=(tag,),
            )
        self.notebook.tab(self.tab_movimientos, text=f"Movimientos Bancarios ({len(movs_filtrados)})")

        self.tree_meses.delete(*self.tree_meses.get_children())
        resumen_mes = {}
        for m in self.movimientos:
            c = m["mesClave"]
            if c not in resumen_mes:
                resumen_mes[c] = {"nombre": m["mesNombre"], "cant": 0, "ent": 0.0, "sal": 0.0}
            resumen_mes[c]["cant"] += 1
            if m["tipo"] == "CRÉDITO":
                resumen_mes[c]["ent"] += m["valor"]
            else:
                resumen_mes[c]["sal"] += m["valor"]

        for clave in sorted(resumen_mes.keys(), reverse=True):
            rm = resumen_mes[clave]
            neto_m = rm["ent"] - rm["sal"]
            self.tree_meses.insert(
                "",
                "end",
                values=(
                    rm["nombre"],
                    rm["cant"],
                    f"+{formato_cop(rm['ent'])}",
                    f"-{formato_cop(rm['sal'])}",
                    formato_cop(neto_m),
                ),
            )

        self.tree_clientes.delete(*self.tree_clientes.get_children())
        clis_filtrados = [
            c for c in self.clientes
            if not termino
            or termino in c["razonSocial"].lower()
            or termino in c["nit"].lower()
            or termino in c["detalles"].lower()
        ]
        for c in clis_filtrados:
            self.tree_clientes.insert("", "end", values=(c["id"], c["nit"], c["razonSocial"], c["detalles"]))
        self.notebook.tab(self.tab_clientes, text=f"Clientes ContaPyme ({len(clis_filtrados)})")

        self.tree_facturas.delete(*self.tree_facturas.get_children())
        facs_filtradas = [
            f for f in self.facturas
            if not termino
            or termino in f["numero"].lower()
            or termino in f["nit"].lower()
            or termino in f["razonSocial"].lower()
        ]
        for f in facs_filtradas:
            self.tree_facturas.insert(
                "",
                "end",
                values=(
                    f["numero"],
                    f["fecha"],
                    f["nit"],
                    f["razonSocial"],
                    formato_cop(f["bruto"]),
                    formato_cop(f["ret"]),
                    formato_cop(f["neto"]),
                ),
            )
        self.notebook.tab(self.tab_facturas, text=f"Facturas ({len(facs_filtradas)})")

        self.tree_historial.delete(*self.tree_historial.get_children())
        for h in self.historial:
            self.tree_historial.insert(
                "",
                "end",
                values=(h["fecha"], h["archivo"], h["tipo"], h["leidas"], h["insertadas"], h["duplicadas"], h["estado"]),
            )
        self.notebook.tab(self.tab_historial, text=f"Auditoría de Cargas ({len(self.historial)})")


if __name__ == "__main__":
    app = CashPeersDesktopApp()
    app.mainloop()