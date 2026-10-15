import pandas as pd
from src.cashpeers.database import engine

print("--- DATOS DE LA EMPRESA CREADA ---")
print(pd.read_sql("SELECT * FROM empresas", engine))

print("\n--- PRIMEROS 5 TERCEROS CREADOS ---")
print(pd.read_sql("SELECT * FROM terceros LIMIT 5", engine))

print("\n--- PRIMERAS 5 FACTURAS CREADAS ---")
print(pd.read_sql("SELECT id, numero_factura, valor_neto FROM facturas LIMIT 5", engine))

print("\n--- AUDITORÍA DE CARGA ---")
print(pd.read_sql("SELECT * FROM cargas_archivos", engine))