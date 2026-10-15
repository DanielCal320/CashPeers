from pathlib import Path
from typing import List, Dict, Any
import pandas as pd

def leer_excel_contapyme(ruta_archivo: str) -> List[Dict[str, Any]]:
    """
    Lee un archivo Excel de facturación de ContaPyme.
    Ignora errores de formato usando el motor calamine,
    salta los encabezados, filtra repeticiones de página y limpia los datos.
    """
    ruta = Path(ruta_archivo)

    if not ruta.exists():
        raise FileNotFoundError(f"No se encontró el archivo: {ruta}")

    if ruta.suffix.lower() not in [".xlsx", ".xls"]:
        raise ValueError("El archivo debe tener extensión .xlsx o .xls")

    try:
        df = pd.read_excel(ruta, engine='calamine', skiprows=4)
        
        mapeo_columnas = {
            'No. Doc.': 'numero_factura',
            'd/m': 'fecha',
            'Cliente': 'nit',
            'Unnamed: 5': 'razon_social', 
            'Valor bruto': 'valor_bruto',
            'Total': 'valor_neto'
        }
        
        df = df.rename(columns=mapeo_columnas)
        columnas_finales = [col for col in mapeo_columnas.values() if col in df.columns]
        df = df[columnas_finales]
        
        df = df.dropna(subset=['numero_factura', 'nit'])
        
        df = df[df['numero_factura'].astype(str).str.strip() != 'No. Doc.']
        df = df[df['valor_bruto'].astype(str).str.strip() != 'Valor bruto']
        
        df['nit'] = df['nit'].astype(str).str.replace(r'\.0$', '', regex=True).str.strip()
        
        for col in ['valor_bruto', 'valor_neto']:
            if col in df.columns:
                df[col] = df[col].astype(str).str.replace(',', '', regex=False)
                df[col] = pd.to_numeric(df[col], errors='coerce')
        
        df = df.dropna(subset=['valor_bruto'])
        
        df['estado'] = 'Abierta'
        
        return df.to_dict(orient='records')

    except Exception as e:
        raise RuntimeError(f"Error procesando el archivo de facturación de ContaPyme: {str(e)}")


def leer_excel_banco(ruta_archivo: str, mapeo_banco: Dict[str, str]) -> List[Dict[str, Any]]:
    pass