# Sintetizador musical digital implementado FPGA (VHDL)

**Universidad Nacional Autónoma de México (UNAM)** 

**Facultad de Ingeniería**

**Diseño Digital VLSI:** Proyecto Final

**Grupo:** 01

**Alumno:** Vázquez Villegas Carlos Roberto

---

## Descripción General

Este proyecto consiste en el diseño e implementación de un sintetizador musical digital utilizando VHDL y una 
FPGA Altera Cyclone II (EP2C5T144C8), trabajando con una frecuencia de reloj de 50 MHz.

El sistema permite generar notas musicales, interpretarlas mediante botones físicos, grabar pequeñas secuencias 
y reproducirlas posteriormente. También cuenta con opciones para modificar el volumen, configurar la envolvente 
de sonido y utilizar un metrónomo digital.

El diseño se desarrolló de manera modular, separando las diferentes funciones en archivos VHDL para facilitar 
su comprensión, integración y mantenimiento.

### Modos de operación (FSM Moore)

El sintetizador cuenta con cuatro modos principales, controlados mediante una máquina de estados finitos (FSM) 
tipo Moore:

1. **Interpretación (`ST_INTERPRET`):** Permite ejecutar libremente y en vivo notas musicales directamente 
mediante los botones físicos.

2. **Grabación (`ST_RECORD`):** Guarda hasta 64 eventos musicales en la memoria interna de la FPGA (BRAM). Cada 
evento contiene información de la nota o silencio y su duración, medida en pasos de 10 ms.

3. **Reproducción (`ST_PLAYBACK`):** Permite reproducir automáticamente las secuencias que fueron almacenadas, 
incluyendo el control de reproducción y pausa.

4. **Configuración (`ST_CONFIG`):**  Permite modificar los parámetros de la envolvente ADSR (Attack, Decay, 
Sustain y Release).

---

## Móduls VHDL principales

 Permite modificar los parámetros de la envolvente ADSR (Attack, Decay, Sustain y Release).

Módulos principales

El proyecto está dividido en diferentes módulos VHDL, cada uno encargado de una parte específica del 
funcionamiento del sintetizador:

* `debouncer.vhd`: Se encarga de sincronizar las señales de los 24 botones físicos y eliminar los rebotes que se 
producen al presionarlos. También genera pulsos individuales para detectar cada interacción.

* `fsm_main.vhd`: Contiene la máquina de estados principal. Controla los cuatro modos de funcionamiento y 
habilita o bloquea las diferentes partes del sistema dependiendo del estado actual.

* `bram_sequencer.vhd`: Administra la grabación y reproducción de secuencias musicales. Utiliza la memoria 
interna de la FPGA para almacenar hasta 64 eventos de 28 bits, distribuidos en 12 bits para la nota y 16 bits para 
la duración.

* `dds_generator.vhd`: Genera las señales de audio mediante síntesis digital directa (DDS). Utiliza un acumulador 
de fase de 32 bits y una ROM con 256 muestras de una onda senoidal.

* `adsr_envelope.vhd`: Controla la envolvente de amplitud del sonido mediante las cuatro etapas ADSR. Permite 
modificar sus parámetros desde los controles físicos, siempre que el sistema se encuentre en el modo de 
configuración.

* `metronome.vhd`: Genera un metrónomo independiente con cuatro velocidades disponibles: 60, 90, 120 y 160 BPM. 
Produce un tono de 1 kHz y cuenta con controles para activarlo y modificar su velocidad.

* `volume_control.vhd`: Controla el volumen general del sintetizador. Cuenta con cuatro niveles de intensidad (25 %, 
50 %, 75 % y 100 %), además de una función para silenciar la salida (Mute).

* `pwm_dac.vhd`: Se encarga de convertir la señal digital de audio en una señal PWM de 8 bits, que posteriormente 
pasa por un filtro RC para obtener una señal analógica.

* `voice_allocator.vhd`: Es el módulo encargado de administrar la polifonía. Distribuye las notas entre tres 
canales independientes, permitiendo generar hasta tres voces simultáneas mediante sus respectivos generadores DDS 
y envolventes ADSR.

* `audio_mixer.vhd`: Combina las señales de las tres voces y el metrónomo en una sola salida de audio. También 
incorpora un margen de amplitud (headroom) y saturación digital para controlar los niveles de la señal resultante.

---

## Entorno de desarrollo y hardware

* **Software:** Altera Quartus II 13.0sp1 Web Edition, utilizado por su compatibilidad con la FPGA Cyclone II.

* **Hardware:** Tarjeta EP2C5T144C8 con reloj de 50 MHz, botones físicos, filtro RC (1 kΩ / 100 nF), amplificador PAM8403 y bocina de 8 Ω.

**Asignación de pines:** Dado que todos los proyectos tienen la misma asignación de pines, el archivo general .qsf se encuentra detallado
en el documento docs/anexos/Pin_Planner_CycloneII_Sintetizador.xlsx.

**Simulaciones:** Se realizaron por módulos utilizando University Program VWF y Quartus II Simulator.

---

## Cómo abrir y compilar el proyecto

1. Abrir Quartus II 13.0sp1.

2. Seleccionar `File > Open Project...` y abrir el archivo .qpf ubicado en ` quartus/sintetizador_polifonico/`.

3. Verificar que el diagrama principal .bdf esté configurado como Top-Level Entity.

4. Ejecutar `Processing > Start Compilation`.

5. Para programar la FPGA, conectar el USB-Blaster, abrir `Tools > Programmer` y cargar el archivo .sof.

También se encuentra disponible la versión monofónica dentro de `quartus/sintetizador_monofonico/`.

---

## Estructura del Repositorio

Los archivos del proyecto están organizados en diferentes carpetas para mantener separados el código fuente, la 
documentación, los diagramas y los archivos utilizados durante las pruebas.

La estructura general es la siguiente:

Proyecto_final_VLSI/
├── README.md

├── docs/

│   ├── Primer_avance_DDVLSI.pdf

│   ├── Entrega_final_DDVLSI.pdf

│   ├── notas_quartus_13.md

│   ├── anexos/

│   │   └── Pin_Planner_CycloneII_Sintetizador.xlsx

│   ├── presentacion/

│   ├── primer-avance/

│   └── entrega-final/

├── diagramas/

│   ├── fsm_primer_avance.png

│   ├── fsm_final.png

│   ├── fsm_adsr.png

│   ├── bloques_monofonico.jpg

│   ├── bloques_primer_avance.png

│   └── bloques_polifonico.png

├── src/                            # Código VHDL final de todos los módulos

├── quartus/

│   ├── prototipo_v1/               # Primer prototipo de entidades/esquemático (.qar)

│   ├── sintetizador_monofonico/    # Proyecto completo base (descomprimido + respaldo)

│   └── sintetizador_polifonico/    # Proyecto final con polifonía de 3 voces

├── simulaciones/

    ├── proyecto_vwf/               # Proyecto de pruebas y archivos .vwf
    
    └── capturas/                   # Gráficas temporales obtenidas por cada módulo simulado

└── video/                          # Video demostrativo y explicativo del proyecto final
