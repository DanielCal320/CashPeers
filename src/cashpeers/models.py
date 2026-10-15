from sqlalchemy import Column, Integer, String, ForeignKey, UniqueConstraint

from .database import Base


class Empresa(Base):
    __tablename__ = "empresas"

    id = Column(Integer, primary_key=True)
    nombre = Column(String(200), nullable=False)
    nit = Column(String(50), nullable=False)


class Tercero(Base):
    __tablename__ = "terceros"

    id = Column(Integer, primary_key=True)
    empresa_id = Column(Integer, ForeignKey("empresas.id"), nullable=False)
    nit = Column(String(50), nullable=False)
    nombre_legal = Column(String(200), nullable=False)

    __table_args__ = (
        UniqueConstraint("empresa_id", "nit", name="uq_tercero_empresa_nit"),
    )

class Factura(Base):
    __tablename__ = "facturas"

    id = Column(Integer, primary_key=True)
    empresa_id = Column(Integer, ForeignKey("empresas.id"), nullable=False)
    tercero_id = Column(Integer, ForeignKey("terceros.id"), nullable=False)
    numero_factura = Column(String(100), nullable=False)
    fecha = Column(String(20), nullable=False)
    valor_bruto = Column(String(50), nullable=False)
    retenciones = Column(String(50), nullable=True)
    valor_neto = Column(String(50), nullable=False)
    estado = Column(String(50), nullable=False)

    __table_args__ = (
        UniqueConstraint(
            "empresa_id",
            "numero_factura",
            name="uq_factura_empresa_numero",
        ),
    )

class Movimiento(Base):
    __tablename__ = "movimientos"

    id = Column(Integer, primary_key=True)
    empresa_id = Column(Integer, ForeignKey("empresas.id"), nullable=False)
    cuenta_bancaria_id = Column(
    Integer,
    ForeignKey("cuentas_bancarias.id"),
    nullable=False,)
    fecha = Column(String(20), nullable=False)
    descripcion = Column(String(500), nullable=False)
    valor = Column(String(50), nullable=False)
    tipo = Column(String(20), nullable=False)
    referencia = Column(String(200), nullable=True)
    hash_dedupe = Column(String(200), nullable=False)

    __table_args__ = (
        UniqueConstraint(
            "empresa_id",
            "hash_dedupe",
            name="uq_movimiento_empresa_hash",
        ),
    )

class MovimientoFactura(Base):
    __tablename__ = "movimientos_facturas"

    id = Column(Integer, primary_key=True)
    movimiento_id = Column(
        Integer,
        ForeignKey("movimientos.id"),
        nullable=False,
    )
    factura_id = Column(
        Integer,
        ForeignKey("facturas.id"),
        nullable=False,
    )
    valor_aplicado = Column(String(50), nullable=False)

    __table_args__ = (
        UniqueConstraint(
            "movimiento_id",
            "factura_id",
            name="uq_movimiento_factura",
        ),
    )

class CargaArchivo(Base):
    __tablename__ = "cargas_archivos"

    id = Column(Integer, primary_key=True)
    empresa_id = Column(Integer, ForeignKey("empresas.id"), nullable=False)
    nombre_archivo = Column(String(255), nullable=False)
    tipo_archivo = Column(String(50), nullable=False)
    fecha_carga = Column(String(30), nullable=False)
    filas_leidas = Column(Integer, nullable=False)
    filas_insertadas = Column(Integer, nullable=False)
    filas_rechazadas = Column(Integer, nullable=False)

class Periodo(Base):
    __tablename__ = "periodos"

    id = Column(Integer, primary_key=True)
    empresa_id = Column(Integer, ForeignKey("empresas.id"), nullable=False)
    cuenta_bancaria_id = Column(
    Integer,
    ForeignKey("cuentas_bancarias.id"),
    nullable=False,)
    anio = Column(Integer, nullable=False)
    mes = Column(Integer, nullable=False)
    saldo_inicial = Column(String(50), nullable=False)
    saldo_final = Column(String(50), nullable=False)
    estado = Column(String(20), nullable=False)

    __table_args__ = (
        UniqueConstraint(
            "empresa_id",
            "cuenta_bancaria_id",
            "anio",
            "mes",
            name="uq_periodo_empresa_cuenta_mes",
        ),
    )

class Usuario(Base):
    __tablename__ = "usuarios"

    id = Column(Integer, primary_key=True)
    empresa_id = Column(Integer, ForeignKey("empresas.id"), nullable=False)
    username = Column(String(100), nullable=False)
    password_hash = Column(String(255), nullable=False)
    rol = Column(String(20), nullable=False)

    __table_args__ = (
        UniqueConstraint(
            "empresa_id",
            "username",
            name="uq_usuario_empresa_username",
        ),
    )

class ReglaIdentificacion(Base):
    __tablename__ = "reglas_identificacion"

    id = Column(Integer, primary_key=True)
    empresa_id = Column(Integer, ForeignKey("empresas.id"), nullable=False)
    patron = Column(String(500), nullable=False)
    tercero_id = Column(Integer, ForeignKey("terceros.id"), nullable=False)
    usuario_id = Column(Integer, ForeignKey("usuarios.id"), nullable=False)
    activa = Column(Integer, nullable=False, default=1)

class ErrorCarga(Base):
    __tablename__ = "errores_carga"

    id = Column(Integer, primary_key=True)
    carga_archivo_id = Column(
        Integer,
        ForeignKey("cargas_archivos.id"),
        nullable=False,
    )
    numero_fila = Column(Integer, nullable=False)
    mensaje = Column(String(1000), nullable=False)

class CuentaBancaria(Base):
    __tablename__ = "cuentas_bancarias"

    id = Column(Integer, primary_key=True)
    empresa_id = Column(Integer, ForeignKey("empresas.id"), nullable=False)
    nombre = Column(String(150), nullable=False)
    numero = Column(String(100), nullable=True)
    banco = Column(String(150), nullable=False)
    activa = Column(Integer, nullable=False, default=1)

    __table_args__ = (
        UniqueConstraint(
            "empresa_id",
            "banco",
            "numero",
            name="uq_cuenta_empresa_banco_numero",
        ),
    )