import pandas as pd



df = pd.read_excel("d:/Tesis/Agro.xlsx")


# Mostrar las primeras filas
print(df.head())

df = df.drop_duplicates()
df = df.fillna(0)
df = df.applymap(lambda x: int(x) if isinstance(x, float) else x)
df = df.dropna(axis=1, how="all")





#SEGMENT CODE


mapping = {
    "Agroquímicos": 101,
    "Fertilizantes": 102,
    "Nutricion vegetal": 103,
    "Semillas": 104
}

# Asignar códigos
df["SEGMENT_CODE"] = df["product_line"].map(mapping)

col = df.columns[16]
df[col] = pd.to_numeric(df[col], errors="coerce")   # valores inválidos → NaN
df[col] = df[col].apply(lambda x: None if pd.isna(x) else float(x))


# Convertir todas las columnas float a int

for col in df.select_dtypes(include=["float"]).columns:
    # Primero convertir a numérico y reemplazar NaN por 0
    df[col] = pd.to_numeric(df[col], errors="coerce").fillna(0).astype(int)

ruta = r"D:\Tesis\Limpio.xlsx"
df.to_csv(ruta, index=False)
print(df.dtypes)




import pyodbc

conn_str = (
    r"Driver={ODBC Driver 17 for SQL Server};"
    r"Server=.\SQLEXPRESS;"  
    r"Database=Tesis;"
    r"Trusted_Connection=yes;"
)


try:
    conn = pyodbc.connect(conn_str)
    cursor = conn.cursor()
    print("Conexión exitosa a SQL Server")

    # Vaciar la tabla antes de insertar
    cursor.execute("TRUNCATE TABLE staging_Agro")
    conn.commit()
    print("Tabla staging_Agro truncada correctamente")

    # Construir sentencia INSERT dinámica
    cols = ",".join(df.columns)  # nombres de columnas
    placeholders = ",".join(["?"] * len(df.columns))  # parámetros

    sql = f"INSERT INTO staging_Agro ({cols}) VALUES ({placeholders})"

    # Insertar todas las filas de una sola vez con executemany (más eficiente)
    data = [tuple(row) for row in df.to_numpy()]
    cursor.executemany(sql, data)

    conn.commit()
    print("Datos insertados correctamente en staging_Agro")

    cursor.close()
    conn.close()

except Exception as e:
    print("Error al insertar:", e)






