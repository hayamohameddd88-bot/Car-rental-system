-- =====================================================================
-- RentCar seed data
-- Run AFTER schema.sql.  Mirrors the dealerships and cars that
-- carpage.html uses, so the frontend displays consistent data.
-- =====================================================================

USE RentCarDB;
GO

-- Reset (safe to re-run)
DELETE FROM Payment;
DELETE FROM Rental;
DELETE FROM Delivery;
DELETE FROM Driver;
DELETE FROM Car;
DELETE FROM Dealership;
DELETE FROM Customer;
GO

-- ---------------------------------------------------------------------
-- Dealerships  (explicit IDs 1000..1009 — matches carpage.html)
-- ---------------------------------------------------------------------
SET IDENTITY_INSERT Dealership ON;
INSERT INTO Dealership (DealershipID, Name, Location, Phone) VALUES
(1000, 'Ghabbour Auto Group',                'Cairo',      '0223456789'),
(1001, 'Egyptian International Motors',      'Cairo',      '0229876543'),
(1002, 'Al Mansour Automotive',              'Nasr City',  '0221112233'),
(1003, 'Ezz Elarab Automotive Group',        'Giza',       '0233334444'),
(1004, 'Egyptian Automotive & Trading Co.',  'Cairo',      '0225556666'),
(1005, 'Abou Ghaly Motors',                  'Heliopolis', '0226677777'),
(1006, 'ELTarek Automotive',                 'Alexandria', '0345678901'),
(1007, 'Kasrawy Group',                      'Cairo',      '0228889999'),
(1008, 'Abaza Auto Trade',                   'Cairo',      '0229990000'),
(1009, 'SMG Engineering Automotive',         'Cairo',      '0221234567');
SET IDENTITY_INSERT Dealership OFF;
GO

-- ---------------------------------------------------------------------
-- Cars  (PricePerDay ≈ PricePerMonth / 30)
-- ---------------------------------------------------------------------
INSERT INTO Car (DealershipID, Brand, Model, Year, PricePerDay, PricePerMonth, Status, ImageURL) VALUES
(1000, 'Hyundai',    'Elantra',         2026,  4333.33,  130000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=hyundai&modelFamily=elantra&angle=10'),
(1000, 'Hyundai',    'Accent',          2012,  1500.00,   45000.00, 'Reserved',  'https://cdn.imagin.studio/getimage?customer=img&make=hyundai&modelFamily=accent&angle=10'),
(1000, 'Hyundai',    'Verna',           2010,  1333.33,   40000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=hyundai&modelFamily=verna&angle=10'),
(1000, 'Mazda',      '3',               2016,  3000.00,   90000.00, 'Rented',    'https://cdn.imagin.studio/getimage?customer=img&make=mazda&modelFamily=3&angle=10'),
(1000, 'Chery',      'Tiggo 7',         2015,  2500.00,   75000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=chery&modelFamily=tiggo7&angle=10'),

(1001, 'Renault',    'Megane',          2013,  2666.67,   80000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=renault&modelFamily=megane&angle=10'),
(1001, 'Renault',    'Logan',           2014,  2333.33,   70000.00, 'Reserved',  'https://cdn.imagin.studio/getimage?customer=img&make=renault&modelFamily=logan&angle=10'),
(1001, 'Kia',        'Sportage',        2017,  5000.00,  150000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=kia&modelFamily=sportage&angle=10'),
(1001, 'Kia',        'Cerato',          2015,  3166.67,   95000.00, 'Rented',    'https://cdn.imagin.studio/getimage?customer=img&make=kia&modelFamily=cerato&angle=10'),
(1001, 'Kia',        'Rio',             2011,  2000.00,   60000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=kia&modelFamily=rio&angle=10'),

(1002, 'Chevrolet',  'Optra',           2014,  2333.33,   70000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=chevrolet&modelFamily=optra&angle=10'),
(1002, 'Chevrolet',  'Aveo',            2012,  2000.00,   60000.00, 'Reserved',  'https://cdn.imagin.studio/getimage?customer=img&make=chevrolet&modelFamily=aveo&angle=10'),
(1002, 'Chevrolet',  'Malibu',          2016,  3666.67,  110000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=chevrolet&modelFamily=malibu&angle=10'),
(1002, 'Opel',       'Astra',           2015,  3166.67,   95000.00, 'Rented',    'https://cdn.imagin.studio/getimage?customer=img&make=opel&modelFamily=astra&angle=10'),
(1002, 'MG',         'ZS',              2017,  2666.67,   80000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=mg&modelFamily=zs&angle=10'),

(1003, 'Volvo',      'XC40',            2016,  4666.67,  140000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=volvo&modelFamily=xc40&angle=10'),
(1003, 'Jeep',       'Grand Cherokee',  2016, 10000.00,  300000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=jeep&modelFamily=grandcherokee&angle=10'),
(1003, 'Alfa Romeo', 'Giulia',          2014,  6666.67,  200000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=alfaromeo&modelFamily=giulia&angle=10'),

(1004, 'Volkswagen', 'Jetta',           2015,  3166.67,   95000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=volkswagen&modelFamily=jetta&angle=10'),
(1004, 'Audi',       'Q5',              2015,  6000.00,  180000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=audi&modelFamily=q5&angle=10'),

(1005, 'Jeep',       'Wrangler',        2012,  6666.67,  200000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=jeep&modelFamily=wrangler&angle=10'),
(1005, 'Chrysler',   '300',             2014,  7333.33,  220000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=chrysler&modelFamily=300&angle=10'),
(1005, 'Honda',      'Civic',           2012,  2833.33,   85000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=honda&modelFamily=civic&angle=10'),

(1006, 'Peugeot',    '3008',            2015,  4000.00,  120000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=peugeot&modelFamily=3008&angle=10'),
(1006, 'Skoda',      'Octavia',         2016,  3666.67,  110000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=skoda&modelFamily=octavia&angle=10'),

(1007, 'Nissan',     'Sunny',           2011,  1666.67,   50000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=nissan&modelFamily=sunny&angle=10'),
(1007, 'Citroen',    'C3',              2011,  2166.67,   65000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=citroen&modelFamily=c3&angle=10'),

(1008, 'Mercedes',   'C-Class',         2013,  8333.33,  250000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=mercedes&modelFamily=cclass&angle=10'),

(1009, 'Porsche',    'Cayenne',         2014, 20000.00,  600000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=porsche&modelFamily=cayenne&angle=10'),
(1009, 'Mercedes',   'GLC',             2015,  9333.33,  280000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=mercedes&modelFamily=glc&angle=10'),
(1009, 'Porsche',    'Panamera',        2015, 23333.33,  700000.00, 'Available', 'https://cdn.imagin.studio/getimage?customer=img&make=porsche&modelFamily=panamera&angle=10');
GO

PRINT 'RentCar seed data inserted.';

SELECT 'Dealerships:' AS Info, COUNT(*) AS Count FROM Dealership
UNION ALL
SELECT 'Cars:',                 COUNT(*) FROM Car;
