library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity decoder7seg is
    Port (
        -- Entradas de datos
        mode_in     : in  STD_LOGIC_VECTOR (1 downto 0); -- Viene de fsm_main (mode_out)
        active_code : in  STD_LOGIC_VECTOR (5 downto 0); -- Viene de la salida del multiplexor principal
        
        -- Salidas físicas a los displays (cátodo o ánodo común)
        seg_mode    : out STD_LOGIC_VECTOR (6 downto 0); -- Controla el display del Modo
        seg_note    : out STD_LOGIC_VECTOR (6 downto 0)  -- Controla el display de la Nota
    );
end decoder7seg;

architecture Comportamiento of decoder7seg is
begin
    -- Aquí irán los bloques "with-select" o "case" para mapear
    -- los bits a los segmentos del display correspondientes.
end Comportamiento;