
CREATE OR REPLACE PROCEDURE sp_migrar_staging_agro()
LANGUAGE plpgsql
AS $$
BEGIN

    ------------------------------------------------------------------
    -- 0. Restricciones UNIQUE necesarias para ON CONFLICT (idempotente)
    ------------------------------------------------------------------
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'uq_dist_pos_poscode_distcode'
    ) THEN
        ALTER TABLE dist_pos
            ADD CONSTRAINT uq_dist_pos_poscode_distcode
            UNIQUE (pos_code, distributor_code);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'uq_canales_pos_channel_poscode'
    ) THEN
        ALTER TABLE canales_pos
            ADD CONSTRAINT uq_canales_pos_channel_poscode
            UNIQUE (indirect_client_channel_code, pos_code);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'uq_pos_segmentos_segcode_poscode'
    ) THEN
        ALTER TABLE pos_segmentos
            ADD CONSTRAINT uq_pos_segmentos_segcode_poscode
            UNIQUE (segment_code, pos_code);
    END IF;

    ------------------------------------------------------------------
    -- 1. canales
    ------------------------------------------------------------------
    INSERT INTO canales (
        indirect_client_channel_code,
        sales_channel,
        indirect_cliente_group_channel_code,
        indirect_cliente_group_channel_description,
        imberton_channel_code,
        country_code,
        zone_code,
        address,
        sales_rep,
        id_staging
    )
    SELECT DISTINCT ON (sa.indirect_client_channel_code)
        sa.indirect_client_channel_code,
        sa.sales_channel,
        sa.indirect_cliente_group_channel_code,
        sa.indirect_client_group_channel_description,
        sa.imberton_channel_code,
        sa.country_code,
        sa.zone_code,
        sa.address,
        sa.sales_rep,
        sa.id_staging
    FROM staging_agro sa
    WHERE sa.indirect_client_channel_code IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM canales c
          WHERE c.indirect_client_channel_code = sa.indirect_client_channel_code
      )
    ORDER BY sa.indirect_client_channel_code, sa.id_staging;

    ------------------------------------------------------------------
    -- 2. distribuidores
    ------------------------------------------------------------------
    INSERT INTO distribuidores (
        company_code,
        company_description,
        distribuitor_group_description,
        distributor_code,
        distributor_name,
        id_staging
    )
    SELECT DISTINCT ON (sa.distributor_code)
        sa.company_code,
        sa.company_description,
        sa.distribuitor_group_description,
        sa.distributor_code,
        sa.distributor_name,
        sa.id_staging
    FROM staging_agro sa
    WHERE sa.distributor_code IS NOT NULL
      AND TRIM(sa.distributor_code) <> ''
      AND NOT EXISTS (
          SELECT 1 FROM distribuidores d
          WHERE d.distributor_code = sa.distributor_code
      )
    ORDER BY sa.distributor_code, sa.id_staging;

    ------------------------------------------------------------------
    -- 3. segmentos
    ------------------------------------------------------------------
    INSERT INTO segmentos (
        segment_code,
        agri_segment,
        product_line,
        id_staging
    )
    SELECT DISTINCT ON (sa.segment_code)
        sa.segment_code,
        sa.agri_segment,
        sa.product_line,
        sa.id_staging
    FROM staging_agro sa
    WHERE sa.segment_code IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM segmentos s
          WHERE s.segment_code = sa.segment_code
      )
    ORDER BY sa.segment_code, sa.id_staging;

    ------------------------------------------------------------------
    -- 4. puntos_venta
    ------------------------------------------------------------------
    INSERT INTO puntos_venta (
        pos_code,
        pos_name,
        legal_id,
        indirect_cliente_group_code,
        indirect_cliente_group_description,
        sales_representative_code,
        sales_representative_description,
        distribuitor_type,
        id_staging
    )
    SELECT DISTINCT ON (sa.pos_code)
        sa.pos_code,
        sa.pos_name,
        sa.legal_id,
        sa.indirect_cliente_group_code,
        sa.indirect_cliente_group_description,
        sa.sales_representative_code,
        sa.sales_representative_description,
        sa.distribuitor_type,
        sa.id_staging
    FROM staging_agro sa
    WHERE sa.pos_code IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM puntos_venta pv
          WHERE pv.pos_code = sa.pos_code
      )
    ORDER BY sa.pos_code, sa.id_staging;

    ------------------------------------------------------------------
    -- 5. dist_pos
    ------------------------------------------------------------------
    INSERT INTO dist_pos (
        id_distribuidor,
        id_pos,
        distributor_code,
        pos_name,
        pos_code
    )
    SELECT DISTINCT
        d.id_distribuidor,
        p.id_pos,
        s.distributor_code,
        s.pos_name,
        s.pos_code
    FROM staging_agro s
    JOIN distribuidores d ON d.distributor_code = s.distributor_code
    JOIN puntos_venta p ON p.pos_code = s.pos_code
    WHERE s.distributor_code IS NOT NULL
      AND s.pos_code IS NOT NULL
    ON CONFLICT (pos_code, distributor_code) DO NOTHING;

    ------------------------------------------------------------------
    -- 6. canales_pos
    ------------------------------------------------------------------
    INSERT INTO canales_pos (
        id_canal,
        id_pos,
        sales_channel,
        indirect_client_channel_code,
        pos_name,
        pos_code
    )
    SELECT DISTINCT
        c.id_canal,
        p.id_pos,
        s.sales_channel,
        s.indirect_client_channel_code,
        p.pos_name,
        s.pos_code
    FROM staging_agro s
    JOIN canales c ON c.indirect_client_channel_code = s.indirect_client_channel_code
    JOIN puntos_venta p ON p.pos_code = s.pos_code
    WHERE s.indirect_client_channel_code IS NOT NULL
      AND s.pos_code IS NOT NULL
    ON CONFLICT (indirect_client_channel_code, pos_code) DO NOTHING;

    ------------------------------------------------------------------
    -- 7. pos_segmentos
    ------------------------------------------------------------------
    INSERT INTO pos_segmentos (
        id_segmento,
        id_pos,
        product_line,
        segment_code,
        pos_name,
        pos_code
    )
    SELECT DISTINCT
        seg.id_segmento,
        p.id_pos,
        s.product_line,
        s.segment_code,
        p.pos_name,
        s.pos_code
    FROM staging_agro s
    JOIN segmentos seg ON seg.segment_code = s.segment_code
    JOIN puntos_venta p ON p.pos_code = s.pos_code
    WHERE s.segment_code IS NOT NULL
      AND s.pos_code IS NOT NULL
    ON CONFLICT (segment_code, pos_code) DO NOTHING;

    RAISE NOTICE 'Migración de staging_agro completada: canales, distribuidores, segmentos, puntos_venta, dist_pos, canales_pos, pos_segmentos.';

END;
$$;


CALL sp_migrar_staging_agro();



