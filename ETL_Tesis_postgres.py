import pandas as pd
import psycopg2

# Leer archivo Excel
df = pd.read_excel("d:/Tesis/Agro.xlsx")

# Mostrar primeras filas
print(df.head())

# Limpieza de datos
df = df.drop_duplicates()
df = df.fillna(0)
df = df.applymap(lambda x: int(x) if isinstance(x, float) else x)
df = df.dropna(axis=1, how="all")

# SEGMENT CODE
mapping = {
    "Agroquímicos": 101,
    "Fertilizantes": 102,
    "Nutricion vegetal": 103,
    "Semillas": 104
}
df["SEGMENT_CODE"] = df["product_line"].map(mapping)

# Ejemplo de columna específica (posición 16)
col = df.columns[16]
df[col] = pd.to_numeric(df[col], errors="coerce")   # valores inválidos → NaN
df[col] = df[col].apply(lambda x: None if pd.isna(x) else float(x))

# Convertir todas las columnas float a int
for col in df.select_dtypes(include=["float"]).columns:
    df[col] = pd.to_numeric(df[col], errors="coerce").fillna(0).astype(int)

# Guardar archivo limpio
ruta = r"D:\Tesis\Limpio.xlsx"
df.to_csv(ruta, index=False)
print(df.dtypes)

# Conexión a PostgreSQL
conn_str = {
    "host": "192.168.50.234",
    "dbname": "tesis",
    "user": "tesis",
    "password": "tesis",
    "port": 5433,
}

try:
    conn = psycopg2.connect(**conn_str)
    cursor = conn.cursor()
    print("Conexión exitosa a PostgreSQL")

    # Vaciar la tabla antes de insertar
    cursor.execute("TRUNCATE TABLE staging_Agro RESTART IDENTITY CASCADE;")
    conn.commit()
    print("Tabla staging_Agro truncada correctamente")

    # Construir sentencia INSERT dinámica
    cols = ",".join(df.columns)  # nombres de columnas
    placeholders = ",".join(["%s"] * len(df.columns))  # parámetros para psycopg2

    sql = f"INSERT INTO staging_Agro ({cols}) VALUES ({placeholders})"

    # Insertar todas las filas de una sola vez con executemany
    data = [tuple(row) for row in df.to_numpy()]
    cursor.executemany(sql, data)

    conn.commit()
    print("Datos insertados correctamente en staging_Agro")

    cursor.close()
    conn.close()

except Exception as e:
    print("Error al insertar:", e)
