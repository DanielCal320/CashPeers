from datetime import datetime
from sqlalchemy.orm import sessionmaker
from src.cashpeers.database import engine
from src.cashpeers.models import Empresa, Tercero, Factura, CargaArchivo

# Crear la fábrica de sesiones atada a tu base de datos
Session = sessionmaker(bind=engine)

def cargar_facturas_en_bd(datos_facturas: list, nombre_archivo: str) -> tuple[bool, str]:
    """
    Inserta o actualiza facturas y terceros en la base de datos.
    Se ejecuta de forma transaccional (todo o nada).
    """
    session = Session()
    
    try:
        # 1. Asegurar que existe la empresa (Para el prototipo usamos DATAPEERS)
        empresa = session.query(Empresa).filter_by(nit="901450589").first()
        if not empresa:
            empresa = Empresa(nombre="DATAPEERS S.A.S", nit="901450589")
            session.add(empresa)
            session.flush() # Envia a la BD para obtener el empresa.id sin hacer commit aún

        filas_leidas = len(datos_facturas)
        filas_insertadas_o_actualizadas = 0

        # 2. Procesar cada fila leída del Excel
        for fila in datos_facturas:
            nit = fila['nit']
            numero_factura = fila['numero_factura']
            
            # --- TERCEROS ---
            # Buscar si el tercero ya existe para esta empresa
            tercero = session.query(Tercero).filter_by(empresa_id=empresa.id, nit=nit).first()
            if not tercero:
                tercero = Tercero(
                    empresa_id=empresa.id, 
                    nit=nit, 
                    nombre_legal=fila['razon_social']
                )
                session.add(tercero)
                session.flush() # Necesitamos el tercero.id para la factura

            # --- FACTURAS ---
            # Buscar si la factura ya existe
            factura = session.query(Factura).filter_by(empresa_id=empresa.id, numero_factura=numero_factura).first()
            
            # Nota: En tu models.py los valores están como String, así que convertimos los números a str.
            valor_bruto_str = str(fila['valor_bruto'])
            valor_neto_str = str(fila['valor_neto'])

            if factura:
                # Si existe, la actualizamos
                factura.fecha = fila['fecha']
                factura.valor_bruto = valor_bruto_str
                factura.valor_neto = valor_neto_str
                factura.estado = fila['estado']
            else:
                # Si no existe, la creamos
                factura = Factura(
                    empresa_id=empresa.id,
                    tercero_id=tercero.id,
                    numero_factura=numero_factura,
                    fecha=fila['fecha'],
                    valor_bruto=valor_bruto_str,
                    retenciones="0", # Valor por defecto si no viene en el Excel
                    valor_neto=valor_neto_str,
                    estado=fila['estado']
                )
                session.add(factura)
            
            filas_insertadas_o_actualizadas += 1

        # 3. Registrar la auditoría de la carga del archivo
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

        # 4. Confirmar la transacción
        session.commit()
        return True, f"Éxito: Se procesaron y guardaron {filas_insertadas_o_actualizadas} facturas de {nombre_archivo}."

    except Exception as e:
        # Si CUALQUIER error ocurre, se revierte toda la operación (No entra nada)
        session.rollback()
        return False, f"Error en la transacción BD. Se hizo rollback. Detalle: {str(e)}"
    
    finally:
        # Siempre cerrar la sesión
        session.close()