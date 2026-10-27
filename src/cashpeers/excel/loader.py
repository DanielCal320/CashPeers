from datetime import datetime
from sqlalchemy.orm import sessionmaker
from src.cashpeers.database import engine
from src.cashpeers.models import Empresa, Tercero, Factura, CargaArchivo

Session = sessionmaker(bind=engine)

def cargar_facturas_en_bd(datos_facturas: list, nombre_archivo: str) -> tuple[bool, str]:
    """
    Inserta o actualiza facturas y terceros en la base de datos.
    Se ejecuta de forma transaccional (todo o nada).
    """
    session = Session()
    
    try:
        empresa = session.query(Empresa).filter_by(nit="901450589").first()
        if not empresa:
            empresa = Empresa(nombre="DATAPEERS S.A.S", nit="901450589")
            session.add(empresa)
            session.flush()

        filas_leidas = len(datos_facturas)
        filas_insertadas_o_actualizadas = 0

        for fila in datos_facturas:
            nit = fila['nit']
            numero_factura = fila['numero_factura']

            tercero = session.query(Tercero).filter_by(empresa_id=empresa.id, nit=nit).first()
            if not tercero:
                tercero = Tercero(
                    empresa_id=empresa.id, 
                    nit=nit, 
                    nombre_legal=fila['razon_social']
                )
                session.add(tercero)
                session.flush()

            factura = session.query(Factura).filter_by(empresa_id=empresa.id, numero_factura=numero_factura).first()

            valor_bruto_str = str(fila['valor_bruto'])
            valor_neto_str = str(fila['valor_neto'])

            if factura:
                factura.fecha = fila['fecha']
                factura.valor_bruto = valor_bruto_str
                factura.valor_neto = valor_neto_str
                factura.estado = fila['estado']
            else:
                factura = Factura(
                    empresa_id=empresa.id,
                    tercero_id=tercero.id,
                    numero_factura=numero_factura,
                    fecha=fila['fecha'],
                    valor_bruto=valor_bruto_str,
                    retenciones="0",
                    valor_neto=valor_neto_str,
                    estado=fila['estado']
                )
                session.add(factura)
            
            filas_insertadas_o_actualizadas += 1

        carga_registro = CargaArchivo(
            empresa_id=empresa.id,
            nombre_archivo=nombre_archivo,
            tipo_archivo="FACTURACION",
            fecha_carga=datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            filas_leidas=filas_leidas,
            filas_insertadas=filas_insertadas_o_actualizadas,
            filas_rechazadas=0
        )
        session.add(carga_registro)

        session.commit()
        return True, f"Éxito: Se procesaron y guardaron {filas_insertadas_o_actualizadas} facturas de {nombre_archivo}."

    except Exception as e:
        session.rollback()
        return False, f"Error en la transacción BD. Se hizo rollback. Detalle: {str(e)}"
    
    finally:
        session.close()

from src.cashpeers.models import CuentaBancaria, Movimiento

def cargar_movimientos_en_bd(datos_movimientos: list, nombre_archivo: str) -> tuple[bool, str]:
    """
    Inserta movimientos bancarios en la base de datos evitando duplicados.
    Se ejecuta de forma transaccional.
    """
    session = Session()
    try:
        empresa = session.query(Empresa).filter_by(nit="901450589").first()
        if not empresa:
            empresa = Empresa(nombre="DATAPEERS S.A.S", nit="901450589")
            session.add(empresa)
            session.flush()

        filas_leidas = len(datos_movimientos)
        filas_insertadas = 0

        numero_cuenta = datos_movimientos[0]['cuenta'] if datos_movimientos else ""

        cuenta_bd = session.query(CuentaBancaria).filter_by(empresa_id=empresa.id, numero=numero_cuenta).first()
        if not cuenta_bd:
            cuenta_bd = CuentaBancaria(
                empresa_id=empresa.id,
                nombre=f"Cuenta {numero_cuenta[-4:]}",
                numero=numero_cuenta,
                banco="BBVA",
                activa=1
            )
            session.add(cuenta_bd)
            session.flush()

        for fila in datos_movimientos:
            hash_dedupe = fila['hash_dedupe']

            existe = session.query(Movimiento).filter_by(empresa_id=empresa.id, hash_dedupe=hash_dedupe).first()
            
            if not existe:
                movimiento = Movimiento(
                    empresa_id=empresa.id,
                    cuenta_bancaria_id=cuenta_bd.id,
                    fecha=fila['fecha'],
                    descripcion=fila['descripcion'],
                    valor=str(fila['valor']),
                    tipo=fila['tipo'],
                    referencia=fila['referencia'],
                    hash_dedupe=hash_dedupe
                )
                session.add(movimiento)
                filas_insertadas += 1

        carga_registro = CargaArchivo(
            empresa_id=empresa.id,
            nombre_archivo=nombre_archivo,
            tipo_archivo="BANCO",
            fecha_carga=datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            filas_leidas=filas_leidas,
            filas_insertadas=filas_insertadas,
            filas_rechazadas=filas_leidas - filas_insertadas
        )
        session.add(carga_registro)

        session.commit()
        return True, f"Éxito: Se procesaron {filas_leidas} movimientos, se insertaron {filas_insertadas} nuevos."

    except Exception as e:
        session.rollback()
        return False, f"Error en la transacción BD (Bancos). Rollback ejecutado. Detalle: {str(e)}"
    finally:
        session.close()