"use client";

import React, { useState, useEffect, useMemo } from "react";
import { obtenerDatosPostgres, procesarArchivoEnPostgres } from "./actions";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import {
  Upload,
  FileSpreadsheet,
  Search,
  ArrowUpRight,
  ArrowDownRight,
  Users,
  Calendar,
  RefreshCw,
  Scale,
} from "lucide-react";

interface MovimientoBancario {
  id: string;
  fecha: string;
  mesClave: string;
  mesNombre: string;
  descripcion: string;
  referencia: string;
  cuenta: string;
  banco: string;
  valor: number;
  tipo: "CRÉDITO" | "DÉBITO";
  hashDedupe: string;
}

interface ClienteContaPyme {
  id: string;
  nit: string;
  razonSocial: string;
  telefono: string;
  email: string;
  direccion: string;
  cantidadFacturas: number;
  totalFacturado: number;
  extra: Record<string, string>;
}

interface FacturaContaPyme {
  id: string;
  numero: string;
  fecha: string;
  nit: string;
  razonSocial: string;
  valorBruto: number;
  retenciones: number;
  valorNeto: number;
  estado: string;
}

interface RegistroCarga {
  id: string;
  fechaCarga: string;
  archivo: string;
  tipoDetectado: string;
  filasLeidas: number;
  nuevosRegistros: number;
  duplicadosIgnorados: number;
  estado: string;
}

const formatoCOP = new Intl.NumberFormat("es-CO", {
  style: "currency",
  currency: "COP",
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

export default function CashPeersDatabaseApp() {
  const [archivoSeleccionado, setArchivoSeleccionado] = useState<File | null>(null);
  const [tipoArchivo, setTipoArchivo] = useState<"AUTO" | "BANCO" | "CONTAPYME">("AUTO");
  const [procesando, setProcesando] = useState(false);
  const [cargandoBD, setCargandoBD] = useState(true);
  const [mensajeEstado, setMensajeEstado] = useState<{ tipo: "ok" | "error"; texto: string } | null>(null);

  const [tablasBD, setTablasBD] = useState<string[]>([]);
  const [nombreTablaClientes, setNombreTablaClientes] = useState("clientes");
  const [movimientos, setMovimientos] = useState<MovimientoBancario[]>([]);
  const [clientes, setClientes] = useState<ClienteContaPyme[]>([]);
  const [facturas, setFacturas] = useState<FacturaContaPyme[]>([]);
  const [historialCargas, setHistorialCargas] = useState<RegistroCarga[]>([]);

  // Controles de vista y filtros
  const [vistaActiva, setVistaActiva] = useState<"MOVIMIENTOS" | "CLIENTES" | "FACTURAS" | "HISTORIAL">("MOVIMIENTOS");
  const [mesSeleccionado, setMesSeleccionado] = useState<string>("TODOS");
  const [busqueda, setBusqueda] = useState("");
  const [filtroTipo, setFiltroTipo] = useState<"TODOS" | "CRÉDITO" | "DÉBITO">("TODOS");

  const cargarDatosDesdePostgres = async () => {
    setCargandoBD(true);
    try {
      const data = await obtenerDatosPostgres();
      if (!data.ok) throw new Error(data.error);

      setTablasBD(data.tablasDetectadas || []);
      setNombreTablaClientes(data.tablaClientesNombre || "clientes");
      setMovimientos(data.movimientos || []);
      setClientes(data.clientes || []);
      setFacturas(data.facturas || []);
      setHistorialCargas(data.historialCargas || []);
      setMensajeEstado(null);
    } catch (err: any) {
      setMensajeEstado({
        tipo: "error",
        texto: `Detalle de conexión: ${err.message}`,
      });
    } finally {
      setCargandoBD(false);
    }
  };

  useEffect(() => {
    cargarDatosDesdePostgres();
  }, []);

  const subirYProcesarArchivo = async () => {
    if (!archivoSeleccionado) return;
    setProcesando(true);
    setMensajeEstado(null);

    try {
      const formData = new FormData();
      formData.append("file", archivoSeleccionado);
      formData.append("tipo", tipoArchivo);

      const data = await procesarArchivoEnPostgres(formData);
      if (!data.ok) {
        throw new Error(data.error || "Error procesando el archivo.");
      }

      setMensajeEstado({ tipo: "ok", texto: data.mensaje || "Archivo procesado con éxito." });
      await cargarDatosDesdePostgres();
    } catch (err: any) {
      setMensajeEstado({ tipo: "error", texto: err.message });
    } finally {
      setProcesando(false);
    }
  };

  // Resumen agrupado por cada Mes (Entradas vs Salidas mensuales)
  const resumenPorMeses = useMemo(() => {
    const mapa = new Map<
      string,
      { clave: string; nombre: string; entradas: number; salidas: number; cantidad: number }
    >();

    for (const m of movimientos) {
      const actual = mapa.get(m.mesClave) || {
        clave: m.mesClave,
        nombre: m.mesNombre,
        entradas: 0,
        salidas: 0,
        cantidad: 0,
      };
      if (m.tipo === "CRÉDITO") {
        actual.entradas += m.valor;
      } else {
        actual.salidas += m.valor;
      }
      actual.cantidad += 1;
      mapa.set(m.mesClave, actual);
    }

    return Array.from(mapa.values()).sort((a, b) => b.clave.localeCompare(a.clave));
  }, [movimientos]);

  const movimientosFiltrados = useMemo(() => {
    return movimientos.filter((m) => {
      const cumpleMes = mesSeleccionado === "TODOS" || m.mesClave === mesSeleccionado;
      const cumpleTipo = filtroTipo === "TODOS" || m.tipo === filtroTipo;
      const t = busqueda.toLowerCase().trim();
      const cumpleBusqueda =
        !t ||
        m.descripcion.toLowerCase().includes(t) ||
        m.referencia.toLowerCase().includes(t) ||
        m.fecha.toLowerCase().includes(t) ||
        m.cuenta.toLowerCase().includes(t);
      return cumpleMes && cumpleTipo && cumpleBusqueda;
    });
  }, [movimientos, mesSeleccionado, filtroTipo, busqueda]);

  const clientesFiltrados = useMemo(() => {
    const t = busqueda.toLowerCase().trim();
    if (!t) return clientes;
    return clientes.filter(
      (c) =>
        c.razonSocial.toLowerCase().includes(t) ||
        c.nit.toLowerCase().includes(t) ||
        Object.values(c.extra || {}).some((val) => val.toLowerCase().includes(t))
    );
  }, [clientes, busqueda]);

  const facturasFiltradas = useMemo(() => {
    const t = busqueda.toLowerCase().trim();
    if (!t) return facturas;
    return facturas.filter(
      (f) =>
        f.numero.toLowerCase().includes(t) ||
        f.nit.toLowerCase().includes(t) ||
        f.razonSocial.toLowerCase().includes(t) ||
        f.fecha.toLowerCase().includes(t)
    );
  }, [facturas, busqueda]);

  const kpis = useMemo(() => {
    let entradas = 0;
    let salidas = 0;
    let cantEntradas = 0;
    let cantSalidas = 0;

    for (const m of movimientosFiltrados) {
      if (m.tipo === "CRÉDITO") {
        entradas += m.valor;
        cantEntradas++;
      } else {
        salidas += m.valor;
        cantSalidas++;
      }
    }
    return {
      entradas,
      salidas,
      neto: entradas - salidas,
      cantEntradas,
      cantSalidas,
    };
  }, [movimientosFiltrados]);

  // Detectar columnas extra que tenga tu tabla de clientes en pgAdmin 4
  const columnasExtraClientes = useMemo(() => {
    const cols = new Set<string>();
    for (const c of clientes.slice(0, 20)) {
      Object.keys(c.extra || {}).forEach((k) => cols.add(k));
    }
    return Array.from(cols);
  }, [clientes]);

  return (
    <div className="min-h-screen bg-zinc-50 p-6 md:p-8 text-zinc-900">
      <div className="max-w-7xl mx-auto space-y-6">
        {/* Encabezado */}
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4 border-b border-zinc-200 pb-4">
          <div>
            <h1 className="text-2xl font-bold tracking-tight text-zinc-900">
              CashPeers · Conciliación Mensual y Clientes ContaPyme
            </h1>
            <p className="text-xs text-emerald-700 font-medium mt-1">
              ● Conectado a pgAdmin 4 · Tablas activas: {tablasBD.join(", ") || "cargando..."}
            </p>
          </div>
          <Button variant="outline" size="sm" onClick={cargarDatosDesdePostgres} disabled={cargandoBD}>
            <RefreshCw className={`w-4 h-4 mr-2 ${cargandoBD ? "animate-spin" : ""}`} />
            Sincronizar con pgAdmin 4
          </Button>
        </div>

        {/* Zona de Ingesta */}
        <Card className="shadow-xs border-zinc-200">
          <CardHeader className="pb-3">
            <CardTitle className="text-base font-semibold flex items-center gap-2">
              <Upload className="w-4 h-4 text-zinc-700" />
              Ingesta de Archivos Excel (.xls, .xlsx)
            </CardTitle>
            <CardDescription className="text-xs">
              Sube extractos bancarios (BBVA) o archivos de ContaPyme hacia tu base de datos PostgreSQL.
            </CardDescription>
          </CardHeader>
          <CardContent>
            <div className="flex flex-col md:flex-row items-stretch md:items-center gap-3">
              <select
                value={tipoArchivo}
                onChange={(e) => setTipoArchivo(e.target.value as any)}
                className="h-9 rounded-md border border-zinc-200 bg-white px-3 text-sm text-zinc-800"
              >
                <option value="AUTO">Detectar formato automáticamente</option>
                <option value="BANCO">Extracto Bancario (BBVA)</option>
                <option value="CONTAPYME">ContaPyme (Clientes / Facturación)</option>
              </select>

              <div className="flex-1">
                <Input
                  type="file"
                  accept=".xlsx, .xls"
                  className="cursor-pointer bg-white"
                  onChange={(e) => setArchivoSeleccionado(e.target.files?.[0] || null)}
                />
              </div>

              <Button
                onClick={subirYProcesarArchivo}
                disabled={!archivoSeleccionado || procesando}
                className="md:w-48 font-medium"
              >
                {procesando ? "Guardando en BD..." : "Cargar en PostgreSQL"}
              </Button>
            </div>

            {mensajeEstado && (
              <div
                className={`text-xs font-medium mt-3 rounded-md px-3 py-2 border ${
                  mensajeEstado.tipo === "ok"
                    ? "bg-emerald-50 text-emerald-800 border-emerald-200"
                    : "bg-red-50 text-red-700 border-red-200"
                }`}
              >
                {mensajeEstado.texto}
              </div>
            )}
          </CardContent>
        </Card>

        {/* Desglose Mensual Interactivo (Separación por Meses) */}
        {resumenPorMeses.length > 0 && (
          <div className="space-y-2.5">
            <div className="flex items-center justify-between">
              <h2 className="text-sm font-semibold text-zinc-700 flex items-center gap-2">
                <Calendar className="w-4 h-4 text-zinc-600" />
                Flujo de Dinero por Mes (Haz clic en un mes para filtrar entradas y salidas)
              </h2>
              {mesSeleccionado !== "TODOS" && (
                <button
                  onClick={() => setMesSeleccionado("TODOS")}
                  className="text-xs font-medium text-blue-600 hover:underline"
                >
                  Ver todos los meses ({movimientos.length} movs)
                </button>
              )}
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-3">
              {resumenPorMeses.map((mes) => {
                const activo = mesSeleccionado === mes.clave;
                const netoMes = mes.entradas - mes.salidas;
                return (
                  <button
                    key={mes.clave}
                    onClick={() => setMesSeleccionado(activo ? "TODOS" : mes.clave)}
                    className={`text-left rounded-lg border p-3.5 transition-all ${
                      activo
                        ? "bg-zinc-900 text-white border-zinc-900 shadow-sm"
                        : "bg-white hover:bg-zinc-50 border-zinc-200"
                    }`}
                  >
                    <div className="flex items-center justify-between">
                      <span className="font-semibold text-sm">{mes.nombre}</span>
                      <span
                        className={`text-xs px-2 py-0.5 rounded-full ${
                          activo ? "bg-zinc-700 text-zinc-100" : "bg-zinc-100 text-zinc-600"
                        }`}
                      >
                        {mes.cantidad} movs
                      </span>
                    </div>
                    <div className="mt-2.5 space-y-1 text-xs tabular-nums">
                      <div className="flex justify-between">
                        <span className={activo ? "text-zinc-300" : "text-zinc-500"}>Entradas (sin -):</span>
                        <span className={activo ? "text-emerald-300 font-semibold" : "text-emerald-700 font-semibold"}>
                          +{formatoCOP.format(mes.entradas)}
                        </span>
                      </div>
                      <div className="flex justify-between">
                        <span className={activo ? "text-zinc-300" : "text-zinc-500"}>Salidas (con -):</span>
                        <span className={activo ? "text-red-300 font-semibold" : "text-red-600 font-semibold"}>
                          -{formatoCOP.format(mes.salidas)}
                        </span>
                      </div>
                      <div className="flex justify-between pt-1 border-t border-zinc-200/30 font-medium">
                        <span>Neto mes:</span>
                        <span>{formatoCOP.format(netoMes)}</span>
                      </div>
                    </div>
                  </button>
                );
              })}
            </div>
          </div>
        )}

        {/* KPIs Generales */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          <Card className="shadow-xs border-zinc-200">
            <CardContent className="pt-5">
              <div className="flex items-center justify-between text-xs font-medium text-zinc-500">
                <span>ENTRADAS / ABONOS ({kpis.cantEntradas})</span>
                <ArrowUpRight className="w-4 h-4 text-emerald-600" />
              </div>
              <div className="text-lg font-bold text-emerald-700 tabular-nums mt-2 text-right">
                +{formatoCOP.format(kpis.entradas)}
              </div>
            </CardContent>
          </Card>

          <Card className="shadow-xs border-zinc-200">
            <CardContent className="pt-5">
              <div className="flex items-center justify-between text-xs font-medium text-zinc-500">
                <span>SALIDAS / RETIROS ({kpis.cantSalidas})</span>
                <ArrowDownRight className="w-4 h-4 text-red-600" />
              </div>
              <div className="text-lg font-bold text-red-600 tabular-nums mt-2 text-right">
                -{formatoCOP.format(kpis.salidas)}
              </div>
            </CardContent>
          </Card>

          <Card className="shadow-xs border-zinc-200">
            <CardContent className="pt-5">
              <div className="flex items-center justify-between text-xs font-medium text-zinc-500">
                <span>FLUJO NETO DEL PERIODO</span>
                <Scale className="w-4 h-4 text-zinc-700" />
              </div>
              <div className="text-lg font-bold text-zinc-900 tabular-nums mt-2 text-right">
                {formatoCOP.format(kpis.neto)}
              </div>
            </CardContent>
          </Card>

          <Card className="shadow-xs border-zinc-200">
            <CardContent className="pt-5">
              <div className="flex items-center justify-between text-xs font-medium text-zinc-500">
                <span>CLIENTES CONTAPYME EN BD</span>
                <Users className="w-4 h-4 text-blue-600" />
              </div>
              <div className="text-lg font-bold text-blue-700 tabular-nums mt-2 text-right">
                {clientes.length} clientes
              </div>
            </CardContent>
          </Card>
        </div>

        {/* Tabla Principal con Pestañas */}
        <Card className="shadow-xs border-zinc-200">
          <CardHeader className="pb-3 border-b border-zinc-100">
            <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4">
              <div className="flex flex-wrap items-center gap-2">
                <Button
                  variant={vistaActiva === "MOVIMIENTOS" ? "default" : "outline"}
                  size="sm"
                  onClick={() => setVistaActiva("MOVIMIENTOS")}
                >
                  Movimientos Bancarios ({movimientosFiltrados.length})
                </Button>
                <Button
                  variant={vistaActiva === "CLIENTES" ? "default" : "outline"}
                  size="sm"
                  onClick={() => setVistaActiva("CLIENTES")}
                >
                  <Users className="w-4 h-4 mr-1.5" />
                  Clientes ContaPyme ({clientes.length})
                </Button>
                {facturas.length > 0 && (
                  <Button
                    variant={vistaActiva === "FACTURAS" ? "default" : "outline"}
                    size="sm"
                    onClick={() => setVistaActiva("FACTURAS")}
                  >
                    Facturas ({facturas.length})
                  </Button>
                )}
                <Button
                  variant={vistaActiva === "HISTORIAL" ? "default" : "outline"}
                  size="sm"
                  onClick={() => setVistaActiva("HISTORIAL")}
                >
                  <FileSpreadsheet className="w-4 h-4 mr-1.5" />
                  Auditoría ({historialCargas.length})
                </Button>
              </div>

              {vistaActiva !== "HISTORIAL" && (
                <div className="flex flex-wrap items-center gap-2">
                  <div className="relative w-full sm:w-64">
                    <Search className="w-4 h-4 text-zinc-400 absolute left-2.5 top-2.5" />
                    <Input
                      placeholder="Buscar tercero, NIT, concepto..."
                      value={busqueda}
                      onChange={(e) => setBusqueda(e.target.value)}
                      className="pl-8 h-9 text-sm bg-white"
                    />
                  </div>
                  {vistaActiva === "MOVIMIENTOS" && (
                    <div className="flex rounded-md border border-zinc-200 bg-zinc-100 p-0.5 text-xs">
                      {(
                        [
                          { id: "TODOS", label: "TODOS" },
                          { id: "CRÉDITO", label: "ENTRADAS (+)" },
                          { id: "DÉBITO", label: "SALIDAS (-)" },
                        ] as const
                      ).map((item) => (
                        <button
                          key={item.id}
                          onClick={() => setFiltroTipo(item.id)}
                          className={`px-2.5 py-1 rounded font-medium transition-colors ${
                            filtroTipo === item.id
                              ? "bg-white text-zinc-900 shadow-2xs"
                              : "text-zinc-600 hover:text-zinc-900"
                          }`}
                        >
                          {item.label}
                        </button>
                      ))}
                    </div>
                  )}
                </div>
              )}
            </div>
          </CardHeader>

          <CardContent className="pt-0">
            {cargandoBD ? (
              <div className="py-12 text-center text-sm text-zinc-500">
                Consultando tablas en PostgreSQL (pgAdmin 4)...
              </div>
            ) : vistaActiva === "MOVIMIENTOS" ? (
              <div className="max-h-[520px] overflow-auto">
                <Table>
                  <TableHeader className="bg-zinc-50 sticky top-0">
                    <TableRow>
                      <TableHead className="w-32">Mes</TableHead>
                      <TableHead className="w-28">Fecha</TableHead>
                      <TableHead>Descripción / Tercero</TableHead>
                      <TableHead className="w-28">Referencia</TableHead>
                      <TableHead className="w-32">Movimiento</TableHead>
                      <TableHead className="text-right w-44">Importe (COP)</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {movimientosFiltrados.map((mov) => (
                      <TableRow
                        key={mov.id}
                        className={`text-sm ${mov.tipo === "CRÉDITO" ? "bg-emerald-50/40" : ""}`}
                      >
                        <TableCell className="text-xs font-medium text-zinc-500">{mov.mesNombre}</TableCell>
                        <TableCell className="tabular-nums text-zinc-600">{mov.fecha}</TableCell>
                        <TableCell className="font-medium text-zinc-900">{mov.descripcion}</TableCell>
                        <TableCell className="tabular-nums text-zinc-500 font-mono text-xs">
                          {mov.referencia}
                        </TableCell>
                        <TableCell>
                          <span
                            className={`inline-flex items-center rounded px-2 py-0.5 text-xs font-medium ${
                              mov.tipo === "CRÉDITO"
                                ? "bg-emerald-100 text-emerald-800 ring-1 ring-inset ring-emerald-600/30"
                                : "bg-red-50 text-red-700 ring-1 ring-inset ring-red-600/20"
                            }`}
                          >
                            {mov.tipo === "CRÉDITO" ? "ENTRADA (+)" : "SALIDA (-)"}
                          </span>
                        </TableCell>
                        <TableCell
                          className={`text-right tabular-nums font-semibold ${
                            mov.tipo === "CRÉDITO" ? "text-emerald-700" : "text-zinc-900"
                          }`}
                        >
                          {mov.tipo === "DÉBITO" ? "-" : "+"}
                          {formatoCOP.format(mov.valor)}
                        </TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              </div>
            ) : vistaActiva === "CLIENTES" ? (
              clientesFiltrados.length === 0 ? (
                <div className="py-12 text-center text-sm text-zinc-500">
                  No se encontraron registros en la tabla <b>{nombreTablaClientes}</b> de pgAdmin 4.
                </div>
              ) : (
                <div className="max-h-[520px] overflow-auto">
                  <Table>
                    <TableHeader className="bg-zinc-50 sticky top-0">
                      <TableRow>
                        <TableHead className="w-20">ID</TableHead>
                        <TableHead className="w-36">NIT / Documento</TableHead>
                        <TableHead>Razón Social / Cliente (ContaPyme)</TableHead>
                        {columnasExtraClientes.map((col) => (
                          <TableHead key={col} className="capitalize">
                            {col.replace(/_/g, " ")}
                          </TableHead>
                        ))}
                        {facturas.length > 0 && (
                          <>
                            <TableHead className="text-right">Facturas</TableHead>
                            <TableHead className="text-right">Total Facturado</TableHead>
                          </>
                        )}
                      </TableRow>
                    </TableHeader>
                    <TableBody>
                      {clientesFiltrados.map((cli) => (
                        <TableRow key={cli.id} className="text-sm">
                          <TableCell className="font-mono text-xs text-zinc-500">{cli.id}</TableCell>
                          <TableCell className="font-mono font-medium text-zinc-800">{cli.nit}</TableCell>
                          <TableCell className="font-semibold text-zinc-900">{cli.razonSocial}</TableCell>
                          {columnasExtraClientes.map((col) => (
                            <TableCell key={col} className="text-zinc-600 text-xs">
                              {cli.extra?.[col] || "-"}
                            </TableCell>
                          ))}
                          {facturas.length > 0 && (
                            <>
                              <TableHead className="text-right tabular-nums">{cli.cantidadFacturas}</TableHead>
                              <TableCell className="text-right tabular-nums font-semibold text-blue-700">
                                {formatoCOP.format(cli.totalFacturado)}
                              </TableCell>
                            </>
                          )}
                        </TableRow>
                      ))}
                    </TableBody>
                  </Table>
                </div>
              )
            ) : vistaActiva === "FACTURAS" ? (
              <div className="max-h-[520px] overflow-auto">
                <Table>
                  <TableHeader className="bg-zinc-50 sticky top-0">
                    <TableRow>
                      <TableHead className="w-28">Factura</TableHead>
                      <TableHead className="w-28">Fecha</TableHead>
                      <TableHead className="w-32">NIT</TableHead>
                      <TableHead>Cliente</TableHead>
                      <TableHead className="text-right w-40">Valor Bruto</TableHead>
                      <TableHead className="text-right w-36">Retenciones</TableHead>
                      <TableHead className="text-right w-40">Valor Neto</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {facturasFiltradas.map((fac) => (
                      <TableRow key={fac.id} className="text-sm">
                        <TableCell className="font-mono font-medium">{fac.numero}</TableCell>
                        <TableCell className="tabular-nums text-zinc-600">{fac.fecha}</TableCell>
                        <TableCell className="tabular-nums text-zinc-600">{fac.nit}</TableCell>
                        <TableCell className="font-medium">{fac.razonSocial}</TableCell>
                        <TableCell className="text-right tabular-nums">{formatoCOP.format(fac.valorBruto)}</TableCell>
                        <TableCell className="text-right tabular-nums text-red-600">
                          {formatoCOP.format(fac.retenciones)}
                        </TableCell>
                        <TableCell className="text-right tabular-nums font-semibold text-blue-700">
                          {formatoCOP.format(fac.valorNeto)}
                        </TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              </div>
            ) : (
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Fecha de Carga</TableHead>
                    <TableHead>Archivo</TableHead>
                    <TableHead>Tipo</TableHead>
                    <TableHead className="text-right">Filas Leídas</TableHead>
                    <TableHead className="text-right">Insertadas en BD</TableHead>
                    <TableHead className="text-right">Rechazadas / Duplicadas</TableHead>
                    <TableHead>Estado</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {historialCargas.map((carga) => (
                    <TableRow key={carga.id}>
                      <TableCell className="text-zinc-600 tabular-nums">{carga.fechaCarga}</TableCell>
                      <TableCell className="font-medium text-zinc-900">{carga.archivo}</TableCell>
                      <TableCell className="text-zinc-600">{carga.tipoDetectado}</TableCell>
                      <TableCell className="text-right tabular-nums">{carga.filasLeidas}</TableCell>
                      <TableCell className="text-right tabular-nums text-emerald-600 font-medium">
                        {carga.nuevosRegistros}
                      </TableCell>
                      <TableCell className="text-right tabular-nums text-zinc-500">
                        {carga.duplicadosIgnorados}
                      </TableCell>
                      <TableCell>
                        <span
                          className={`inline-flex items-center rounded-md px-2 py-1 text-xs font-medium ring-1 ring-inset ${
                            carga.nuevosRegistros > 0
                              ? "bg-emerald-50 text-emerald-700 ring-emerald-600/20"
                              : "bg-zinc-100 text-zinc-600 ring-zinc-500/20"
                          }`}
                        >
                          {carga.estado}
                        </span>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            )}
          </CardContent>
        </Card>
      </div>
    </div>
  );
}   