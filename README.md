Arquitectura y Flujo de Desarrollo
A pesar de tratarse de un proyecto de bajo nivel desarrollado en ensamblador MIPS, la implementación se rigió por prácticas formales de Ingeniería de Software. Se priorizó una arquitectura por capas para garantizar la modularidad, la mantenibilidad y la separación de responsabilidades.

Documentación Adjunta
Junto al código fuente, se proporcionan los siguientes documentos para revisión exhaustiva:

Google Docs: Contiene el levantamiento formal de la arquitectura y el diseño de las capas del sistema.

Google Sheets: Detalla la planificación técnica, los contratos de registros requeridos  y criterios de aceptacion para cada funcionalidad individual.

Metodología de Desarrollo
El sistema fue construido bajo un enfoque iterativo y modular, destacando las siguientes fases:

Arquitectura por Capas: Se identificaron y separaron las interdependencias en tres bloques lógicos: Interfaz/Máquina de Estados, Capa de Análisis (Parsers) y Capa de Formateo (Formatters).

Contratos de Registros (ABI Interna): Se estableció un estándar estricto para cada subrutina, definiendo parámetros de entrada ($a0), valores de retorno ($v0) y obligando a la preservación del estado de la máquina mediante el uso riguroso de la pila ($sp).

Desarrollo y Pruebas Unitarias Aisladas: Cada funcionalidad se programó y probó de manera independiente en un entorno aislado utilizando simulaciones (Mocks). La integración final solo se realizó tras la aprobación individual de cada módulo.

Evolución Iterativa: Fases de Integración
Para mantener la estabilidad del sistema y aplicar un desarrollo progresivo, el proyecto se dividió en cuatro archivos de control principales:

MAIN.asm (Prueba de Concepto - Flujo 1 a 1): Estableció la base de la máquina de estados, la validación de macros y la implementación del registro $s0 como bus de datos universal ("Golden Value").

MAIN2.asm (Integración Parcial - Flujo N a 1): Acoplamiento exitoso de todas las funcionalidades de entrada (PARSE).

MAIN3.asm (Integración Total - Flujo N a N): Acoplamiento de todas las funcionalidades de salida (FORMAT), logrando la conversión cruzada entre bases.

MAIN-FINAL.asm (Versión Definitiva): Orquestación final del Flujo N a N junto con la integración paralela del caso de excepción (fraccionario_a_binario), culminando el proyecto.

Convenciones de Código
En pro de mantener la claridad estructural, el archivo MAIN-FINAL.asm posee comentarios mínimos enfocados en el flujo de la máquina de estados. La documentación algorítmica y el análisis línea por línea se encuentran detallados exclusivamente dentro de los archivos fuente de cada funcionalidad.