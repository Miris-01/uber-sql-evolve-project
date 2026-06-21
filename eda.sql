--== LANZAMOS ALGUNAS CONSULTAS PARA CONOCER LA BASE DE DATOS CON LA QUE VAMOS A TRABAJAR

select * from drivers; --1 es true, 0 es false. Hay bastantes inactivos
select * from payments; --cuidado, hay pagos que son diferentes a success
select * from riders; -- en total_trips hay valores en 0. Comparar con los viajes cuyo pago ha sido devuelto o ha fallado.
select * from users limit 500; -- lo mas importante es is_driver. Ver si se corresponde el true de is_driver con el count() de drivers en activo
select * from trips limit 500; -- lo limitamos para que no pete. Cuidado con la columna status (cancelled, in_progress, completed)
select * from reviews limit 500; --las reviews null simplemente no las han dejado. Relacion entre comment y rating.
select * from cancellations limit 500; --cancelan riders y drivers. 

--Vamos a ver cuantos registros componen nuestras tablas

select COUNT(*) from drivers; -- 400 conductores
select COUNT(*) from riders; -- 1.600 pasajeros (es decir, usuarios que ya han viajado)
select COUNT(*) from trips; -- 20.000 viajes realizados
select COUNT(*) from users; -- 2.000 usuarios registrados en la app
select COUNT(*) from cancellations; --2.966 cancelaciones en total
select count(*) from reviews; -- 15.136 reviews en total
select SUM(amount) from payments; --Cantidad total del dinero recaudado

--===========================================================================================
--CONSULTAS A LA TABLA USERS
--===========================================================================================

--Usuarios registrados en la plataforma que son conductores

SELECT 
	COUNT(*)
FROM 
	users 
WHERE 
	is_driver = 1;

--También se puede obtener el mismo resultado de la siguiente manera,
--pero así podemos comprobar que los datos son correctos


SELECT 
	COUNT(*)
FROM 
	drivers;

--===========================================================================================
--CONSULTAS A LA TABLA DRIVERS
--===========================================================================================

--Conductor con mejor rating

SELECT 
	u.name, d.rating 
FROM 
	drivers d
INNER JOIN 
	users u
		ON d.driver_id = u.user_id
ORDER by 
	rating DESC
LIMIT 1;

--Conductor con peor rating

SELECT 
	u.name, d.rating 
FROM 
	drivers d
INNER JOIN 
	users u
		ON d.driver_id = u.user_id
ORDER by 
	rating 
LIMIT 1;

--Estado de los conductores para conocer si están activos o inactivos

SELECT 
	CASE 
		WHEN is_active = 1 THEN 'Active'
		WHEN is_active = 0 THEN 'Inactive'
		ELSE 'Unknown state'
	END AS driver_state,
	COUNT(*) AS total_drivers
FROM 
	drivers
GROUP BY 
	is_active; 



--===========================================================================================
--CONSULTAS A LA TABLA TRIPS
--===========================================================================================

--Conductor que más viajes ha hecho

SELECT 
	driver_id, 
	COUNT(trip_id) as TOTAL_TRIP
FROM 
	trips 
WHERE
	status = 'completed' --filtramos para eliminar viajes no completados
GROUP BY  	
	driver_id 
ORDER BY 
	TOTAL_TRIP DESC
LIMIT 1;
	
--Viajes completados, cancelados o que están sucediendo ahora
SELECT 
	CASE
		WHEN status = 'completed' THEN 'Completed trips'
		WHEN status = 'cancelled' THEN 'Cancelled trips'
		WHEN status = 'in_progress' THEN 'Right now'
		ELSE 'Unknown state'
	END AS trip_state,
	COUNT(*) AS total_trips
FROM
	trips 
GROUP BY
	status;

--Viaje más largo y quien lo ha realizado, y a dónde iba el pasajero
SELECT
	u.name AS driver_name,
	t.distance_km AS km_covered,
	l.city AS destination
FROM 
	trips t 
INNER JOIN
	drivers d 
		ON t.driver_id = d.driver_id 
INNER JOIN
	users u
		ON d.user_id = u.user_id 
INNER JOIN
	locations l 
		ON t.dropoff_location_id = l.location_id
WHERE 
	t.status = 'completed'
ORDER BY
	t.distance_km DESC
LIMIT 1;

--Viajes que NO se han realizado

SELECT 
	COUNT(*) AS trips_not_completed
FROM
	trips
WHERE
	status != 'completed';


--Trabajador que más dinero ha generado para la empresa

SELECT 
    u.user_id AS id_driver,
    u.name AS driver_name,
    SUM(p.amount) AS total_earned,
    COUNT(DISTINCT t.trip_id) AS total_trips
FROM 
    payments p
JOIN 
    trips t ON p.trip_id = t.trip_id
JOIN 
    users u ON t.driver_id = u.user_id
WHERE 
    p.status = 'success' 
GROUP BY 
    u.user_id, 
    u.name
ORDER BY 
    total_earned DESC
LIMIT 1;

--Clientes que más utilizan nuestro servicio
SELECT
	u.name,
	COUNT(*) AS total_trips,
	SUM (t.total_fare) AS money_spent
FROM
	trips t
JOIN 
	users u 
		ON t.rider_id = u.user_id 
GROUP BY
	rider_id 
ORDER BY
	total_trips DESC
LIMIT 10;

--Comparamos cómo varía el multiplicador en función de si es entre semana o fin de semana
SELECT 
	CASE
		WHEN strftime('%w', requested_at) IN ('0', '6') THEN 'Weekends' 
		ELSE 'Workdays'  
	END AS day,
	COUNT(*) as total_trips,
	ROUND(AVG(surge_multiplier), 3) as average_multiplier
FROM 
	trips 
WHERE 
	status = 'completed'
GROUP BY 	
	CASE
		WHEN strftime('%w', requested_at) IN ('0', '6') THEN 'Weekends' 
		ELSE 'Workdays'
	END;
--sin embargo, comprobamos que el multiplicador es muy similar. De hecho, sube durante 
--los dias entre semana. 

SELECT 
    CASE strftime('%w', t.requested_at)
        WHEN '1' THEN 'Monday'
        WHEN '2' THEN 'Tuesday'
        WHEN '3' THEN 'Wednesday'
        WHEN '4' THEN 'Thrusday'
        WHEN '5' THEN 'Friday'
    END AS workdays,
    strftime('%H:00', t.requested_at) AS time,
    COUNT(*) AS total_trips,
    ROUND(AVG(t.surge_multiplier), 2) AS avg_multiplier
FROM 
    trips t
WHERE 
    strftime('%w', t.requested_at) IN ('1', '2', '3', '4', '5')
GROUP BY 
    workdays,
    time
ORDER BY 
    total_trips DESC 
LIMIT 10;

--(abajo) viajes de los dias del fin de semana
SELECT 
    CASE strftime('%w', t.requested_at)
        WHEN '6' THEN 'Saturday'
        WHEN '0' THEN 'Sunday'
    END AS day_of_week,
    strftime('%H:00', t.requested_at) AS time,
    COUNT(*) AS total_trips,
    ROUND(AVG(t.surge_multiplier), 2) AS avg_multiplier
FROM 
    trips t
WHERE 
    strftime('%w', t.requested_at) IN ('6', '0')
GROUP BY 
    day_of_week,
    time
ORDER BY 
    total_trips DESC 
LIMIT 10;

--===========================================================================================
--CONSULTAS A LA TABLA PAYMENTS
--===========================================================================================

--Total dinero recaudado (586.737,58)

SELECT * FROM payments p LIMIT 100;

SELECT 
	COUNT(*) AS total_success_payments,
	SUM(amount) AS total_earned
FROM 
	payments p 
WHERE
	status = 'success';

--Total dinero perdido (17.852,34)
SELECT 	
	COUNT(*) AS total_error, 
	SUM(amount) AS total_loses
FROM 
	payments p 
WHERE 
	status != 'success';

--Cuánto dinero genera cada método de pago

SELECT 
	CASE
		WHEN p.method = 'cash' THEN 'cash'
		WHEN p.method = 'wallet' THEN 'app'
		WHEN p.method = 'card' THEN 'card'
		ELSE 'unknown method'
	END AS payment_method,
	COUNT(*) AS total_payments
FROM 
	payments p
WHERE 
	status = 'success'
GROUP BY
	p.method 
ORDER BY
	total_payments DESC;

--===========================================================================================
--CONSULTAS A LA TABLA CANCELLATIONS
--===========================================================================================

-- De los que han cancelado, cuántos son drivers y cuántos pasajeros

SELECT
	cancelled_by,
	COUNT(*) AS total_cancellations
FROM
	cancellations c 
GROUP BY 	
	c.cancelled_by; 
	
--Cancelaciones de media en un dáa

SELECT 
	CEIL(AVG(total_cancellations)) AS average_day
FROM
(
	SELECT
		COUNT(*) AS total_cancellations
	FROM
		cancellations c
	GROUP BY 
		strftime('%Y-%m-%d', cancelled_at)
)
AS subquery;

	
--Drivers que más cancelaciones hayan "sufrido" y por qué

SELECT 
	u.name AS driver_name, 
	c.reason AS reason_cancellation,
	COUNT(*) AS total_cancellations
FROM 
	cancellations c 
JOIN
	trips t 
	ON c.trip_id = t.trip_id 
JOIN
	users u
	ON t.driver_id = u.user_id 
WHERE 
	c.cancelled_by = 'driver'
GROUP BY
	driver_name,
	reason_cancellation
ORDER BY
	total_cancellations DESC
LIMIT 5;

--Pagos que no llegan a realizarse. Que en las columnas who_cancelled y reason tengamos null, significa que ha sido por un error bancario o técnico

SELECT 
    p.status AS status,
    c.cancelled_by AS who_cancelled,
    c.reason AS reason,
    COUNT(*) AS cases,
    ROUND(SUM(p.amount), 2) AS loses
FROM 
    payments p
JOIN 
    trips t ON p.trip_id = t.trip_id
LEFT JOIN 
    cancellations c ON t.trip_id = c.trip_id
WHERE 
    p.status != 'success' 
GROUP BY 
    p.status,
    c.cancelled_by,
    c.reason
ORDER BY 
    cases DESC;


--===========================================================================================
--CONSULTAS A LA TABLA REVIEWS
--===========================================================================================

--Nota media de las reviews

SELECT 
	COUNT(*) AS total_reviews, 
	CEIL(AVG(rating)) AS average_rating
FROM
	reviews;

--Reviews más presentes.Vemos que la mayoría no dejan ningún comentario

SELECT 
	COUNT(*) AS total_reviews, 
	comment
FROM 
	reviews
GROUP BY 
	comment
ORDER BY
	total_reviews DESC
LIMIT 3;

--Los viajes realizados y las reviews. Aunque la tabla es de trip, la coloco aquí porque considero que las reviews son el topic
--Creamos una vista para volver a reutilizar la consulta
CREATE VIEW v_resume_reviews AS
SELECT
    t.trip_id,
    t.requested_at,
    r.rating,      
    r.comment      
FROM 
    trips t        
LEFT JOIN 
    reviews r     
    ON t.trip_id = r.trip_id
--para evitar sacar todos los registros, vamos a limitar el resultset
ORDER BY
	r.rating DESC
LIMIT 100; 

--Probamos la vista

SELECT 
	*
FROM
	v_resume_reviews;








