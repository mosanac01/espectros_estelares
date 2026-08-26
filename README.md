# 🌌 Análisis Espectroscópico Estelar Automático en MATLAB

Sistema automatizado en MATLAB para el procesamiento de espectros astronómicos (individuales o por lotes) en formato FITS del **Telescopio Espacial Hubble (HST)**. El script extrae metadatos, calcula el desplazamiento al rojo ($z$), determina la velocidad radial estelar y clasifica el movimiento, generando un análisis visual del espectro.

---

## 🚀 ¿De qué va este proyecto?
La luz que emiten las estrellas nos llega alterada por el movimiento del astro respecto a la Tierra. Este proyecto automatiza la lectura de archivos científicos crudos (`.fits`), busca la línea espectral de absorción del **Hidrógeno-Alfa ($H\alpha$)** y aplica principios de física astrofísica para calcular a qué velocidad y en qué dirección se mueve la estrella.

### 📐 Física y Matemáticas detrás
1. **Identificación de la línea espectral**: El hidrógeno absorbe luz a una longitud de onda de reposo conocida en laboratorio:
   $$\lambda_0 = 6562.8 \mathring{A}$$
2. **Efecto Doppler / Desplazamiento al rojo ($z$)**: Mediante la identificación del valor mínimo local ($\lambda_{obs}$) en el espectro dentro de una ventana cercana, se calcula el corrimiento:
   $$z = \frac{\lambda_{obs}}{\lambda_0} - 1$$
3. **Velocidad Radial**: Multiplicando $z$ por la velocidad de la luz en el vacío ($c \approx 299,792.458 \text{ km/s}$), obtenemos la velocidad de la estrella:
   $$\text{Speed} = z \cdot c$$
   * Si $\text{Speed} > 0$: La estrella se está **alejando** (Redshift / Corrimiento al rojo).
   * Si $\text{Speed} < 0$: La estrella se está **acercando** (Blueshift / Corrimiento al azul).

---

## 🛠️ Estructura del Código
El proyecto consta de dos bloques principales:
* **`analiza_espectro.m`**: Función modular que lee el *Header* del archivo FITS (extrayendo el nombre real del objetivo vía `TARGNAME`), procesa la tabla binaria, aplica un control de errores robusto para rangos de onda, genera una gráfica doble de alta calidad (espectro completo y zoom de detalle a $\pm 100 \mathring{A}$) y devuelve los parámetros astrofísicos.
* **`procesar_lote.m`**: Script de automatización que recorre todos los archivos de la carpeta de muestras, ejecuta la función de análisis iterativamente y consolida los resultados en una **Tabla de MATLAB** estructurada y limpia en la consola.

---

## 💻 Instrucciones de Ejecución

### Requisitos previos
* Tener instalado **MATLAB** con lasToolboxes estándar de lectura de archivos científicos (Fitsinfo / Fitsread).

### Pasos para ejecutar:

1. Clona este repositorio en tu ordenador.
2. Coloca tus archivos de espectros `.fits` del Hubble dentro de la carpeta `sample_data/`.
3. Abre MATLAB y ejecuta el script de procesamiento por lotes en la Command Window:
   ```matlab
   procesar_lote
   ```

### Para analizar una estrella individual:

Si prefieres analizar una única estrella de forma independiente, ejecuta este comando en la Command Window:
```matlab
[z, speed, movimiento, nombre] = analiza_espectro('sample_data/tu_archivo.fits');
```

---

## 📊 Visualización de Resultados
El script genera automáticamente una ventana gráfica de doble panel por cada estrella analizada:

* Panel izquierdo: Espectro completo con la marca de detección del Hidrógeno-Alfa.
* Panel derecho: Zoom de detalle centrado en la línea espectral para validación visual de los datos.

![Ejemplo de análisis del espectro](ejemplo.png)

## 🗄️ Data Source (Origen de los Datos)
Los espectros utilizados en este proyecto proceden de observaciones públicas del Telescopio Espacial Hubble (HST), utilizando el instrumento STIS (Space Telescope Imaging Spectrograph). Los archivos crudos y calibrados de tipo 1D fueron descargados y obtenidos a través del portal de datos astronómicos del MAST (Mikulski Archive for Space Telescopes):

🔗 [MAST Portal - Space Telescope Science Institute](https://archive.stsci.edu/)

## 💡 Agradecimientos y Aprendizaje
Este proyecto ha sido desarrollado como una práctica personal de aprendizaje. 
* La idea original y las bases teóricas de procesamiento de espectros se han tomado del curso oficial **MATLAB Onramp** de MathWorks.
* Se ha utilizado **Inteligencia Artificial (IA)** como herramienta de apoyo y mentoría durante el desarrollo del proyecto para acelerar el proceso de aprendizaje.
