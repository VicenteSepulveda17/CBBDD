-- =====================================================
-- PRY2205 - SEMANA 6
-- BANK OF BONK
-- CASO 1: REPORTERIA DE CLIENTES
-- =====================================================

-- Solicitar cantidad minima de transacciones
-- mediante variable de sustitucion.

SELECT
    INITCAP(
        TRIM(
            c.pnombre || ' ' ||
            c.appaterno || ' ' ||
            NVL(c.apmaterno, '')
        )
    ) AS "Nombre Cliente",

    TO_CHAR(
        c.numrun,
        'FM99G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) || '-' || UPPER(c.dvrun) AS "RUT Cliente",

    TO_CHAR(
        c.fecha_inscripcion,
        'MM-YYYY'
    ) AS "Fecha Inscripcion",

    CASE
        WHEN r.cod_region IN (1, 2, 3, 4, 15)
            THEN 'Norte'
        WHEN r.cod_region IN (5, 6, 7, 8, 13, 16)
            THEN 'Centro'
        WHEN r.cod_region IN (9, 10, 11, 12, 14)
            THEN 'Sur'
        ELSE 'Sin Clasificar'
    END AS "Zona Cliente",

    tc.nombre_tipo_cliente AS "Tipo Cliente",

    COUNT(DISTINCT tr.nro_transaccion)
        AS "Transacciones",

    tj.nro_tarjeta AS "Numero Tarjeta",

    TO_CHAR(
        ROUND(tj.cupo_compra),
        'FM$999G999G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) AS "Cupo Compra",

    TO_CHAR(
        ROUND(NVL(tj.cupo_disp_compra, 0)),
        'FM$999G999G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) AS "Cupo Disponible",

    CASE
        WHEN NVL(tj.cupo_compra, 0) = 0 THEN 0
        ELSE ROUND(
            NVL(tj.cupo_disp_compra, 0)
            / tj.cupo_compra * 100
        )
    END AS "Disponibilidad %"

FROM CLIENTE c

JOIN TARJETA_CLIENTE tj
    ON c.numrun = tj.numrun

JOIN TRANSACCION_TARJETA_CLIENTE tr
    ON tj.nro_tarjeta = tr.nro_tarjeta

JOIN TIPO_CLIENTE tc
    ON c.cod_tipo_cliente = tc.cod_tipo_cliente

LEFT JOIN REGION r
    ON c.cod_region = r.cod_region

WHERE
    -- Transacciones del año calendario anterior
    tr.fecha_transaccion >=
        ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)

    AND tr.fecha_transaccion <
        TRUNC(SYSDATE, 'YYYY')

    -- Tarjetas que cumplen ambas condiciones
    AND tj.nro_tarjeta IN (

        -- Primera condicion:
        -- Cantidad minima de transacciones
        SELECT t1.nro_tarjeta
        FROM TRANSACCION_TARJETA_CLIENTE t1

        WHERE t1.fecha_transaccion >=
            ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)

          AND t1.fecha_transaccion <
            TRUNC(SYSDATE, 'YYYY')

        GROUP BY t1.nro_tarjeta

        HAVING COUNT(DISTINCT t1.nro_transaccion)
            >= &CANTIDAD_MINIMA

        INTERSECT

        -- Segunda condicion:
        -- Al menos un avance o super avance
        SELECT DISTINCT t2.nro_tarjeta
        FROM TRANSACCION_TARJETA_CLIENTE t2

        WHERE t2.fecha_transaccion >=
            ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)

          AND t2.fecha_transaccion <
            TRUNC(SYSDATE, 'YYYY')

          AND t2.cod_tptran_tarjeta IN (102, 103)
    )

GROUP BY
    c.pnombre,
    c.appaterno,
    c.apmaterno,
    c.numrun,
    c.dvrun,
    c.fecha_inscripcion,
    c.cod_region,
    r.cod_region,
    tc.nombre_tipo_cliente,
    tj.nro_tarjeta,
    tj.cupo_compra,
    tj.cupo_disp_compra

ORDER BY
    COUNT(DISTINCT tr.nro_transaccion) DESC,
    "Zona Cliente" ASC,
    "Nombre Cliente" ASC;

-- =====================================================
-- FIN CASO 1
-- =====================================================


-- =====================================================
-- CASO 2: RESUMEN DE COMPRA
-- =====================================================

INSERT INTO RESUMEN_COMPRA_AVANCE_PUNTOS
(
    RUN_CLIENTE,
    NOMBRE_CLIENTE,
    MONTO_COMPRAS_AVANCES,
    CATEGORIZACION_CLIENTE,
    PUNTOS
)

SELECT

    -- RUT CON SEPARADOR DE MILES Y DV EN MINUSCULA
    TO_CHAR(
        c.numrun,
        'FM99G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) || '-' || LOWER(c.dvrun) AS RUN_CLIENTE,

    -- NOMBRE COMPLETO EN FORMATO TITULO
    INITCAP(
        TRIM(
            NVL(c.pnombre, '') || ' ' ||
            NVL(c.snombre, '') || ' ' ||
            NVL(c.appaterno, '') || ' ' ||
            NVL(c.apmaterno, '')
        )
    ) AS NOMBRE_CLIENTE,

    -- MONTO TOTAL DE COMPRAS Y AVANCES
    TO_CHAR(
        ROUND(NVL(SUM(tr.monto_total_transaccion), 0)),
        'FM$999G999G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) AS MONTO_COMPRAS_AVANCES,

    -- CATEGORIZACION SEGUN MONTO ACUMULADO
    CASE
        WHEN NVL(SUM(tr.monto_total_transaccion), 0)
             <= 99999
            THEN 'SIN CATEGORIA'

        WHEN NVL(SUM(tr.monto_total_transaccion), 0)
             <= 1000000
            THEN 'BRONCE'

        WHEN NVL(SUM(tr.monto_total_transaccion), 0)
             <= 4000000
            THEN 'PLATA'

        WHEN NVL(SUM(tr.monto_total_transaccion), 0)
             <= 8000000
            THEN 'SILVER'

        WHEN NVL(SUM(tr.monto_total_transaccion), 0)
             <= 15000000
            THEN 'GOLD'

        ELSE 'PLATINUM'
    END AS CATEGORIZACION_CLIENTE,

    -- PUNTOS INICIALES
    0 AS PUNTOS

FROM CLIENTE c

JOIN TARJETA_CLIENTE tj
    ON c.numrun = tj.numrun

LEFT JOIN TRANSACCION_TARJETA_CLIENTE tr
    ON tj.nro_tarjeta = tr.nro_tarjeta

    -- TRANSACCIONES DEL AÑO CALENDARIO ANTERIOR
    AND tr.fecha_transaccion >=
        ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)

    AND tr.fecha_transaccion <
        TRUNC(SYSDATE, 'YYYY')

    -- SOLO OPERACIONES ASOCIADAS A TARJETA BCARD
    AND tr.cod_tptran_tarjeta IN
    (
        SELECT tt.cod_tptran_tarjeta
        FROM TIPO_TRANSACCION_TARJETA tt

        JOIN PRODUCTO p
            ON tt.cod_producto = p.cod_producto

        WHERE UPPER(p.nombre_producto) = 'TARJETA BCARD'
    )

-- PERIODO DE INSCRIPCION:
-- ULTIMOS 10 AÑOS CALENDARIO, SIN INCLUIR EL ACTUAL
WHERE c.fecha_inscripcion >=
      ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -120)

  AND c.fecha_inscripcion <
      TRUNC(SYSDATE, 'YYYY')

GROUP BY
    c.numrun,
    c.dvrun,
    c.pnombre,
    c.snombre,
    c.appaterno,
    c.apmaterno;

-- =====================================================
-- VERIFICACION DEL RESUMEN
-- =====================================================

SELECT
    RUN_CLIENTE,
    NOMBRE_CLIENTE,
    MONTO_COMPRAS_AVANCES,
    CATEGORIZACION_CLIENTE,
    PUNTOS
FROM RESUMEN_COMPRA_AVANCE_PUNTOS
ORDER BY NOMBRE_CLIENTE ASC;

-- =====================================================
-- FIN CASO 2
-- =====================================================


-- =====================================================
-- CASO 3: CALCULO DE PUNTOS
-- =====================================================

UPDATE RESUMEN_COMPRA_AVANCE_PUNTOS r

SET PUNTOS = (

    SELECT
        ROUND(
            NVL(SUM(tr.monto_total_transaccion), 0)
            / 10000 * 250
        )

    FROM CLIENTE c

    JOIN TARJETA_CLIENTE tc
        ON c.numrun = tc.numrun

    JOIN TRANSACCION_TARJETA_CLIENTE tr
        ON tc.nro_tarjeta = tr.nro_tarjeta

    JOIN TIPO_TRANSACCION_TARJETA tt
        ON tr.cod_tptran_tarjeta = tt.cod_tptran_tarjeta

    JOIN PRODUCTO p
        ON tt.cod_producto = p.cod_producto

    WHERE
        TO_CHAR(
            c.numrun,
            'FM99G999G999',
            'NLS_NUMERIC_CHARACTERS='',.'''
        ) || '-' || LOWER(c.dvrun) = r.RUN_CLIENTE

        AND UPPER(p.nombre_producto) = 'TARJETA BCARD'

        -- TRANSACCIONES DEL AÑO ANTERIOR
        AND tr.fecha_transaccion >=
            ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)

        AND tr.fecha_transaccion <
            TRUNC(SYSDATE, 'YYYY')
)

WHERE r.CATEGORIZACION_CLIENTE <> 'SIN CATEGORIA'

AND EXISTS (

    SELECT 1

    FROM CLIENTE c

    JOIN TARJETA_CLIENTE tc
        ON c.numrun = tc.numrun

    WHERE
        TO_CHAR(
            c.numrun,
            'FM99G999G999',
            'NLS_NUMERIC_CHARACTERS='',.'''
        ) || '-' || LOWER(c.dvrun) = r.RUN_CLIENTE

        AND tc.cupo_compra >= 1000000
);

-- =====================================================
-- VERIFICACION DEL RESULTADO
-- =====================================================

SELECT
    RUN_CLIENTE,
    NOMBRE_CLIENTE,
    MONTO_COMPRAS_AVANCES,
    CATEGORIZACION_CLIENTE,
    PUNTOS

FROM RESUMEN_COMPRA_AVANCE_PUNTOS

ORDER BY NOMBRE_CLIENTE ASC;

-- =====================================================
-- FIN CASO 3
-- =====================================================

-- =====================================================
-- CONSULTA DE VERIFICACIÓN
-- =====================================================


SELECT
    CATEGORIZACION_CLIENTE,
    COUNT(*) AS CANTIDAD_CLIENTES,
    SUM(PUNTOS) AS TOTAL_PUNTOS
FROM RESUMEN_COMPRA_AVANCE_PUNTOS
GROUP BY CATEGORIZACION_CLIENTE
ORDER BY CATEGORIZACION_CLIENTE;

COMMIT;
