----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
-- 
-- Módulo: debouncer.vhd
-- Descripción:
-- Módulo síncrono de filtrado antirrebote (debouncer) para 20 botones físicos.
-- Elimina el ruido mecánico en paralelo y genera un único pulso limpio de 1 ciclo
-- de reloj por cada pulsación detectada.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity debouncer is
    Port (
        clk       : in  STD_LOGIC; 
        rst       : in  STD_LOGIC;
        btn_raw   : in  STD_LOGIC_VECTOR (23 downto 0);
        btn_pulse : out STD_LOGIC_VECTOR (23 downto 0);
		  btn_level : out STD_LOGIC_VECTOR (23 downto 0) 
    );
end debouncer;

architecture Behavioral of debouncer is

	signal btn_active : std_LOGIC_VECTOR(23 downto 0);

    -- Registro de temporización para estabilización (~10 ms a 50 MHz -> 500,000 ciclos)
    constant DEBOUNCE_LIMIT : integer := 500000;

    -- Vectores de sincronización y estado
    signal sync_0, sync_1 : std_logic_vector(23 downto 0) := (others => '0');
    signal state_reg      : std_logic_vector(23 downto 0) := (others => '0');
    signal state_reg_prev : std_logic_vector(23 downto 0) := (others => '0');

    -- Matriz de 20 contadores independientes
    type counter_array is array (0 to 23) of integer range 0 to DEBOUNCE_LIMIT;
    signal count : counter_array := (others => 0);

begin

	btn_active <= not btn_raw;
	btn_level  <= state_reg;

    process(clk, rst)
    begin
        if rst = '0' then
            sync_0        <= (others => '0');
            sync_1        <= (others => '0');
            state_reg     <= (others => '0');
            state_reg_prev <= (others => '0');
            btn_pulse     <= (others => '0');
            count         <= (others => 0);

        elsif rising_edge(clk) then

            -- 1. Sincronización de 2 etapas contra metaestabilidad
            sync_0 <= btn_active;
            sync_1 <= sync_0;

            -- 2. Filtrado individual síncrono para cada uno de los 20 botones
            for i in 0 to 23 loop
                if sync_1(i) /= state_reg(i) then
                    count(i) <= count(i) + 1;

                    if count(i) = DEBOUNCE_LIMIT - 1 then
                        state_reg(i) <= sync_1(i);
                        count(i) <= 0;
                    end if;
                else
                    count(i) <= 0;
                end if;
            end loop;

            -- 3. Detección de flanco de subida: emite 1 pulso síncrono de 1 ciclo de reloj
            state_reg_prev <= state_reg;
            btn_pulse <= state_reg and (not state_reg_prev);

        end if;
    end process;

end Behavioral;