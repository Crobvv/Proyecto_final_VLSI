library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_main is
    Port (
        clk         : in  STD_LOGIC;
        key_code    : in  STD_LOGIC_VECTOR (5 downto 0); -- 5 bits para las 24 notas + comandos
        key_valid   : in  STD_LOGIC;
        full        : in  STD_LOGIC;
        end_seq     : in  STD_LOGIC;
        
        -- Salidas de control de memoria y flujo
        en_rec      : out STD_LOGIC;
        en_play     : out STD_LOGIC;
        sel_mux     : out STD_LOGIC;
        
        -- Salidas de parámetros de audio
        sel_wave    : out STD_LOGIC;                     -- 1 bit para 2 formas de onda
        vol_level   : out STD_LOGIC_VECTOR (2 downto 0); -- 3 bits (para 4 niveles + mute)
        en_metro    : out STD_LOGIC;                     -- 1 bit (On/Off)
        tempo       : out STD_LOGIC_VECTOR (1 downto 0); -- 2 bits (para 4 valores de tempo)
        
        -- Salidas de interfaz de usuario
        leds        : out STD_LOGIC_VECTOR (3 downto 0); -- 4 LEDs, uno para cada estado
        mode_out    : out STD_LOGIC_VECTOR (1 downto 0);  -- Hacia el módulo decoder7seg
		  
		  en_cfg		  : out STD_LOGIC
    );
end fsm_main;

architecture RTL of fsm_main is
    -- Declaración de los estados tipo Moore
    type state_type is (S0_PLAY, S1_REC, S2_REPRO, S3_CFG);
    signal current_state, next_state : state_type;
begin
    -- Aquí irá tu proceso secuencial (reloj) y combinacional (transiciones)
end RTL;