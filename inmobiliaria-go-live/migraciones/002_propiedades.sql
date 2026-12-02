CREATE TABLE propiedades (
    id             SERIAL PRIMARY KEY,
    titulo         VARCHAR(100) NOT NULL,
    tipo           VARCHAR(40)  NOT NULL,
    ciudad         VARCHAR(60)  NOT NULL,
    precio         NUMERIC(14,2) NOT NULL,
    estado         VARCHAR(30)  NOT NULL DEFAULT 'disponible',
    fecha_registro DATE         NOT NULL
);

INSERT INTO propiedades (titulo, tipo, ciudad, precio, estado, fecha_registro) VALUES
    ('Apartamento Mirador del Parque', 'Apartamento', 'Bogota', 385000000.00, 'disponible', '2026-01-12'),
    ('Casa Campestre Los Pinos', 'Casa', 'Chia', 720000000.00, 'disponible', '2026-01-25'),
    ('Local Comercial Centro Plaza', 'Local', 'Medellin', 510000000.00, 'reservado', '2026-02-04'),
    ('Oficina Ejecutiva Torre Norte', 'Oficina', 'Bogota', 430000000.00, 'disponible', '2026-02-18'),
    ('Apartaestudio Zona Universitaria', 'Apartaestudio', 'Cali', 215000000.00, 'disponible', '2026-03-01');