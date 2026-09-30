CREATE TABLE staging_Agro (
    id_staging SERIAL PRIMARY KEY, -- clave técnica autoincremental

    COMPANY_CODE INT NOT NULL,
    COMPANY_DESCRIPTION VARCHAR(100),
    DISTRIBUITOR_GROUP_DESCRIPTION VARCHAR(150),
    distributor_code VARCHAR(50),
    distributor_name VARCHAR(150),

    pos_code INT,
    pos_name VARCHAR(150),
    LEGAL_ID VARCHAR(50),

    INDIRECT_CLIENTE_GROUP_CODE VARCHAR(200),
    INDIRECT_CLIENTE_GROUP_DESCRIPTION VARCHAR(350),

    SALES_REPRESENTATIVE_CODE INT,
    SALES_REPRESENTATIVE_DESCRIPTION VARCHAR(350),

    DISTRIBUITOR_TYPE VARCHAR(150),
    SEGMENT_CODE INT,
    agri_segment VARCHAR(100),
    nivel_cliente VARCHAR(100),

    INDIRECT_CLIENT_CHANNEL_CODE INT,
    sales_channel VARCHAR(100),

    INDIRECT_CLIENTE_GROUP_CHANNEL_CODE INT,
    INDIRECT_CLIENT_GROUP_CHANNEL_DESCRIPTION VARCHAR(300),

    IMBERTON_CHANNEL_CODE VARCHAR(50),
    IMBERTON_CHANNEL_DESCRIPTION VARCHAR(350),

    country_code VARCHAR(10),
    zone_code VARCHAR(150),

    ADDRESS VARCHAR(200),
    sales_rep VARCHAR(100),
    product_line VARCHAR(100)
); 



select * FROM  staging_agro;


CREATE TABLE distribuidores (
    id_distribuidor SERIAL PRIMARY KEY,

    COMPANY_CODE INT NOT NULL,
    COMPANY_DESCRIPTION VARCHAR(100),
    DISTRIBUITOR_GROUP_DESCRIPTION VARCHAR(150),
    distributor_code VARCHAR(50),
    distributor_name VARCHAR(150)
);

CREATE TABLE puntos_venta (
    id_pos SERIAL PRIMARY KEY, 

    pos_code INT NOT NULL,
    pos_name VARCHAR(150) NOT NULL,
    LEGAL_ID VARCHAR(50) NOT NULL,

    INDIRECT_CLIENTE_GROUP_CODE VARCHAR(150),
    INDIRECT_CLIENTE_GROUP_DESCRIPTION VARCHAR(150),

    SALES_REPRESENTATIVE_CODE INT,
    SALES_REPRESENTATIVE_DESCRIPTION VARCHAR(150),

    DISTRIBUITOR_TYPE VARCHAR(50)
);

-- Agregar columnas
ALTER TABLE puntos_venta
ADD COLUMN id_distribuidor INT,
ADD COLUMN id_canal INT;

-- Crear llaves foráneas
ALTER TABLE puntos_venta
ADD CONSTRAINT fk_distribuidor_pos
    FOREIGN KEY (id_distribuidor)
    REFERENCES distribuidores (id_distribuidor)
    ON UPDATE CASCADE
    ON DELETE CASCADE;

ALTER TABLE puntos_venta
ADD CONSTRAINT fk_canal_pos
    FOREIGN KEY (id_canal)
    REFERENCES canales (id_canal)
    ON UPDATE CASCADE
    ON DELETE cascade
    
    
select * from staging_agro sa   


CREATE TABLE segmentos (
    id_segmento SERIAL PRIMARY KEY,   

    SEGMENT_CODE INT NOT NULL,
    agri_segment INT,
    product_line VARCHAR(100)
);

ALTER TABLE segmentos
ADD COLUMN id_pos INT;


ALTER TABLE segmentos

ADD CONSTRAINT fk_pos_segmentos
    FOREIGN KEY (id_pos)
    REFERENCES puntos_venta (id_pos)
    ON UPDATE CASCADE
    ON DELETE cascade
    
alter table segmentos 
alter column agri_segment TYPE varchar(200);


CREATE TABLE canales (
    id_canal SERIAL PRIMARY KEY,   

    
    INDIRECT_CLIENT_CHANNEL_CODE INT,
    sales_channel VARCHAR(100),

    INDIRECT_CLIENTE_GROUP_CHANNEL_CODE INT,
    INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION VARCHAR(150),

    IMBERTON_CHANNEL_CODE INT,

    country_code VARCHAR(10),
    zone_code VARCHAR(50),

    ADDRESS TEXT,
    sales_rep VARCHAR(100)
);

CREATE TABLE canales_pos (
    id_canales_pos SERIAL PRIMARY KEY, 

    id_canal INT NOT NULL,
    id_pos INT NOT NULL,

  
    CONSTRAINT fk_canal
        FOREIGN KEY (id_canal)
        REFERENCES canales (id_canal)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_pos
        FOREIGN KEY (id_pos)
        REFERENCES puntos_venta (id_pos)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


CREATE TABLE dist_pos (
    id_dist_pos SERIAL PRIMARY KEY, -- clave técnica autoincremental

    id_distribuidor INT NOT NULL,
    id_pos INT NOT NULL,

    -- Llave foránea hacia distribuidores
    CONSTRAINT fk_distribuidor
        FOREIGN KEY (id_distribuidor)
        REFERENCES distribuidores (id_distribuidor)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    -- Llave foránea hacia puntos_venta
    CONSTRAINT fk_pos
        FOREIGN KEY (id_pos)
        REFERENCES puntos_venta (id_pos)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE dist_pos (
    id_dist_pos SERIAL PRIMARY KEY, -- clave técnica autoincremental

    id_distribuidor INT NOT NULL,
    id_pos INT NOT NULL,

    -- Llave foránea hacia distribuidores
    CONSTRAINT fk_distribuidor
        FORCREATE TABLE dist_pos (
    id_dist_pos SERIAL PRIMARY KEY, -- clave técnica autoincremental

    id_distribuidor INT NOT NULL,
    id_pos INT NOT NULL,

    -- Llave foránea hacia distribuidores
    CONSTRAINT fk_distribuidor
        FOREIGN KEY (id_distribuidor)
        REFERENCES distribuidores (id_distribuidor)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    -- Llave foránea hacia puntos_venta
    CONSTRAINT fk_pos
        FOREIGN KEY (id_pos)
        REFERENCES puntos_venta (id_pos)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);EIGN KEY (id_distribuidor)
        REFERENCES distribuidores (id_distribuidor)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    -- Llave foránea hacia puntos_venta
    CONSTRAINT fk_pos
        FOREIGN KEY (id_pos)
        REFERENCES puntos_venta (id_pos)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE pos_segmentos (
    id_pos_segmentos SERIAL PRIMARY KEY, -- clave técnica autoincremental

    id_segmento INT NOT NULL,
    id_pos INT NOT NULL,

    -- Llave foránea hacia distribuidores
    CONSTRAINT fk_segmentos
        FOREIGN KEY (id_segmento)
        REFERENCES segmentos (id_segmento)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    -- Llave foránea hacia puntos_venta
    CONSTRAINT fk_pos
        FOREIGN KEY (id_pos)
        REFERENCES puntos_venta (id_pos)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);



SELECT * from canales




ALTER TABLE staging_Agro
ALTER COLUMN indirect_cliente_group_code TYPE VARCHAR(350);

