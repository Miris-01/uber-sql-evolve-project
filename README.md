# Uber SQL Analytics Project (Kaggle)

Este repositorio contiene el análisis de datos y el diseño del modelo relacional para una plataforma de transporte (estilo Uber/Cabify). 
El proyecto se ha obtenido de Kaggle, el nombre del dataset es Uber SQL database y su autor es el usuario Rocky.
El objetivo principal de este proyecto es auditar errores de pago, analizar el rendimiento de los conductores y la percepción que de ellos tienen los usuarios
y estudiar el comportamiento de las tarifas dinámicas (*surge multiplier*).

---

## Componentes del Proyecto

El repositorio está estructurado con los siguientes archivos clave:
* **`schema.sql`**: Script con la estructura DDL de la base de datos (tablas, llaves primarias, foráneas y restricciones).
* **`model.png`**: Diagrama Entidad-Relación (ER) que detalla el modelo de datos lógico de la aplicación.
* **`eda.sql`**: Análisis Exploratorio de Datos que incluye consultas avanzadas para responder a preguntas de negocio, junto a la creación de una vista.

---

## Hallazgos Clave y Consultas Destacadas

### 1. Auditoría de Pagos Fallidos (Fugas de Dinero)
Tras realizar una serie de queries para comprobar el funcionamiento de la base de datos, podemos comprobar que existen viajes que se completan con éxito pero cuyo pago queda en estado `failed` o `declined` con valores `NULL` en las razones de cancelación. 
Esto nos indica un que se ha dado un **fallo crítico en la pasarela de pagos o falta de fondos del usuario al finalizar el viaje**.
> **Qué podemos hacer como empresa** Por un lado, se sugiere implementar una verificación de fondos previa al viaje, como por ejemplo, reteniéndole cierta cantidad de dinero para ver si es capaz de afrontar los
> gastos del viaje.


### 2. Rendimiento de los conductores
Se ha creado una vista con el propósito de acceder a esos datos que devuelve el resultset de manera mucho más rápida y eficiente, ya que consideramos fundamental conocer la opinión que los usuarios tienen sobre los
trabajadores de nuestra empresa. Analizar estos datos nos ayudará a establecer:
>Un sistema de recompensa para los trabajadores que mejor puntuación reciben por parte de los usuarios, pero también un sistema de penalización a los conductores que reviews más bajas reciben, o que más
>viajes cancelan. 

### 3. Análisis de Horas Punta y Tarifa Dinámica
Además, se incluyen consultas que nos ayudan a extraer los patrones de comportamiento del **multiplicador de tarifa (*surge multiplier*)** y el volumen de viajes solicitados. Sacamos las siguientes conclusiones:
* **Días de entre semana (Lunes a Viernes):** Identificación de las horas puntas en cuanto a la movilidad laboral (Entrada/Salida de oficinas).
* **Fines de semana (Sábado y Domingo):** Identificación de mayor demanda de desplazamientos en torno a las horas de ocio (por lo general, por la noche).

---

## Tecnologías Utilizadas
* **Base de Datos:** SQLite
* **Gestor de Base de Datos:** DBeaver
* **Control de Versiones:** Git y GitHub

---

## Cómo Ejecutar los Scripts
1. Importar el archivo `schema.sql` en el gestor de base de datos para crear las las tablas e insertar los datos.
2. Ejecuta las consultas del archivo `eda.sql` para visualizar los reportes analíticos.

---
**Desarrollado por:** [Miriam Gutiérrez Arribas / Miris-01](https://github.com/Miris-01)
