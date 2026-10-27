import hashlib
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

def leer_excel_banco(ruta_archivo: str, banco: str = 'BBVA') -> List[Dict[str, Any]]:
    """
    Lee un archivo Excel de extracto bancario.
    Extrae la cuenta, limpia los encabezados intermedios y genera un hash único.
    """
    ruta = Path(ruta_archivo)
    if not ruta.exists():
        raise FileNotFoundError(f"No se encontró el archivo: {ruta}")

    try:
        df_raw = pd.read_excel(ruta)

        cuenta = ""
        for index, row in df_raw.iterrows():
            for col in df_raw.columns:
                celda = str(row[col]).strip()
                if celda.startswith('Cuenta:'):
                    cuenta = str(row['Unnamed: 2']).strip()
                    break
            if cuenta: break
            
        if not cuenta:
            raise ValueError("No se pudo encontrar el número de cuenta en el archivo.")

        header_idx = -1
        for index, row in df_raw.iterrows():
            if 'FECHA DE OPERACIÓN' in row.values:
                header_idx = index
                break
                
        if header_idx == -1:
            raise ValueError("No se encontró la columna 'FECHA DE OPERACIÓN'.")

        df_data = df_raw.iloc[header_idx+1:].copy()
        df_data.columns = df_raw.iloc[header_idx].values

        df_data = df_data.dropna(subset=['FECHA DE OPERACIÓN'])

        movimientos = []
        for _, row in df_data.iterrows():
            fecha = str(row['FECHA DE OPERACIÓN']).strip()

            if fecha == 'FECHA DE OPERACIÓN' or fecha.lower() == 'nan':
                continue
                
            descripcion = str(row['OBSERVACIONES']).strip()
            referencia = str(row['NÚMERO DE MOVIMIENTO']).strip()
            if referencia.lower() == 'nan': referencia = ""

            importe = pd.to_numeric(row['IMPORTE (COP)'], errors='coerce')
            if pd.isna(importe):
                continue
                
            valor = abs(importe)
            tipo = 'DÉBITO' if importe < 0 else 'CRÉDITO'

            hash_str = f"{fecha}{valor}{descripcion}{cuenta}"
            hash_val = hashlib.sha256(hash_str.encode('utf-8')).hexdigest()
            
            movimientos.append({
                'fecha': fecha,
                'descripcion': descripcion,
                'valor': valor,
                'tipo': tipo,
                'referencia': referencia,
                'cuenta': cuenta,
                'hash_dedupe': hash_val
            })
            
        return movimientos

    except Exception as e:
        raise RuntimeError(f"Error procesando el archivo del banco: {str(e)}")