# Guía rápida: Quartus II 13.0sp1 y Cyclone II

Instrucciones básicas para trabajar con el sintetizador musical digital sobre la FPGA **Altera Cyclone II EP2C5T144C8**.

## 1. Entorno de desarrollo

Se utiliza **Quartus II 13.0sp1 Web Edition**, ya que mantiene el soporte para la familia Cyclone II. Esta edición es gratuita y no requiere licencia.

- **Dispositivo:** EP2C5T144C8.
- **Frecuencia de reloj:** 50 MHz.
- **Descarga del software:** https://www.altera.com/downloads/fpga-development-tools/quartus-ii-web-edition-design-software-version-13-0sp1-windows.
- **Importante:** incluir el paquete de soporte de dispositivos (*Cyclone II Device Support*) durante la instalación.

Se recomienda instalar Quartus y guardar los proyectos en rutas cortas y sin espacios.

## 2. Programador USB-Blaster

El controlador se encuentra normalmente en:

`quartus/drivers/usb-blaster`

Si Windows no reconoce el programador, se puede instalar manualmente desde el Administrador de dispositivos, seleccionando dicha carpeta como ubicación del controlador.

## 3. Compilación y programación

1. Abrir el archivo `.qpf` del proyecto monofónico o polifónico.
2. Verificar que el diagrama principal `.bdf` esté establecido como **Top-Level Entity**.
3. Ejecutar `Processing > Start Compilation` y comprobar que la compilación finalice sin errores.
4. Abrir `Tools > Programmer` y seleccionar **USB-Blaster**.
5. Cargar el archivo `.sof` generado y presionar **Start** para programar la FPGA.

## 4. Simulación funcional (University Program VWF)

Las simulaciones se realizaron con el editor **University Program VWF** y el motor interno **Quartus II Simulator**.

Pasos básicos:

1. Abrir el proyecto y realizar una compilación sin errores.
2. Seleccionar `File > New > University Program VWF`.
3. En el editor de formas de onda, utilizar `Node Finder > List` para agregar las señales de entrada y salida.
4. Asignar los estímulos de reloj, reset y entradas necesarias.
5. Guardar el archivo `.vwf`.
6. Seleccionar `Simulation > Options > Quartus II Simulator`.
7. Ejecutar `Simulation > Run Functional Simulation` para visualizar los resultados.

## 5. Fuentes de consulta

- **Manual de simulación de Quartus II:** Universidad Autónoma Metropolitana, Unidad Azcapotzalco. *Manual de Quartus II*. [Consultar PDF](https://zeus.azc.uam.mx/DocumentosPaginaElectronica/files/PDFs/Quartus_II_Manual.pdf).
- **Guía de simulación:** R. Šusta. *Simulace v Quartus II 13.0sp1*, ČVUT-FEL, 2013.
- **Documentación de la tarjeta:** *EP2C5T144 Mini Board Schematic*. [Consultar esquemático](http://www.avitech.com.au/mm-files/fpga/EP2C5T144mini.pdf).