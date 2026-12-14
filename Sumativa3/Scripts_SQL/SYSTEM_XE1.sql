-- =====================================================================
-- SCRIPT 1 DE 3: USUARIOS, ROLES Y PRIVILEGIOS
-- Ejecutar conectado como SYS en el servicio XEPDB1.
-- Ejecutar una sola vez. Si los usuarios/roles ya existen, no repetir
-- los CREATE USER / CREATE ROLE; revisar y ejecutar solo los GRANT
-- que falten. Reemplaza las claves si tu docente indicó otras.
-- =====================================================================

ALTER USER PRY2205_USER1
IDENTIFIED BY "User1.2026"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON USERS;

ALTER USER PRY2205_USER2
IDENTIFIED BY "User2.2026"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON USERS;

GRANT CREATE SESSION TO PRY2205_USER1;
GRANT CREATE SESSION TO PRY2205_USER2;

SELECT
    USERNAME,
    ACCOUNT_STATUS,
    DEFAULT_TABLESPACE,
    TEMPORARY_TABLESPACE
FROM DBA_USERS
WHERE USERNAME IN (
    'PRY2205_USER1',
    'PRY2205_USER2'
)
ORDER BY USERNAME;


-- ==========================================
-- CASO 1: CREACION DE ROLES
-- EJECUTAR COMO SYS EN XEPDB1
-- ==========================================

-- Crear roles solicitados
CREATE ROLE PRY2205_ROL_D;

CREATE ROLE PRY2205_ROL_P;


-- ==========================================
-- PRIVILEGIOS PARA PRY2205_USER1
-- ==========================================

-- Privilegios agrupados en su rol
GRANT CREATE TABLE,
      CREATE VIEW,
      CREATE SYNONYM
TO PRY2205_ROL_D;

-- Permisos necesarios para sus tareas
GRANT CREATE TABLE,
      CREATE VIEW,
      CREATE SYNONYM,
      CREATE PUBLIC SYNONYM
TO PRY2205_USER1;

-- Asignar rol
GRANT PRY2205_ROL_D TO PRY2205_USER1;


-- ==========================================
-- PRIVILEGIOS PARA PRY2205_USER2
-- ==========================================

-- Privilegios agrupados en su rol
GRANT CREATE TABLE,
      CREATE SEQUENCE,
      CREATE PROCEDURE,
      CREATE ROLE
TO PRY2205_ROL_P;

-- Permisos necesarios para desarrollar el Caso 2
GRANT CREATE TABLE,
      CREATE SEQUENCE,
      CREATE PROCEDURE,
      CREATE ROLE
TO PRY2205_USER2;

SELECT
    GRANTEE,
    GRANTED_ROLE
FROM DBA_ROLE_PRIVS
WHERE GRANTEE IN (
    'PRY2205_USER1',
    'PRY2205_USER2'
)
ORDER BY GRANTEE;


SELECT
    GRANTEE,
    PRIVILEGE
FROM DBA_SYS_PRIVS
WHERE GRANTEE IN (
    'PRY2205_USER1',
    'PRY2205_USER2'
)
ORDER BY GRANTEE, PRIVILEGE;

GRANT PRY2205_ROL_P TO PRY2205_USER2;

SELECT
    GRANTEE,
    GRANTED_ROLE
FROM DBA_ROLE_PRIVS
WHERE GRANTEE IN (
    'PRY2205_USER1',
    'PRY2205_USER2'
)
ORDER BY GRANTEE;

SELECT
    GRANTEE AS ROL,
    PRIVILEGE
FROM DBA_SYS_PRIVS
WHERE GRANTEE IN (
    'PRY2205_ROL_D',
    'PRY2205_ROL_P'
)
ORDER BY GRANTEE, PRIVILEGE;

-- Retirar CREATE TABLE de USER2
REVOKE CREATE TABLE FROM PRY2205_ROL_P;

REVOKE CREATE TABLE FROM PRY2205_USER2;

SELECT
    GRANTEE AS ROL,
    PRIVILEGE
FROM DBA_SYS_PRIVS
WHERE GRANTEE IN (
    'PRY2205_ROL_D',
    'PRY2205_ROL_P'
)
ORDER BY GRANTEE, PRIVILEGE;

GRANT CREATE SYNONYM TO PRY2205_USER2;


SELECT
    SYNONYM_NAME,
    TABLE_OWNER,
    TABLE_NAME
FROM DBA_SYNONYMS
WHERE OWNER = 'PUBLIC'
AND SYNONYM_NAME IN (
    'S_ALUMNO',
    'S_PRESTAMO',
    'S_CARRERA',
    'S_EJEMPLAR',
    'S_LIBRO',
    'S_REBAJA_MULTA',
    'S_VALOR_MULTA_PRESTAMO'
)
ORDER BY SYNONYM_NAME;

