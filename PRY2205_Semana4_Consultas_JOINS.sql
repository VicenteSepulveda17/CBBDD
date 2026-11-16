-- ============================================================
-- PRY2205 - SEMANA 4
-- Actividad: Desarrollando JOINS en las tablas
-- Empresa: Conciertos Chile S.A.
-- Usuario: PRY2205_S4
-- ============================================================


-- ============================================================
-- CASO 1: LISTADO DE TRABAJADORES
-- Requisitos:
--   - Sueldo base entre $650.000 y $3.000.000.
--   - Mostrar nombre, RUT, tipo, ciudad y sueldo.
--   - Ordenar ciudad DESC y sueldo ASC.
-- ============================================================

SELECT
    UPPER(
        TRIM(t.NOMBRE || ' ' || t.APPATERNO || ' ' || t.APMATERNO)
    ) AS "Nombre Completo Trabajador",

    TO_CHAR(t.NUMRUT, 'FM99G999G999',
        'NLS_NUMERIC_CHARACTERS='',.''')
        || '-' || UPPER(t.DVRUT) AS "RUT Trabajador",

    NVL(UPPER(TRIM(tt.DESC_CATEGORIA)), 'SIN CATEGORIA')
        AS "Tipo Trabajador",

    UPPER(TRIM(cc.NOMBRE_CIUDAD)) AS "Ciudad Trabajador",

    TO_CHAR(
        ROUND(t.SUELDO_BASE),
        'FM$999G999G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) AS "Sueldo Base"

FROM TRABAJADOR t
JOIN TIPO_TRABAJADOR tt
    ON t.ID_CATEGORIA_T = tt.ID_CATEGORIA
JOIN COMUNA_CIUDAD cc
    ON t.ID_CIUDAD = cc.ID_CIUDAD

WHERE t.SUELDO_BASE BETWEEN 650000 AND 3000000

ORDER BY
    cc.NOMBRE_CIUDAD DESC,
    t.SUELDO_BASE ASC;


-- ============================================================
-- CASO 2: LISTADO DE CAJEROS
-- Requisitos:
--   - Considerar trabajadores con rol CAJERO.
--   - Mostrar cantidad de tickets, total vendido y comisión.
--   - Considerar grupos cuyo total vendido supere $50.000.
--   - Ordenar total vendido DESC.
-- ============================================================

SELECT
    TO_CHAR(t.NUMRUT, 'FM99G999G999',
        'NLS_NUMERIC_CHARACTERS='',.''')
        || '-' || UPPER(t.DVRUT) AS "RUT Trabajador",

    UPPER(
        TRIM(t.NOMBRE || ' ' || t.APPATERNO)
    ) AS "Nombre Trabajador",

    COUNT(DISTINCT tc.NRO_TICKET) AS "Total Tickets",

    TO_CHAR(
        ROUND(SUM(tc.MONTO_TICKET)),
        'FM$999G999G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) AS "Total Vendido",

    TO_CHAR(
        ROUND(SUM(NVL(ct.VALOR_COMISION, 0))),
        'FM$999G999G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) AS "Comision Total",

    UPPER(TRIM(tt.DESC_CATEGORIA)) AS "Tipo Trabajador",

    UPPER(TRIM(cc.NOMBRE_CIUDAD)) AS "Ciudad Trabajador"

FROM TRABAJADOR t
JOIN TIPO_TRABAJADOR tt
    ON t.ID_CATEGORIA_T = tt.ID_CATEGORIA
JOIN COMUNA_CIUDAD cc
    ON t.ID_CIUDAD = cc.ID_CIUDAD
JOIN TICKETS_CONCIERTO tc
    ON t.NUMRUT = tc.NUMRUT_T
LEFT JOIN COMISIONES_TICKET ct
    ON tc.NRO_TICKET = ct.NRO_TICKET

WHERE UPPER(TRIM(tt.DESC_CATEGORIA)) = 'CAJERO'

GROUP BY
    t.NUMRUT,
    t.DVRUT,
    t.NOMBRE,
    t.APPATERNO,
    tt.DESC_CATEGORIA,
    cc.NOMBRE_CIUDAD

HAVING SUM(tc.MONTO_TICKET) > 50000

ORDER BY
    SUM(tc.MONTO_TICKET) DESC;


-- ============================================================
-- CASO 3: LISTADO DE BONIFICACIONES
-- Requisitos:
--   - Calcular año de ingreso y antigüedad dinámicamente.
--   - Contar cargas familiares.
--   - Mostrar sistema de salud y AFP.
--   - Bono antigüedad: 10% hasta 10 años; 15% desde 11 años.
--     Se utiliza la tabla BONO_ANTIGUEDAD y sus rangos.
--   - Bono adicional FONASA: 1% del sueldo base.
--   - Considerar estado civil sin fecha de término o con fecha
--     de término posterior a la fecha de ejecución.
--   - Ordenar por RUT ASC.
-- ============================================================

SELECT
    TO_CHAR(t.NUMRUT, 'FM99G999G999',
        'NLS_NUMERIC_CHARACTERS='',.''')
        || '-' || UPPER(t.DVRUT) AS "RUT Trabajador",

    UPPER(
        TRIM(t.NOMBRE || ' ' || t.APPATERNO || ' ' || t.APMATERNO)
    ) AS "Trabajador Nombre",

    TO_CHAR(t.FECING, 'YYYY') AS "Anio Ingreso",

    TRUNC(MONTHS_BETWEEN(SYSDATE, t.FECING) / 12)
        AS "Anio Antiguedad",

    COUNT(DISTINCT af.NUMRUT_CARGA) AS "Num Cargas Familiares",

    UPPER(NVL(TRIM(i.NOMBRE_ISAPRE), 'SIN INFORMACION'))
        AS "Sistema Salud",

    TO_CHAR(
        ROUND(t.SUELDO_BASE),
        'FM$999G999G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) AS "Sueldo Base",

    TO_CHAR(
        ROUND(
            CASE
                WHEN UPPER(TRIM(i.NOMBRE_ISAPRE)) LIKE '%FONASA%'
                THEN t.SUELDO_BASE * 0.01
                ELSE 0
            END
        ),
        'FM$999G999G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) AS "Bono Fonasa",

    TO_CHAR(
    ROUND(t.SUELDO_BASE * NVL(ba.PORCENTAJE, 0)),
    'FM$999G999G999G999',
    'NLS_NUMERIC_CHARACTERS='',.'''
) AS "Bono Antiguedad",

    UPPER(NVL(TRIM(a.NOMBRE_AFP), 'SIN INFORMACION'))
        AS "Nombre AFP",

    UPPER(TRIM(ec.DESC_ESTCIVIL)) AS "Estado Civil"

FROM TRABAJADOR t
JOIN ISAPRE i
    ON t.COD_ISAPRE = i.COD_ISAPRE
JOIN AFP a
    ON t.COD_AFP = a.COD_AFP
LEFT JOIN ASIGNACION_FAMILIAR af
    ON t.NUMRUT = af.NUMRUT_T
JOIN EST_CIVIL e
    ON t.NUMRUT = e.NUMRUT_T
JOIN ESTADO_CIVIL ec
    ON e.ID_ESTCIVIL_EST = ec.ID_ESTCIVIL
LEFT JOIN BONO_ANTIGUEDAD ba
    ON TRUNC(MONTHS_BETWEEN(SYSDATE, t.FECING) / 12)
       BETWEEN ba.LIMITE_INFERIOR AND ba.LIMITE_SUPERIOR

WHERE e.FECTER_ESTCIVIL IS NULL
   OR e.FECTER_ESTCIVIL > SYSDATE

GROUP BY
    t.NUMRUT,
    t.DVRUT,
    t.NOMBRE,
    t.APPATERNO,
    t.APMATERNO,
    t.FECING,
    i.NOMBRE_ISAPRE,
    t.SUELDO_BASE,
    ba.PORCENTAJE,
    a.NOMBRE_AFP,
    ec.DESC_ESTCIVIL

ORDER BY
    t.NUMRUT ASC;


-- ============================================================
-- FIN DEL SCRIPT
-- ============================================================




