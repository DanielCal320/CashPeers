from src.cashpeers.excel.reader import leer_excel_banco
from src.cashpeers.excel.loader import cargar_movimientos_en_bd

archivo_banco = 'Historicodemovimientos.xls'

try:
    print(f"Leyendo archivo de banco {archivo_banco}...")
    datos_banco = leer_excel_banco(archivo_banco)
    
    if datos_banco:
        print(f"Intentando guardar {len(datos_banco)} movimientos...")
        exito, mensaje = cargar_movimientos_en_bd(datos_banco, archivo_banco)
        print(mensaje)

        print("\nProbando cargar el mismo archivo por segunda vez (para probar anti-duplicados)...")
        exito2, mensaje2 = cargar_movimientos_en_bd(datos_banco, archivo_banco)
        print(mensaje2)
except Exception as e:
    print(f"Error: {e}")