from src.cashpeers.database import engine, Base
from src.cashpeers.models import (
    Empresa,
    Tercero,
    Factura,
    Movimiento,
    MovimientoFactura,
    CargaArchivo,
    Periodo,
    Usuario,
    ReglaIdentificacion,
    ErrorCarga,
    CuentaBancaria,
)

Base.metadata.create_all(bind=engine)

print("TABLAS CREADAS CORRECTAMENTE")