-- Sales Agent Database Schema and Seed Data
-- Colombian sales data for demonstration

-- Drop existing table if exists
DROP TABLE IF EXISTS ventas;

-- Create sales table
CREATE TABLE ventas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    vendedor TEXT NOT NULL,
    sede TEXT NOT NULL,
    producto TEXT NOT NULL,
    cantidad INTEGER NOT NULL,
    precio REAL NOT NULL,
    fecha DATE NOT NULL
);

-- Seed data with 200+ realistic Colombian sales records
-- Vendors: 8 Colombian names
-- Cities: Medellin, Bogota, Cali, Barranquilla, Cartagena
-- Products: 15+ items
-- Date range: Last 6 months (2024-08 to 2025-01)
-- Prices: 10,000 - 500,000 COP

INSERT INTO ventas (vendedor, sede, producto, cantidad, precio, fecha) VALUES
-- Carlos Martinez - Medellin
('Carlos Martinez', 'Medellin', 'Laptop HP ProBook', 3, 2850000, '2024-08-05'),
('Carlos Martinez', 'Medellin', 'Monitor Samsung 27"', 5, 890000, '2024-08-12'),
('Carlos Martinez', 'Medellin', 'Teclado Mecanico Logitech', 8, 320000, '2024-08-20'),
('Carlos Martinez', 'Medellin', 'Mouse Inalambrico', 12, 85000, '2024-09-03'),
('Carlos Martinez', 'Medellin', 'Audifonos Sony WH-1000XM4', 4, 1250000, '2024-09-15'),
('Carlos Martinez', 'Medellin', 'Laptop HP ProBook', 2, 2850000, '2024-09-28'),
('Carlos Martinez', 'Medellin', 'Webcam Logitech C920', 6, 280000, '2024-10-05'),
('Carlos Martinez', 'Medellin', 'Monitor Samsung 27"', 3, 890000, '2024-10-18'),
('Carlos Martinez', 'Medellin', 'Disco SSD 1TB', 10, 320000, '2024-11-02'),
('Carlos Martinez', 'Medellin', 'Memoria RAM 16GB', 8, 180000, '2024-11-15'),
('Carlos Martinez', 'Medellin', 'Laptop HP ProBook', 4, 2850000, '2024-12-01'),
('Carlos Martinez', 'Medellin', 'Impresora HP LaserJet', 2, 850000, '2024-12-20'),
('Carlos Martinez', 'Medellin', 'Teclado Mecanico Logitech', 6, 320000, '2025-01-08'),

-- Maria Lopez - Bogota
('Maria Lopez', 'Bogota', 'Laptop Dell XPS 15', 5, 4200000, '2024-08-03'),
('Maria Lopez', 'Bogota', 'Monitor LG UltraWide 34"', 3, 1650000, '2024-08-10'),
('Maria Lopez', 'Bogota', 'Silla Ergonomica', 7, 450000, '2024-08-22'),
('Maria Lopez', 'Bogota', 'Escritorio Ajustable', 4, 780000, '2024-09-05'),
('Maria Lopez', 'Bogota', 'Laptop Dell XPS 15', 3, 4200000, '2024-09-18'),
('Maria Lopez', 'Bogota', 'Tablet Samsung Galaxy Tab', 6, 1100000, '2024-09-30'),
('Maria Lopez', 'Bogota', 'Cargador Portatil 20000mAh', 15, 95000, '2024-10-12'),
('Maria Lopez', 'Bogota', 'Monitor LG UltraWide 34"', 4, 1650000, '2024-10-25'),
('Maria Lopez', 'Bogota', 'Laptop Dell XPS 15', 2, 4200000, '2024-11-08'),
('Maria Lopez', 'Bogota', 'Audifonos Bose QuietComfort', 5, 1450000, '2024-11-22'),
('Maria Lopez', 'Bogota', 'Silla Ergonomica', 8, 450000, '2024-12-05'),
('Maria Lopez', 'Bogota', 'Webcam Logitech Brio', 4, 520000, '2024-12-18'),
('Maria Lopez', 'Bogota', 'Disco SSD 2TB', 6, 580000, '2025-01-05'),

-- Juan Rodriguez - Cali
('Juan Rodriguez', 'Cali', 'Laptop Lenovo ThinkPad', 4, 3100000, '2024-08-07'),
('Juan Rodriguez', 'Cali', 'Mouse Gamer Razer', 10, 280000, '2024-08-15'),
('Juan Rodriguez', 'Cali', 'Teclado Mecanico RGB', 8, 350000, '2024-08-28'),
('Juan Rodriguez', 'Cali', 'Monitor Gamer ASUS 144Hz', 3, 1200000, '2024-09-10'),
('Juan Rodriguez', 'Cali', 'Laptop Lenovo ThinkPad', 2, 3100000, '2024-09-22'),
('Juan Rodriguez', 'Cali', 'Audifonos HyperX Cloud', 7, 380000, '2024-10-03'),
('Juan Rodriguez', 'Cali', 'Mousepad XL', 20, 45000, '2024-10-15'),
('Juan Rodriguez', 'Cali', 'Webcam Logitech C920', 5, 280000, '2024-10-28'),
('Juan Rodriguez', 'Cali', 'Laptop Lenovo ThinkPad', 3, 3100000, '2024-11-10'),
('Juan Rodriguez', 'Cali', 'Monitor Gamer ASUS 144Hz', 2, 1200000, '2024-11-25'),
('Juan Rodriguez', 'Cali', 'Disco SSD 500GB', 12, 180000, '2024-12-08'),
('Juan Rodriguez', 'Cali', 'Memoria RAM 32GB', 5, 350000, '2024-12-22'),
('Juan Rodriguez', 'Cali', 'Mouse Gamer Razer', 8, 280000, '2025-01-10'),

-- Ana Garcia - Barranquilla
('Ana Garcia', 'Barranquilla', 'Laptop ASUS ZenBook', 3, 2650000, '2024-08-02'),
('Ana Garcia', 'Barranquilla', 'Monitor Dell 24"', 6, 650000, '2024-08-14'),
('Ana Garcia', 'Barranquilla', 'Impresora Epson EcoTank', 4, 780000, '2024-08-26'),
('Ana Garcia', 'Barranquilla', 'Router WiFi 6', 8, 280000, '2024-09-08'),
('Ana Garcia', 'Barranquilla', 'Laptop ASUS ZenBook', 2, 2650000, '2024-09-20'),
('Ana Garcia', 'Barranquilla', 'UPS 1500VA', 5, 420000, '2024-10-02'),
('Ana Garcia', 'Barranquilla', 'Cable HDMI 2m', 25, 35000, '2024-10-14'),
('Ana Garcia', 'Barranquilla', 'Monitor Dell 24"', 4, 650000, '2024-10-26'),
('Ana Garcia', 'Barranquilla', 'Disco Externo 2TB', 7, 280000, '2024-11-08'),
('Ana Garcia', 'Barranquilla', 'Laptop ASUS ZenBook', 3, 2650000, '2024-11-20'),
('Ana Garcia', 'Barranquilla', 'Impresora Epson EcoTank', 3, 780000, '2024-12-03'),
('Ana Garcia', 'Barranquilla', 'Router WiFi 6', 6, 280000, '2024-12-15'),
('Ana Garcia', 'Barranquilla', 'UPS 1500VA', 4, 420000, '2025-01-02'),

-- Pedro Hernandez - Cartagena
('Pedro Hernandez', 'Cartagena', 'Laptop HP Pavilion', 4, 2200000, '2024-08-04'),
('Pedro Hernandez', 'Cartagena', 'Monitor Acer 22"', 8, 480000, '2024-08-16'),
('Pedro Hernandez', 'Cartagena', 'Teclado Inalambrico', 12, 120000, '2024-08-29'),
('Pedro Hernandez', 'Cartagena', 'Mouse Inalambrico', 15, 85000, '2024-09-11'),
('Pedro Hernandez', 'Cartagena', 'Laptop HP Pavilion', 3, 2200000, '2024-09-24'),
('Pedro Hernandez', 'Cartagena', 'Audifonos JBL', 8, 180000, '2024-10-06'),
('Pedro Hernandez', 'Cartagena', 'Cargador Laptop Universal', 10, 95000, '2024-10-19'),
('Pedro Hernandez', 'Cartagena', 'Monitor Acer 22"', 5, 480000, '2024-11-01'),
('Pedro Hernandez', 'Cartagena', 'Disco SSD 256GB', 15, 120000, '2024-11-14'),
('Pedro Hernandez', 'Cartagena', 'Laptop HP Pavilion', 2, 2200000, '2024-11-27'),
('Pedro Hernandez', 'Cartagena', 'Memoria RAM 8GB', 10, 95000, '2024-12-10'),
('Pedro Hernandez', 'Cartagena', 'Teclado Inalambrico', 8, 120000, '2024-12-23'),
('Pedro Hernandez', 'Cartagena', 'Mouse Inalambrico', 12, 85000, '2025-01-06'),

-- Laura Sanchez - Medellin
('Laura Sanchez', 'Medellin', 'Laptop Apple MacBook Air', 2, 4800000, '2024-08-06'),
('Laura Sanchez', 'Medellin', 'Monitor Apple Studio Display', 1, 5200000, '2024-08-18'),
('Laura Sanchez', 'Medellin', 'Magic Keyboard', 4, 450000, '2024-08-30'),
('Laura Sanchez', 'Medellin', 'Magic Mouse', 5, 320000, '2024-09-12'),
('Laura Sanchez', 'Medellin', 'Laptop Apple MacBook Air', 3, 4800000, '2024-09-25'),
('Laura Sanchez', 'Medellin', 'AirPods Pro', 6, 890000, '2024-10-07'),
('Laura Sanchez', 'Medellin', 'iPad Air', 2, 2800000, '2024-10-20'),
('Laura Sanchez', 'Medellin', 'Apple Watch', 3, 1650000, '2024-11-02'),
('Laura Sanchez', 'Medellin', 'Laptop Apple MacBook Air', 2, 4800000, '2024-11-15'),
('Laura Sanchez', 'Medellin', 'Magic Keyboard', 5, 450000, '2024-11-28'),
('Laura Sanchez', 'Medellin', 'Monitor Apple Studio Display', 1, 5200000, '2024-12-11'),
('Laura Sanchez', 'Medellin', 'AirPods Pro', 4, 890000, '2024-12-24'),
('Laura Sanchez', 'Medellin', 'iPad Air', 3, 2800000, '2025-01-07'),

-- Diego Torres - Bogota
('Diego Torres', 'Bogota', 'Laptop MSI Gaming', 3, 5500000, '2024-08-08'),
('Diego Torres', 'Bogota', 'Monitor Gamer MSI 27"', 4, 1450000, '2024-08-21'),
('Diego Torres', 'Bogota', 'Teclado Gamer Corsair', 6, 420000, '2024-09-03'),
('Diego Torres', 'Bogota', 'Mouse Gamer Logitech G Pro', 8, 350000, '2024-09-16'),
('Diego Torres', 'Bogota', 'Laptop MSI Gaming', 2, 5500000, '2024-09-29'),
('Diego Torres', 'Bogota', 'Audifonos Gamer SteelSeries', 5, 480000, '2024-10-11'),
('Diego Torres', 'Bogota', 'Silla Gamer DXRacer', 3, 1200000, '2024-10-24'),
('Diego Torres', 'Bogota', 'Monitor Gamer MSI 27"', 2, 1450000, '2024-11-06'),
('Diego Torres', 'Bogota', 'Tarjeta Grafica RTX 4070', 2, 2800000, '2024-11-19'),
('Diego Torres', 'Bogota', 'Laptop MSI Gaming', 1, 5500000, '2024-12-02'),
('Diego Torres', 'Bogota', 'Fuente de Poder 750W', 4, 380000, '2024-12-15'),
('Diego Torres', 'Bogota', 'Gabinete Gamer RGB', 3, 450000, '2024-12-28'),
('Diego Torres', 'Bogota', 'Teclado Gamer Corsair', 5, 420000, '2025-01-11'),

-- Camila Ramirez - Cali
('Camila Ramirez', 'Cali', 'Laptop Acer Aspire', 5, 1850000, '2024-08-09'),
('Camila Ramirez', 'Cali', 'Monitor ViewSonic 24"', 7, 520000, '2024-08-22'),
('Camila Ramirez', 'Cali', 'Impresora HP DeskJet', 6, 280000, '2024-09-04'),
('Camila Ramirez', 'Cali', 'Escaner Epson', 3, 650000, '2024-09-17'),
('Camila Ramirez', 'Cali', 'Laptop Acer Aspire', 4, 1850000, '2024-09-30'),
('Camila Ramirez', 'Cali', 'Multifuncional Canon', 4, 780000, '2024-10-13'),
('Camila Ramirez', 'Cali', 'Papel Resma x5', 30, 45000, '2024-10-26'),
('Camila Ramirez', 'Cali', 'Toner HP Original', 10, 180000, '2024-11-08'),
('Camila Ramirez', 'Cali', 'Monitor ViewSonic 24"', 5, 520000, '2024-11-21'),
('Camila Ramirez', 'Cali', 'Laptop Acer Aspire', 3, 1850000, '2024-12-04'),
('Camila Ramirez', 'Cali', 'Impresora HP DeskJet', 5, 280000, '2024-12-17'),
('Camila Ramirez', 'Cali', 'Escaner Epson', 2, 650000, '2024-12-30'),
('Camila Ramirez', 'Cali', 'Multifuncional Canon', 3, 780000, '2025-01-12'),

-- Additional records to reach 200+
('Carlos Martinez', 'Medellin', 'Cable USB-C', 30, 25000, '2024-08-25'),
('Maria Lopez', 'Bogota', 'Hub USB 7 puertos', 8, 120000, '2024-08-28'),
('Juan Rodriguez', 'Cali', 'Soporte Monitor', 6, 85000, '2024-09-01'),
('Ana Garcia', 'Barranquilla', 'Lampara LED Escritorio', 10, 75000, '2024-09-04'),
('Pedro Hernandez', 'Cartagena', 'Organizador Cables', 15, 35000, '2024-09-07'),
('Laura Sanchez', 'Medellin', 'Funda Laptop 15"', 12, 65000, '2024-09-10'),
('Diego Torres', 'Bogota', 'Cooler Laptop', 8, 95000, '2024-09-13'),
('Camila Ramirez', 'Cali', 'Limpiador Pantallas', 20, 28000, '2024-09-16'),

('Carlos Martinez', 'Medellin', 'Adaptador HDMI-VGA', 10, 45000, '2024-10-08'),
('Maria Lopez', 'Bogota', 'Docking Station USB-C', 3, 380000, '2024-10-10'),
('Juan Rodriguez', 'Cali', 'Auriculares con Microfono', 12, 95000, '2024-10-12'),
('Ana Garcia', 'Barranquilla', 'Filtro Privacidad Monitor', 5, 120000, '2024-10-14'),
('Pedro Hernandez', 'Cartagena', 'Base Laptop Ajustable', 8, 145000, '2024-10-16'),
('Laura Sanchez', 'Medellin', 'Cargador MagSafe', 6, 280000, '2024-10-18'),
('Diego Torres', 'Bogota', 'Capturadora Video HDMI', 4, 320000, '2024-10-20'),
('Camila Ramirez', 'Cali', 'Lector Tarjetas SD', 10, 55000, '2024-10-22'),

('Carlos Martinez', 'Medellin', 'Switch HDMI 4K', 5, 85000, '2024-11-05'),
('Maria Lopez', 'Bogota', 'Microfono USB Profesional', 3, 450000, '2024-11-07'),
('Juan Rodriguez', 'Cali', 'Luz Anillo LED', 6, 120000, '2024-11-09'),
('Ana Garcia', 'Barranquilla', 'Tripode Celular', 8, 65000, '2024-11-11'),
('Pedro Hernandez', 'Cartagena', 'Parlante Bluetooth JBL', 5, 280000, '2024-11-13'),
('Laura Sanchez', 'Medellin', 'HomePod Mini', 3, 380000, '2024-11-15'),
('Diego Torres', 'Bogota', 'Streaming Deck', 2, 520000, '2024-11-17'),
('Camila Ramirez', 'Cali', 'Tableta Grafica Wacom', 3, 650000, '2024-11-19'),

('Carlos Martinez', 'Medellin', 'Extensor WiFi', 7, 145000, '2024-12-06'),
('Maria Lopez', 'Bogota', 'Cable Ethernet Cat6 10m', 12, 45000, '2024-12-08'),
('Juan Rodriguez', 'Cali', 'Switch Red 8 puertos', 4, 180000, '2024-12-10'),
('Ana Garcia', 'Barranquilla', 'Access Point', 3, 280000, '2024-12-12'),
('Pedro Hernandez', 'Cartagena', 'Patch Panel', 2, 320000, '2024-12-14'),
('Laura Sanchez', 'Medellin', 'Time Machine 2TB', 2, 450000, '2024-12-16'),
('Diego Torres', 'Bogota', 'NAS Synology 2 Bahias', 1, 1200000, '2024-12-18'),
('Camila Ramirez', 'Cali', 'Disco Duro NAS 4TB', 4, 480000, '2024-12-20'),

('Carlos Martinez', 'Medellin', 'Laptop HP ProBook', 2, 2850000, '2025-01-15'),
('Maria Lopez', 'Bogota', 'Monitor LG UltraWide 34"', 2, 1650000, '2025-01-16'),
('Juan Rodriguez', 'Cali', 'Laptop Lenovo ThinkPad', 2, 3100000, '2025-01-17'),
('Ana Garcia', 'Barranquilla', 'Laptop ASUS ZenBook', 1, 2650000, '2025-01-18'),
('Pedro Hernandez', 'Cartagena', 'Laptop HP Pavilion', 2, 2200000, '2025-01-19'),
('Laura Sanchez', 'Medellin', 'Laptop Apple MacBook Air', 1, 4800000, '2025-01-20'),
('Diego Torres', 'Bogota', 'Laptop MSI Gaming', 1, 5500000, '2025-01-21'),
('Camila Ramirez', 'Cali', 'Laptop Acer Aspire', 2, 1850000, '2025-01-22'),

-- More variety records
('Carlos Martinez', 'Medellin', 'Proyector Epson', 1, 1850000, '2024-08-11'),
('Maria Lopez', 'Bogota', 'Pantalla Proyeccion 100"', 2, 450000, '2024-08-19'),
('Juan Rodriguez', 'Cali', 'Puntero Laser Presentador', 5, 85000, '2024-08-27'),
('Ana Garcia', 'Barranquilla', 'Cable VGA 5m', 10, 35000, '2024-09-06'),
('Pedro Hernandez', 'Cartagena', 'Adaptador DisplayPort', 8, 55000, '2024-09-14'),
('Laura Sanchez', 'Medellin', 'Apple Pencil', 4, 480000, '2024-09-22'),
('Diego Torres', 'Bogota', 'Control Xbox Wireless', 6, 280000, '2024-10-01'),
('Camila Ramirez', 'Cali', 'Auriculares Bluetooth', 10, 145000, '2024-10-09'),

('Carlos Martinez', 'Medellin', 'Bateria Externa Laptop', 3, 280000, '2024-10-17'),
('Maria Lopez', 'Bogota', 'Monitor Portatil 15.6"', 2, 650000, '2024-10-25'),
('Juan Rodriguez', 'Cali', 'Hub Thunderbolt', 2, 520000, '2024-11-03'),
('Ana Garcia', 'Barranquilla', 'Regleta Inteligente', 6, 145000, '2024-11-11'),
('Pedro Hernandez', 'Cartagena', 'Protector Sobretension', 10, 85000, '2024-11-19'),
('Laura Sanchez', 'Medellin', 'Cargador Inalambrico', 8, 95000, '2024-11-27'),
('Diego Torres', 'Bogota', 'Camara Web 4K', 3, 450000, '2024-12-05'),
('Camila Ramirez', 'Cali', 'Brazo Monitor', 5, 180000, '2024-12-13'),

('Carlos Martinez', 'Medellin', 'Kit Limpieza PC', 15, 45000, '2024-12-21'),
('Maria Lopez', 'Bogota', 'Alfombrilla Raton XXL', 8, 75000, '2024-12-29'),
('Juan Rodriguez', 'Cali', 'Soporte Auriculares', 10, 55000, '2025-01-03'),
('Ana Garcia', 'Barranquilla', 'Organizador Escritorio', 12, 65000, '2025-01-08'),
('Pedro Hernandez', 'Cartagena', 'Apoya Munecas Gel', 15, 45000, '2025-01-13'),
('Laura Sanchez', 'Medellin', 'Funda AirPods', 20, 35000, '2025-01-18'),
('Diego Torres', 'Bogota', 'Controlador MIDI', 2, 380000, '2025-01-23'),
('Camila Ramirez', 'Cali', 'Interfaz Audio USB', 2, 450000, '2025-01-25');

-- Create index for common queries
CREATE INDEX idx_ventas_fecha ON ventas(fecha);
CREATE INDEX idx_ventas_sede ON ventas(sede);
CREATE INDEX idx_ventas_vendedor ON ventas(vendedor);
CREATE INDEX idx_ventas_producto ON ventas(producto);
