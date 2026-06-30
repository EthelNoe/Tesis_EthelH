

/**procedimiento almacenado**/



SELECT insertar_staging();

***

CREATE OR REPLACE FUNCTION insertar_staging()
RETURNS void AS
$$
BEGIN
    -- Insertar en canales
    INSERT INTO canales (
        INDIRECT_CLIENT_CHANNEL_CODE,
        sales_channel,
        INDIRECT_CLIENTE_GROUP_CHANNEL_CODE,
        INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION,
        IMBERTON_CHANNEL_CODE,
        country_code,
        zone_code,
        ADDRESS,
        sales_rep
    )
    SELECT DISTINCT
        s.INDIRECT_CLIENT_CHANNEL_CODE,
        s.sales_channel,
        s.INDIRECT_CLIENTE_GROUP_CHANNEL_CODE,
        s.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION,
        s.IMBERTON_CHANNEL_CODE,
        s.country_code,
        s.zone_code,
        s.ADDRESS,
        s.sales_rep
    FROM staging_agro s
    WHERE NOT EXISTS (
        SELECT 1
        FROM canales c
        WHERE c.INDIRECT_CLIENT_CHANNEL_CODE = s.INDIRECT_CLIENT_CHANNEL_CODE
          AND c.sales_channel = s.sales_channel
          AND c.INDIRECT_CLIENTE_GROUP_CHANNEL_CODE = s.INDIRECT_CLIENTE_GROUP_CHANNEL_CODE
          AND c.IMBERTON_CHANNEL_CODE = s.IMBERTON_CHANNEL_CODE
          AND c.country_code = s.country_code
          AND c.zone_code = s.zone_code
          AND c.ADDRESS = s.ADDRESS
          AND c.sales_rep = s.sales_rep
    );

    -- Insertar en distribuidores
    INSERT INTO distribuidores (
        COMPANY_CODE,
        COMPANY_DESCRIPTION,
        DISTRIBUITOR_GROUP_DESCRIPTION,
        distributor_code,
        distributor_name
    )
    SELECT DISTINCT
        s.COMPANY_CODE,
        s.COMPANY_DESCRIPTION,
        s.DISTRIBUITOR_GROUP_DESCRIPTION,
        s.distributor_code,
        s.distributor_name
    FROM staging_agro s
    WHERE NOT EXISTS (
        SELECT 1
        FROM distribuidores d
        WHERE d.COMPANY_CODE = s.COMPANY_CODE
          AND d.COMPANY_DESCRIPTION = s.COMPANY_DESCRIPTION
          AND d.DISTRIBUITOR_GROUP_DESCRIPTION = s.DISTRIBUITOR_GROUP_DESCRIPTION
          AND d.distributor_code = s.distributor_code
          AND d.distributor_name = s.distributor_name
    );

    -- Insertar en Puntos_Venta
    INSERT INTO puntos_venta (
        pos_code,
        pos_name,
        LEGAL_ID,
        INDIRECT_CLIENTE_GROUP_CODE,
        INDIRECT_CLIENTE_GROUP_DESCRIPTION,
        SALES_REPRESENTATIVE_CODE,
        SALES_REPRESENTATIVE_DESCRIPTION,
        DISTRIBUITOR_TYPE,
        id_distribuidor,
        id_canal
    )
    SELECT DISTINCT
        s.pos_code,
        s.pos_name,
        s.LEGAL_ID,
        s.INDIRECT_CLIENTE_GROUP_CODE,
        s.INDIRECT_CLIENTE_GROUP_DESCRIPTION,
        s.SALES_REPRESENTATIVE_CODE,
        s.SALES_REPRESENTATIVE_DESCRIPTION,
        s.DISTRIBUITOR_TYPE,
        d.id_distribuidor,   -- FK obtenido de distribuidores
        c.id_canal           -- FK obtenido de canales
    FROM staging_agro s
    INNER JOIN distribuidores d
        ON d.distributor_code = s.distributor_code
       AND d.COMPANY_CODE = s.COMPANY_CODE
    INNER JOIN canales c
        ON c.INDIRECT_CLIENT_CHANNEL_CODE = s.INDIRECT_CLIENT_CHANNEL_CODE
       AND c.sales_channel = s.sales_channel
    WHERE NOT EXISTS (
        SELECT 1
        FROM puntos_venta pv
        WHERE pv.pos_code = s.pos_code
          AND pv.LEGAL_ID = s.LEGAL_ID
          AND pv.id_distribuidor = d.id_distribuidor
          AND pv.id_canal = c.id_canal
    );

    -- Insertar en Segmentos
    INSERT INTO segmentos (
        segment_code,
        agri_segment,
        product_line,
        id_pos
    )
    SELECT DISTINCT
        s.SEGMENT_CODE,
        s.agri_segment,
        s.product_line,
        pv.id_pos
    FROM staging_agro s
    INNER JOIN puntos_venta pv
        ON pv.pos_code = s.pos_code
       AND pv.LEGAL_ID = s.LEGAL_ID
    WHERE NOT EXISTS (
        SELECT 1
        FROM segmentos seg
        WHERE seg.segment_code = s.SEGMENT_CODE
          AND seg.agri_segment = s.agri_segment
          AND seg.product_line = s.product_line
          AND seg.id_pos = pv.id_pos
    );

END;
$$ LANGUAGE plpgsql;

/*procedimiento para puntos de venta*/ POS

CREATE OR REPLACE FUNCTION insertar_staging_POS()
RETURNS void AS
$$
BEGIN

    INSERT INTO puntos_venta (
        pos_code,
        pos_name,
        LEGAL_ID,
        INDIRECT_CLIENTE_GROUP_CODE,
        INDIRECT_CLIENTE_GROUP_DESCRIPTION,
        SALES_REPRESENTATIVE_CODE,
        SALES_REPRESENTATIVE_DESCRIPTION,
        DISTRIBUITOR_TYPE,
        id_distribuidor,
        id_canal
    )

SELECT DISTINCT
        c.id_canal,
		d.id_distribuidor,
        pv.id_pos
    FROM staging_agro s
    INNER JOIN canales c
        ON s.INDIRECT_CLIENT_CHANNEL_CODE = c.INDIRECT_CLIENT_CHANNEL_CODE AND
        s.sales_channel = c.sales_channel AND
        s.INDIRECT_CLIENTE_GROUP_CHANNEL_CODE= c.indirect_cliente_group_channel_code AND
        s.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION= c.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION AND
        s.IMBERTON_CHANNEL_CODE= c.imberton_channel_code  AND
        s.country_code= c.country_code AND
        s.zone_code= c.zone_code AND
        s.sales_rep= c.sales_rep
    INNER JOIN puntos_venta pv
        ON pv.pos_code = s.pos_code
       AND pv.LEGAL_ID = s.LEGAL_ID
       and pv.pos_name=s.pos_name 
        and pv.legal_id= s.legal_id 
        and pv.INDIRECT_CLIENTE_GROUP_CODE= s.INDIRECT_CLIENTE_GROUP_CODE
        and pv.INDIRECT_CLIENTE_GROUP_DESCRIPTION= s.INDIRECT_CLIENTE_GROUP_DESCRIPTION
        and pv.SALES_REPRESENTATIVE_CODE= s.SALES_REPRESENTATIVE_CODE
        and pv.SALES_REPRESENTATIVE_DESCRIPTION= s.SALES_REPRESENTATIVE_DESCRIPTION
        and pv.DISTRIBUITOR_TYPE= s.DISTRIBUITOR_TYPE

    INNER JOIN distribuidores d 
    ON d.COMPANY_CODE = s.COMPANY_CODE
	AND d.company_description= s.company_description
	AND d.distribuitor_group_description=s.distribuitor_group_description
	AND  d.distributor_code = s.distributor_code
	and d.distributor_name= s.distributor_name
   
    WHERE NOT EXISTS (
        SELECT 1
        FROM canales_pos cp
        WHERE cp.id_canal = c.id_canal
          AND cp.id_pos = pv.id_pos

    );

END;
$$ LANGUAGE plpgsql;






select* from puntos_venta;


SELECT
        count(1)
    FROM staging_agro s
    INNER JOIN canales c
        ON s.INDIRECT_CLIENT_CHANNEL_CODE = c.INDIRECT_CLIENT_CHANNEL_CODE AND
        s.sales_channel = c.sales_channel AND
        s.INDIRECT_CLIENTE_GROUP_CHANNEL_CODE= c.indirect_cliente_group_channel_code AND
        s.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION= c.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION AND
        s.IMBERTON_CHANNEL_CODE= c.imberton_channel_code  AND
        s.country_code= c.country_code AND
        s.zone_code= c.zone_code AND
        s.sales_rep= c.sales_rep
    INNER JOIN puntos_venta pv
        ON pv.pos_code = s.pos_code
       AND pv.LEGAL_ID = s.LEGAL_ID
       and pv.pos_name=s.pos_name 
        and pv.legal_id= s.legal_id 
        and pv.INDIRECT_CLIENTE_GROUP_CODE= s.INDIRECT_CLIENTE_GROUP_CODE
        and pv.INDIRECT_CLIENTE_GROUP_DESCRIPTION= s.INDIRECT_CLIENTE_GROUP_DESCRIPTION
        and pv.SALES_REPRESENTATIVE_CODE= s.SALES_REPRESENTATIVE_CODE
        and pv.SALES_REPRESENTATIVE_DESCRIPTION= s.SALES_REPRESENTATIVE_DESCRIPTION
        and pv.DISTRIBUITOR_TYPE= s.DISTRIBUITOR_TYPE
       
    WHERE NOT EXISTS (
        SELECT 1
        FROM canales_pos cp
        WHERE cp.id_canal = c.id_canal
          AND cp.id_pos = pv.id_pos
    );


   

CREATE OR REPLACE FUNCTION insertar_staging_2()
RETURNS void AS
$$
BEGIN

   -- Insertar en Canales_POS (relación entre canales y puntos de venta)
    INSERT INTO canales_pos (
        id_canal,
        id_pos
    )
    SELECT DISTINCT
        c.id_canal,
        pv.id_pos
    FROM staging_agro s
    INNER JOIN canales c
        ON s.INDIRECT_CLIENT_CHANNEL_CODE = c.INDIRECT_CLIENT_CHANNEL_CODE AND
        s.sales_channel = c.sales_channel AND
        s.INDIRECT_CLIENTE_GROUP_CHANNEL_CODE= c.indirect_cliente_group_channel_code AND
        s.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION= c.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION AND
        s.IMBERTON_CHANNEL_CODE= c.imberton_channel_code  AND
        s.country_code= c.country_code AND
        s.zone_code= c.zone_code AND
        s.sales_rep= c.sales_rep
    INNER JOIN puntos_venta pv
        ON pv.pos_code = s.pos_code
       AND pv.LEGAL_ID = s.LEGAL_ID
    WHERE NOT EXISTS (
        SELECT 1
        FROM canales_pos cp
        WHERE cp.id_canal = c.id_canal
          AND cp.id_pos = pv.id_pos
    );

END;
$$ LANGUAGE plpgsql;




-- Canales: combinación única de código de canal y nombre
ALTER TABLE canales
ADD CONSTRAINT uq_canales UNIQUE (INDIRECT_CLIENT_CHANNEL_CODE, sales_channel);

-- Distribuidores: combinación única de código de compañía y distribuidor
ALTER TABLE distribuidores
ADD CONSTRAINT uq_distribuidores UNIQUE (COMPANY_CODE, distributor_code);

-- Puntos de venta: combinación única de código de POS, legal_id, distribuidor y canal
ALTER TABLE puntos_venta
ADD CONSTRAINT uq_puntos UNIQUE (pos_code, LEGAL_ID, id_distribuidor, id_canal);

-- Segmentos: combinación única de código de segmento, agri_segment, product_line y punto de venta
ALTER TABLE segmentos
ADD CONSTRAINT uq_segmentos UNIQUE (segment_code, agri_segment, product_line, id_pos);

-- Canales_POS: relación única entre canal y punto de venta
ALTER TABLE canales_pos
ADD CONSTRAINT uq_canales_pos UNIQUE (id_canal, id_pos);

-- Pos_Segmentos: relación única entre segmento y punto de venta
ALTER TABLE pos_segmentos
ADD CONSTRAINT uq_pos_segmentos UNIQUE (id_segmento, id_pos);

-- Dist_POS: relación única entre distribuidor y punto de venta
ALTER TABLE dist_pos
ADD CONSTRAINT uq_dist_pos UNIQUE (id_distribuidor, id_pos);












select* from canales;

DELETE FROM canales a
USING canales b
WHERE a.ctid < b.ctid
  AND a.indirect_client_channel_code = b.indirect_client_channel_code
  AND a.sales_channel = b.sales_channel;

-- Luego crea el constraint
ALTER TABLE canales
ADD CONSTRAINT uq_canales UNIQUE (indirect_client_channel_code, sales_channel);


SELECT insertar_staging_3();

select count(1) FROM canales
select count(1) from distribuidores  

select count(1) FROM canales a, canales b
WHERE a.ctid < b.ctid
  AND a.indirect_client_channel_code = b.indirect_client_channel_code
  AND a.sales_channel = b.sales_channel;

CREATE OR REPLACE FUNCTION insertar_staging_3()
RETURNS void AS
$$
BEGIN
    WITH datos AS (
        SELECT DISTINCT
            s.pos_code,
            s.pos_name,
            s.LEGAL_ID,
            s.INDIRECT_CLIENTE_GROUP_CODE,
            s.INDIRECT_CLIENTE_GROUP_DESCRIPTION,
            s.SALES_REPRESENTATIVE_CODE,
            s.SALES_REPRESENTATIVE_DESCRIPTION,
            s.DISTRIBUITOR_TYPE,
            s.COMPANY_CODE,
            s.COMPANY_DESCRIPTION,
            s.DISTRIBUITOR_GROUP_DESCRIPTION,
            s.distributor_code,
            s.distributor_name,
            s.INDIRECT_CLIENT_CHANNEL_CODE,
            s.sales_channel,
            s.INDIRECT_CLIENTE_GROUP_CHANNEL_CODE,
            s.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION,
            s.IMBERTON_CHANNEL_CODE,
            s.country_code,
            s.zone_code,
            s.ADDRESS,
            s.sales_rep,
            s.SEGMENT_CODE,
            s.agri_segment,
            s.product_line
        FROM staging_agro s
    )
    -- Insertar en canales
    INSERT INTO canales (
        INDIRECT_CLIENT_CHANNEL_CODE,
        sales_channel,
        INDIRECT_CLIENTE_GROUP_CHANNEL_CODE,
        INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION,
        IMBERTON_CHANNEL_CODE,
        country_code,
        zone_code,
        ADDRESS,
        sales_rep
    )
    SELECT
        d.INDIRECT_CLIENT_CHANNEL_CODE,
        d.sales_channel,
        d.INDIRECT_CLIENTE_GROUP_CHANNEL_CODE,
        d.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION,
        d.IMBERTON_CHANNEL_CODE,
        d.country_code,
        d.zone_code,
        d.ADDRESS,
        d.sales_rep
    FROM datos d
    ON CONFLICT (INDIRECT_CLIENT_CHANNEL_CODE, sales_channel) DO NOTHING;

    -- Insertar en distribuidores
    INSERT INTO distribuidores (
        COMPANY_CODE,
        COMPANY_DESCRIPTION,
        DISTRIBUITOR_GROUP_DESCRIPTION,
        distributor_code,
        distributor_name
    )
    SELECT
        d.COMPANY_CODE,
        d.COMPANY_DESCRIPTION,
        d.DISTRIBUITOR_GROUP_DESCRIPTION,
        d.distributor_code,
        d.distributor_name
    FROM datos d
    ON CONFLICT (COMPANY_CODE, distributor_code) DO NOTHING;

    -- Insertar en puntos_venta
    INSERT INTO puntos_venta (
        pos_code,
        pos_name,
        LEGAL_ID,
        INDIRECT_CLIENTE_GROUP_CODE,
        INDIRECT_CLIENTE_GROUP_DESCRIPTION,
        SALES_REPRESENTATIVE_CODE,
        SALES_REPRESENTATIVE_DESCRIPTION,
        DISTRIBUITOR_TYPE,
        id_distribuidor,
        id_canal
    )
    SELECT
        d.pos_code,
        d.pos_name,
        d.LEGAL_ID,
        d.INDIRECT_CLIENTE_GROUP_CODE,
        d.INDIRECT_CLIENTE_GROUP_DESCRIPTION,
        d.SALES_REPRESENTATIVE_CODE,
        d.SALES_REPRESENTATIVE_DESCRIPTION,
        d.DISTRIBUITOR_TYPE,
        dist.id_distribuidor,
        c.id_canal
    FROM datos d
    JOIN distribuidores dist ON dist.distributor_code = d.distributor_code AND dist.COMPANY_CODE = d.COMPANY_CODE
    JOIN canales c ON c.INDIRECT_CLIENT_CHANNEL_CODE = d.INDIRECT_CLIENT_CHANNEL_CODE AND c.sales_channel = d.sales_channel
    ON CONFLICT (pos_code, LEGAL_ID, id_distribuidor, id_canal) DO NOTHING;

    -- Insertar en segmentos
    INSERT INTO segmentos (
        segment_code,
        agri_segment,
        product_line,
        id_pos
    )
    SELECT
        d.SEGMENT_CODE,
        d.agri_segment,
        d.product_line,
        pv.id_pos
    FROM datos d
    JOIN puntos_venta pv ON pv.pos_code = d.pos_code AND pv.LEGAL_ID = d.LEGAL_ID
    ON CONFLICT (segment_code, agri_segment, product_line, id_pos) DO NOTHING;

    -- Insertar en canales_pos
    INSERT INTO canales_pos (
        id_canal,
        id_pos
    )
    SELECT
        c.id_canal,
        pv.id_pos
    FROM datos d
    JOIN canales c ON c.INDIRECT_CLIENT_CHANNEL_CODE = d.INDIRECT_CLIENT_CHANNEL_CODE AND c.sales_channel = d.sales_channel
    JOIN puntos_venta pv ON pv.pos_code = d.pos_code AND pv.LEGAL_ID = d.LEGAL_ID
    ON CONFLICT (id_canal, id_pos) DO NOTHING;

    -- Insertar en pos_segmentos
    INSERT INTO pos_segmentos (
        id_segmento,
        id_pos
    )
    SELECT
        seg.id_segmento,
        pv.id_pos
    FROM datos d
    JOIN puntos_venta pv ON pv.pos_code = d.pos_code AND pv.LEGAL_ID = d.LEGAL_ID
    JOIN segmentos seg ON seg.segment_code = d.SEGMENT_CODE AND seg.agri_segment = d.agri_segment AND seg.product_line = d.product_line
    ON CONFLICT (id_segmento, id_pos) DO NOTHING;

    -- Insertar en dist_pos
    INSERT INTO dist_pos (
        id_distribuidor,
        id_pos
    )
    SELECT
        dist.id_distribuidor,
        pv.id_pos
    FROM datos d
    JOIN distribuidores dist ON dist.distributor_code = d.distributor_code AND dist.COMPANY_CODE = d.COMPANY_CODE
    JOIN puntos_venta pv ON pv.pos_code = d.pos_code AND pv.LEGAL_ID = d.LEGAL_ID
    ON CONFLICT (id_distribuidor, id_pos) DO NOTHING;

END;
$$ LANGUAGE plpgsql;




select count(*)
    FROM staging_agro s
    INNER JOIN canales c
        ON s.INDIRECT_CLIENT_CHANNEL_CODE = c.INDIRECT_CLIENT_CHANNEL_CODE AND
        s.sales_channel = c.sales_channel AND
        s.INDIRECT_CLIENTE_GROUP_CHANNEL_CODE= c.indirect_cliente_group_channel_code AND
        s.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION= c.INDIRECT_CLIENTE_GROUP_CHANNEL_DESCRIPTION AND
        s.IMBERTON_CHANNEL_CODE= c.imberton_channel_code  AND
        s.country_code= c.country_code AND
        s.zone_code= c.zone_code AND
        s.sales_rep= c.sales_rep
    INNER JOIN puntos_venta pv
        ON pv.pos_code = s.pos_code
       AND pv.LEGAL_ID = s.LEGAL_ID
    WHERE NOT EXISTS (
        SELECT 1
        FROM canales_pos cp
        WHERE cp.id_canal = c.id_canal
          AND cp.id_pos = pv.id_pos
    );
    
    SELECT INDIRECT_CLIENT_CHANNEL_CODE, sales_channel,
       indirect_cliente_group_channel_code,
       indirect_cliente_group_channel_description,
       imberton_channel_code, country_code, zone_code, sales_rep,
       COUNT(*)
FROM canales
GROUP BY INDIRECT_CLIENT_CHANNEL_CODE, sales_channel,
         indirect_cliente_group_channel_code,
         indirect_cliente_group_channel_description,
         imberton_channel_code, country_code, zone_code, sales_rep
HAVING COUNT(*) > 1;













