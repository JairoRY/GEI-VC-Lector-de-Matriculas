# Detección y Lectura de Matrículas mediante Visión por Computador

Este repositorio contiene la implementación de un sistema de localización y reconocimiento óptico de caracteres (OCR) para matrículas vehiculares. El proyecto fue desarrollado como parte de la asignatura de Visió per Computador (VC) dentro del Grau en Enginyeria Informàtica (GEI) de la Universitat Politècnica de Catalunya (UPC).

El objetivo principal es procesar imágenes de vehículos para detectar automáticamente la placa de matrícula y extraer el texto alfanumérico utilizando técnicas de procesamiento digital de imágenes y descriptores de características.

## Estructura del Proyecto

El repositorio se organiza de la siguiente manera:

* **shortproject.m**: El script principal de MATLAB que integra todas las fases del proyecto, desde la carga de imágenes hasta el reconocimiento final.

**Directorios de Datos**

* **VC SP QT 2022/**: Directorio que contiene el conjunto de imágenes de entrada (matrículas en entornos reales) utilizadas para probar y validar el sistema.

**Documentación**

* **Informe Short Project VC.pdf**: Memoria detallada del proyecto que explica las decisiones de diseño, los algoritmos implementados y el análisis de los resultados obtenidos.

## Requisitos

Para ejecutar este proyecto, es necesario disponer de MATLAB (versión R2022a o superior preferiblemente) con las siguientes cajas de herramientas instaladas:

* Image Processing Toolbox.
* Computer Vision Toolbox (necesario para la extracción de características HOG).

## Uso

1. **Configuración de rutas**: Es necesario ajustar la variable de ruta absoluta en `shortproject.m` para que apunte al directorio donde se encuentran las imágenes de `VC SP QT 2022`.
2. **Ejecución**: Ejecutar el script `shortproject.m` desde el entorno de MATLAB.
3. **Salida**: El programa mostrará visualmente los pasos intermedios (binarización, localización) y devolverá el texto reconocido de cada matrícula procesada.

## Métodos Implementados

El sistema sigue un pipeline estructurado de visión por computador para asegurar la robustez ante diferentes condiciones de iluminación y perspectiva:

* **Binarización**: Uso de métodos de umbralización adaptativa para separar los caracteres y la placa del fondo de la imagen.
* **Localización de Matrículas**: Identificación de la región de interés (ROI) basada en propiedades geométricas y filtrado de componentes conectadas.
* **Segmentación de Caracteres**: Detección individual de cada carácter dentro de la placa localizada mediante el uso de `regionprops`.
* **OCR mediante HOG**: Extracción de Histogramas de Gradientes Orientados (HOG) para cada carácter segmentado y comparación con una plantilla de fuentes estándar para su reconocimiento.
