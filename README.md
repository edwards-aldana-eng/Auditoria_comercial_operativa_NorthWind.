Auditoría Comercial y Operativa — Northwind Traders (2012–2023)

Diagnóstico integral de ventas, salud de inventario, retención de clientes (RFM) y cumplimiento logístico elaborado para la junta estratégica trimestral de Northwind Traders.

Contexto y Objetivo del Proyecto

A pesar de contar con una facturación histórica sólida y una cartera recurrente, la dirección comercial detectó fricciones operativas que estaban frenando la rentabilidad neta. El objetivo de esta auditoría fue analizar el histórico transaccional (más de 16,200 envíos y 77 SKUs) para identificar cuellos de botella y definir un plan de acción inmediato.

Stack Tecnológico

• SQL (SQLite): Extracción, limpieza de registros de prueba, cálculo de métricas comerciales y segmentación RFM.
• Microsoft Excel: Modelado de rotación de inventario (Stock vs. Ingresos y Stock vs. Tickets) y tablas dinámicas.
• Power BI: Diseño de dashboard ejecutivo interactivo orientado a la toma de decisiones.

 4 Hallazgos Críticos y Plan de Acción

1. Dependencia de Catálogo y Almacén Inmovilizado:
	• Hallazgo: Beverages lidera los ingresos netos con $85.4M (+39% sobre el segundo lugar), impulsado por Côte de Blaye ($49.3M). Sin embargo, 24 SKUs presentan sobrestock (destacando Geitost y Rhönbräu Klosterbier) y existen 4 referencias descatalogadas con 101 unidades de stock muerto sin salida.
	• Acción: Utilizar el sobrestock y las unidades descatalogadas como bonificaciones por volumen para reactivar cuentas inactivas y liberar capital de trabajo.
2. Fuga Silenciosa de Clientes de Alto Valor (Análisis RFM):
	• Hallazgo: EE. UU. ($57.7M), Francia ($49.1M) y Alemania ($47.0M) lideran la facturación, pero 8 cuentas clave llevan entre 77 y 170 días sin comprar, destacando QUICK-Stop (183 pedidos históricos, $4.94M facturados y 128 días inactivo).
	• Acción: Campaña de contacto ejecutivo inmediato con ofertas personalizadas antes de que superen los 180 días de abandono.
3. Desequilibrio en Política de Descuentos Comerciales:
	• Hallazgo: El volumen de ventas entre EE. UU. y Reino Unido es parejo, pero la oficina de Londres mantiene disciplina de precios (1.0% de descuento promedio en S. Buchanan y A. Dodsworth), mientras EE. UU. otorga hasta 4.0% (M. Peacock, $17,296 descontados) sin mejorar proporcionalmente el cierre.
	• Acción: Establecer un tope máximo de descuento autónomo del 2.0% para todo el equipo comercial, exigiendo aprobación directiva para porcentajes superiores.
4. Fallo Sistémico Interno en Logística de Entrega:
	• Hallazgo: El 23.1% de los pedidos (3,755 envíos) llegan tarde con una demora media de ~7 días. Los tres transportistas (United Package, Federal Shipping y Speedy Express) presentan exactamente la misma tasa de retraso (~23%), demostrando que el problema no es externo.
	• Acción: Auditar el tiempo interno de preparación en almacén (OrderDate vs. ShippedDate) y recalibrar los plazos prometidos (RequiredDate) en rutas internacionales.

Vista Previa del Dashboard (Power BI

![Resumen Ejecutivo](Imagenes/Resumen_Ejecutivo.jpg)
![Salud de Inventario](Imagenes/Salud_Inventario.jpg)
![Clientes y Logistica](Imagenes/Clientes_Lgistica.jpg)

Autor

Ing. Edwards Aldana — Análisis de Datos & Business Intelligence
📫 Conecta conmigo en [LinkedIn](https://Linkedin.com/in/edwards-aldana-eng)
